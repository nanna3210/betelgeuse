---
notion_page_id: 3f5db6aa-17a8-81e9-875d-f4f78b0a5066
---
# Enterprise Notification Platform — Complete Architecture Guide

> A class-by-class, module-by-module walkthrough of the codebase, ordered for learning rather than for compilation. Read top to bottom on your first pass.

---

## Table of contents

1. [What this system is](#1-what-this-system-is)
2. [Mental model — the mindmap](#2-mental-model--the-mindmap)
3. [Module dependency graph](#3-module-dependency-graph)
4. [The recommended reading order](#4-the-recommended-reading-order)
5. [Phase 1 — `notification-common`](#5-phase-1--notification-common)
6. [Phase 2 — `notification-domain`](#6-phase-2--notification-domain)
7. [Phase 3 — `notification-consent`](#7-phase-3--notification-consent)
8. [Phase 4 — `notification-rules`](#8-phase-4--notification-rules)
9. [Phase 5 — `notification-template`](#9-phase-5--notification-template)
10. [Phase 6 — `notification-audit`](#10-phase-6--notification-audit)
11. [Phase 7 — channel adapters](#11-phase-7--channel-adapters)
12. [Phase 8 — `notification-dispatcher`](#12-phase-8--notification-dispatcher)
13. [Phase 9 — `notification-orchestrator`](#13-phase-9--notification-orchestrator)
14. [Phase 10 — `notification-api`](#14-phase-10--notification-api)
15. [Phase 11 — `notification-app`](#15-phase-11--notification-app)
16. [End-to-end data flow — one event, fully traced](#16-end-to-end-data-flow--one-event-fully-traced)
17. [Where to extend the system](#17-where-to-extend-the-system)

---

## 1. What this system is

A **single Spring Boot monolith** (13 Maven modules, one deployable JAR) that consumes banking events from Kafka — fraud alerts, OTPs, transaction confirmations, marketing messages — and pushes them out over email, SMS, and push notifications, while enforcing consent law (GDPR/TCPA), business rules (quiet hours, frequency caps, bundling), and producing a tamper-evident audit trail of every decision made.

It is **not microservices** — all modules run in one JVM process, share one PostgreSQL database, and communicate via direct Java method calls (except for the Kafka boundary at the very edges, which talks to upstream/downstream systems outside this codebase).

| Property | Value |
|---|---|
| Language / runtime | Java 21, Spring Boot 3.3.4 |
| Modules | 13 (12 libraries + 1 executable) |
| Java source files | 79 |
| Messaging | Apache Kafka (spring-kafka 3.2.4) |
| Database | PostgreSQL 16 + Flyway migrations |
| Cache / fast counters | Redis (Lettuce client) |
| Resilience | Resilience4j (circuit breaker, retry, rate limiter) |
| Templating | Mustache |

---

## 2. Mental model — the mindmap

Before opening a single file, hold this shape in your head. Every class you'll read belongs to exactly one of these six concerns:

```mermaid
mindmap
  root((Notification<br/>Platform))
    Contracts
      Enums
      Event records
      Exceptions
      ChannelSender SPI
    Persistence
      JPA entities
      Repositories
      Flyway schema
    Decision engines
      Consent / GDPR
      Rules / suppression
      Template render
    Safety net
      Idempotency
      Circuit breakers
      Retry + fallback
      Dead letter queue
    Orchestration
      Kafka consumer
      Fan-out
      Sequencing
      Bundle sweep
    Surface
      REST API
      Audit trail
      App bootstrap
```

Keep this picture in mind as you read: **contracts** are the nouns everyone agrees on, **persistence** is what's remembered, **decision engines** decide *whether* and *how* something should be sent, the **safety net** makes sure sending actually succeeds even when providers fail, **orchestration** is the glue that drives one event through every decision engine in order, and the **surface** is how humans and other systems interact with the platform.

---

## 3. Module dependency graph

This is the *real* dependency graph (who depends on whom in Maven), which is also — not by coincidence — close to the correct reading order. Arrows point from "depends on" to "depended upon":

```mermaid
flowchart TD
    APP["notification-app<br/><i>executable</i>"]
    API["notification-api"]
    ORCH["notification-orchestrator"]
    DISP["notification-dispatcher"]
    AUDIT["notification-audit"]
    TMPL["notification-template"]
    RULES["notification-rules"]
    CONSENT["notification-consent"]
    EMAIL["channel-email"]
    SMS["channel-sms"]
    PUSH["channel-push"]
    DOMAIN["notification-domain"]
    COMMON["notification-common"]

    APP --> API
    APP --> ORCH
    API --> ORCH
    API --> TMPL
    API --> CONSENT
    API --> AUDIT
    ORCH --> DISP
    ORCH --> RULES
    ORCH --> CONSENT
    ORCH --> AUDIT
    DISP --> TMPL
    DISP --> AUDIT
    DISP --> EMAIL
    DISP --> SMS
    DISP --> PUSH
    RULES --> CONSENT
    EMAIL --> DOMAIN
    SMS --> DOMAIN
    PUSH --> DOMAIN
    TMPL --> DOMAIN
    RULES --> DOMAIN
    CONSENT --> DOMAIN
    AUDIT --> DOMAIN
    DOMAIN --> COMMON
    EMAIL --> COMMON
    SMS --> COMMON
    PUSH --> COMMON
```

Notice `notification-common` sits at the bottom — every single module depends on it, directly or transitively. That's why it's the first thing you read.


---

## 4. The recommended reading order

```mermaid
flowchart LR
    P1["1. common<br/><span style='font-size:11px'>contracts</span>"]
    P2["2. domain<br/><span style='font-size:11px'>persistence</span>"]
    P3["3. consent<br/><span style='font-size:11px'>GDPR engine</span>"]
    P4["4. rules<br/><span style='font-size:11px'>suppression</span>"]
    P5["5. template<br/><span style='font-size:11px'>rendering</span>"]
    P6["6. audit<br/><span style='font-size:11px'>hash chain</span>"]
    P7["7. channels<br/><span style='font-size:11px'>email/sms/push</span>"]
    P8["8. dispatcher<br/><span style='font-size:11px'>resilience</span>"]
    P9["9. orchestrator<br/><span style='font-size:11px'>the pipeline</span>"]
    P10["10. api<br/><span style='font-size:11px'>REST surface</span>"]
    P11["11. app<br/><span style='font-size:11px'>bootstrap</span>"]

    P1 --> P2 --> P3 --> P4 --> P5 --> P6 --> P7 --> P8 --> P9 --> P10 --> P11
```

**Why this order, specifically:**

- **1–2 (common, domain)** give you the vocabulary and the data model. You cannot understand any service class without knowing what a `NotificationEvent` or a `ConsentRecord` looks like.
- **3–5 (consent, rules, template)** are the three independent "decision engines." They don't depend on each other, so reading them back-to-back lets you build three separate, clean mental models without context-switching.
- **6 (audit)** is one file. Read it once, early, because steps 7–9 all call into it and you'll keep recognising the same `record()` pattern.
- **7–8 (channels, dispatcher)** are the "how do we actually deliver this and survive failure" layer. Channels first because the dispatcher *uses* them.
- **9 (orchestrator)** is where everything from steps 3–8 gets called, in order, for a single incoming event. This is the payoff — by the time you reach it, every method call inside `EventOrchestrationService` will already be familiar.
- **10–11 (api, app)** are thin — REST controllers that call services you already understand, and a Spring Boot bootstrap + YAML config that wires it all together.

---

## 5. Phase 1 — `notification-common`

**Purpose:** the shared vocabulary. No business logic lives here — only types everyone agrees on.

```
notification-common/
└── src/main/java/com/enterprise/notification/common/
    ├── enums/
    │   ├── Channel.java
    │   ├── ConsentStatus.java
    │   ├── DeliveryStatus.java
    │   ├── NotificationCategory.java
    │   └── NotificationPriority.java
    ├── event/
    │   ├── ChannelDispatchCommand.java
    │   ├── DeliveryResult.java
    │   ├── NotificationEvent.java
    │   └── RenderedNotification.java
    ├── exception/
    │   ├── ConsentDeniedException.java
    │   ├── DuplicateDeliveryException.java
    │   ├── NotificationPlatformException.java
    │   ├── ProviderUnavailableException.java
    │   ├── SuppressionException.java
    │   └── TemplateNotFoundException.java
    └── spi/
        └── ChannelSender.java
```

### 5.1 Enums — read in this order

| Class | What it encodes | Key detail |
|---|---|---|
| `NotificationPriority` | `CRITICAL`(0) → `HIGH`(1) → `MEDIUM`(2) → `LOW`(3) | Lower rank number = higher priority. `outranks()` compares two priorities. `isCritical()` is checked everywhere as a bypass condition. |
| `NotificationCategory` | 12 categories (`FRAUD_ALERT`, `OTP_VERIFICATION`, `MARKETING_PROMOTIONAL`, etc.) | Each category carries a `defaultPriority` and an `optOutAllowed` flag. `isMandatory()` returns `!optOutAllowed` — this single boolean is what lets fraud alerts bypass consent checks entirely. |
| `Channel` | `EMAIL, SMS, PUSH, IN_APP, VOICE, WHATSAPP` | Plain enum, no behaviour. |
| `DeliveryStatus` | 11 states from `PENDING` to `DEAD_LETTERED` | This is the state machine a `DispatchLog` row moves through. |
| `ConsentStatus` | `GRANTED, DENIED, WITHDRAWN, NOT_CAPTURED, PENDING_CONFIRMATION` | `NOT_CAPTURED` is the "we never asked" state — distinct from `DENIED`. |

**Why read these first:** every method signature in the rest of the codebase is built from these five types. `evaluate(String customerId, NotificationCategory category, Channel channel)` only makes sense once you know what those three types mean.

### 5.2 Event records — the data that flows through the pipeline

```mermaid
flowchart LR
    NE["NotificationEvent<br/><span style='font-size:11px'>1 per business event</span>"]
    CDC["ChannelDispatchCommand<br/><span style='font-size:11px'>1 per channel fan-out</span>"]
    RN["RenderedNotification<br/><span style='font-size:11px'>1 per render</span>"]
    DR["DeliveryResult<br/><span style='font-size:11px'>1 per send attempt</span>"]

    NE -- "fan-out, 1 → N" --> CDC
    CDC -- "render" --> RN
    CDC -- "send" --> DR
```

- **`NotificationEvent`** — the canonical Kafka message produced by upstream systems (fraud engine, core banking). Fields worth memorising: `eventId` (the idempotency seed), `correlationId` + `sequenceNumber` (for ordering multi-step journeys like "account locked" → "here's why" → "what to do next"), `templateVariables` (raw data, never pre-rendered text), `effectivePriority()` (returns `priorityOverride` if set, else the category's default).
- **`ChannelDispatchCommand`** — produced by the orchestrator, one per channel a category fans out to. Carries its own `idempotencyKey` (separate from the parent event's id) and `attemptCount`. `withIncrementedAttempt()` returns a new immutable copy with the counter bumped — this is a record, so nothing is mutated in place.
- **`RenderedNotification`** — output of the template module. Has `subject`/`body` for email, `shortBody` for SMS/push, and a `List<RenderedAction>` for buttons/deep-links.
- **`DeliveryResult`** — what a channel adapter returns after attempting a send. Two static factories, `success()` and `failure()`, are the only way to construct one — this keeps the "what counts as success" logic centralized.

### 5.3 Exceptions

All extend `NotificationPlatformException`, which carries an `errorCode` and a `retryable` boolean. **That boolean is the single most important design decision in the exception hierarchy** — it's what tells the dispatcher's retry logic whether trying again could possibly help.

| Exception | `retryable` | Thrown when |
|---|---|---|
| `ConsentDeniedException` | `false` | Customer hasn't consented — retrying won't change that |
| `SuppressionException` | `false` | Quiet hours / frequency cap — a deliberate business decision, not a glitch |
| `TemplateNotFoundException` | `false` | No approved template exists — a config problem, not transient |
| `ProviderUnavailableException` | `true` | A provider call failed (timeout, 5xx, rate limit) — worth retrying |
| `DuplicateDeliveryException` | `false` | Idempotency key already processed — "skip," not "fail" |

### 5.4 `ChannelSender` — the one interface that matters most

```java
public interface ChannelSender {
    Channel channel();
    DeliveryResult send(ChannelDispatchCommand command, RenderedNotification rendered);
}
```

This is the **service-provider interface** that decouples the dispatcher from every concrete channel module. `notification-dispatcher` never imports `notification-channel-email` directly — it only knows `ChannelSender`. Spring collects every bean that implements this interface (`EmailChannelSender`, `SmsChannelSender`, `PushChannelSender`) into a `List<ChannelSender>`, and `ChannelSenderRegistry` (in the dispatcher module, covered in Phase 8) indexes them by `channel()`.

> **Why this matters for extension:** to add a WhatsApp channel later, you write one new module containing one class that implements `ChannelSender` with `channel() { return Channel.WHATSAPP; }` — nothing in the dispatcher or orchestrator needs to change.

---

## 6. Phase 2 — `notification-domain`

**Purpose:** what the system remembers. JPA entities, Spring Data repositories, and the Flyway migration that creates the schema.

```
notification-domain/
└── src/main/java/com/enterprise/notification/domain/
    ├── entity/        (11 entities + 1 status enum)
    └── repository/    (11 Spring Data interfaces)
└── src/main/resources/db/migration/
    └── V1__core_schema.sql
```

### 6.1 Read the schema before the entities

Open `V1__core_schema.sql` first. It's organized into four sections, and you should read it in that order: **template management**, **customer preference & consent**, **dispatch/delivery tracking**, **immutable audit trail**.

### 6.2 Entity relationship diagram

```mermaid
erDiagram
    NOTIFICATION_TEMPLATE ||--o{ TEMPLATE_VERSION : has
    TEMPLATE_VERSION ||--o{ TEMPLATE_COMPLIANCE_SCAN : scanned-by
    CUSTOMER_PROFILE ||--o{ CHANNEL_PREFERENCE : sets
    CUSTOMER_PROFILE ||--o{ CONSENT_RECORD : grants
    CUSTOMER_PROFILE ||--o| QUIET_HOURS_SETTING : configures
    CUSTOMER_PROFILE ||--o{ CUSTOMER_DEVICE : registers
    CUSTOMER_PROFILE ||--o| CUSTOMER_CONTACT : has
    CUSTOMER_PROFILE ||--o{ DISPATCH_LOG : receives
    DISPATCH_LOG ||--o{ AUDIT_EVENT : generates

    NOTIFICATION_TEMPLATE {
        uuid id PK
        string template_code
        string category
    }
    TEMPLATE_VERSION {
        uuid id PK
        uuid template_id FK
        int version_number
        string channel
        string locale
        string status
    }
    CONSENT_RECORD {
        uuid id PK
        string customer_id FK
        string purpose
        string status
        timestamp recorded_at
    }
    DISPATCH_LOG {
        uuid dispatch_id PK
        string idempotency_key UK
        string customer_id FK
        string channel
        string status
    }
    AUDIT_EVENT {
        bigint id PK
        uuid dispatch_id FK
        string action
        string record_hash
        string previous_record_hash
    }
```

### 6.3 The three entities that matter most

**`DispatchLog`** — one row per (customer, event, channel) attempt. The `UNIQUE` constraint on `idempotency_key` is the actual enforcement mechanism for "never send the same notification twice," not just a convention. `DispatchLogRepository.existsByIdempotencyKey()` is checked before any send is attempted.

**`ConsentRecord`** — **never updated, only inserted.** This is intentional: GDPR Art. 7(1) requires the controller to be able to *prove* consent was given at a point in time, so the full history must survive. `isCurrentlyValid()` checks `status == GRANTED && not expired`. The "current" consent for a customer+purpose is always the most recent row, found via `ConsentRecordRepository.findCurrent()`.

**`AuditEvent`** — has `recordHash` and `previousRecordHash` columns forming a hash chain (built in Phase 6). The migration also adds DB-level immutability:
```sql
CREATE RULE audit_event_no_update AS ON UPDATE TO audit_event DO INSTEAD NOTHING;
CREATE RULE audit_event_no_delete AS ON DELETE TO audit_event DO INSTEAD NOTHING;
```
Even a privileged DB connection cannot silently edit history — `UPDATE`/`DELETE` statements succeed but do nothing.

### 6.4 All 11 entities at a glance

| Entity | Table | One-line purpose |
|---|---|---|
| `NotificationTemplate` | `notification_template` | Logical template, keyed by `templateCode` |
| `TemplateVersion` | `template_version` | Actual content per (channel, locale, version), with approval workflow fields |
| `TemplateStatus` | *(enum, not a table)* | `DRAFT → PENDING_APPROVAL → APPROVED/REJECTED → RETIRED` |
| `CustomerProfile` | `customer_profile` | Locale, timezone, risk segment |
| `ChannelPreference` | `channel_preference` | Per-(category, channel) enabled/disabled toggle |
| `ConsentRecord` | `consent_record` | Append-only opt-in/opt-out history |
| `QuietHoursSetting` | `quiet_hours_setting` | Per-customer do-not-disturb window |
| `CustomerDevice` | `customer_device` | Push tokens, one customer can have many |
| `CustomerContact` | `customer_contact` | Email + phone number |
| `DispatchLog` | `dispatch_log` | One row per delivery attempt, idempotency enforcement |
| `NotificationFrequencyCounter` | `notification_frequency_counter` | Durable fallback for Redis-based frequency caps |
| `AuditEvent` | `audit_event` | Hash-chained, immutable audit trail |

### 6.5 Repositories — skim, don't memorize

All 11 are thin `JpaRepository` interfaces. The two worth slowing down for:

- **`TemplateVersionRepository.findLatestApproved()`** — a default method wrapping a `@Query` that filters by `status = 'APPROVED'` and orders by `versionNumber DESC`, returning the top result. This is what makes "always serve the newest approved version" work.
- **`ConsentRecordRepository.findCurrent()`** — same pattern: query all history ordered by `recordedAt DESC`, return the first one as "current."

---

## 7. Phase 3 — `notification-consent`

**Purpose:** the GDPR/TCPA decision engine. Answers exactly one question — "can we send this customer this category of notification on this channel, right now?" — and always returns an explainable answer, never a bare boolean.

```
notification-consent/
└── src/main/java/com/enterprise/notification/consent/
    ├── dto/
    │   └── ConsentDecision.java
    └── service/
        ├── ConsentPreferenceEngine.java
        ├── ConsentRecordingService.java
        └── RightToBeForgottenService.java
```

### 7.1 Read `ConsentDecision` first

This record is the *shape* of every answer the engine gives. Read its `DecisionReason` enum closely — there are 9 reasons, each one a distinct path through the logic you're about to read in `ConsentPreferenceEngine`. The two static factories, `allow()` and `block()`, are the only way to construct a decision — this keeps every code path explainable.

### 7.2 `ConsentPreferenceEngine.evaluate()` — the core decision tree

```mermaid
flowchart TD
    START(["evaluate(customerId, category, channel)"]) --> MANDATORY{"category.isMandatory()?"}
    MANDATORY -- yes --> ALLOW1["ALLOW<br/>ALLOWED_MANDATORY_CATEGORY"]
    MANDATORY -- no --> TOGGLE{"ChannelPreference<br/>exists AND disabled?"}
    TOGGLE -- yes --> BLOCK1["BLOCK<br/>BLOCKED_CHANNEL_DISABLED"]
    TOGGLE -- no --> OPTIN{"category.isOptOutAllowed()?<br/>(i.e. opt-in required)"}
    OPTIN -- no --> ALLOW2["ALLOW<br/>ALLOWED_DEFAULT_ENABLED"]
    OPTIN -- yes --> CONSENT{"ConsentRecord<br/>found?"}
    CONSENT -- no --> BLOCK2["BLOCK<br/>BLOCKED_CONSENT_DENIED<br/>(conservative default)"]
    CONSENT -- yes --> VALID{"isCurrentlyValid()?<br/>(GRANTED + not expired)"}
    VALID -- yes --> ALLOW3["ALLOW<br/>ALLOWED_EXPLICIT_CONSENT"]
    VALID -- no --> WITHDRAWN{"status == WITHDRAWN?"}
    WITHDRAWN -- yes --> BLOCK3["BLOCK<br/>BLOCKED_CONSENT_WITHDRAWN"]
    WITHDRAWN -- no --> BLOCK4["BLOCK<br/>BLOCKED_CONSENT_DENIED"]

    ALLOW1 --> QH["attachQuietHours()"]
    ALLOW2 --> QH
    ALLOW3 --> QH
    BLOCK1 --> QH
    BLOCK2 --> QH
    BLOCK3 --> QH
    BLOCK4 --> QH
    QH --> RESULT(["ConsentDecision"])
```

This precedence order is the single most important piece of business logic in the whole platform — re-read it until it's automatic:

1. **Mandatory category** (security, fraud, OTP, regulatory) → always allowed, consent doesn't apply by law/policy.
2. **Explicit channel disablement** → always blocks, even for non-marketing categories. A customer turning off SMS for everything should stay off, full stop.
3. **Opt-in-required category with no consent record** → blocked by default (conservative — never assume consent).
4. **Opt-in-required category with a consent record** → check `isCurrentlyValid()`; route to `ALLOWED_EXPLICIT_CONSENT`, `BLOCKED_CONSENT_WITHDRAWN`, or `BLOCKED_CONSENT_DENIED`.
5. **Everything else** (general account/service categories with no opt-in requirement and no explicit block) → allowed by default.

Notice that **quiet hours never change `allowed`** — `isWithinQuietHours()` is attached to every decision as a flag, but the decision to delay vs. block on quiet hours is left to the *rules engine* (Phase 4), not this engine. Consent answers "is this customer's permission satisfied," not "is now a good time."

Also read `quietHoursEndInstant()` carefully — it correctly handles overnight windows (e.g. 21:00 → 08:00 next day) by checking `if (!candidate.isAfter(now)) candidate = candidate.plusDays(1)`.

### 7.3 `ConsentRecordingService` — writes, never updates

Two methods, `optIn()` and `optOut()`, both call `recordConsent()` which does a plain `repository.save(record)` — every call is an `INSERT`, never an `UPDATE`. This is what keeps the GDPR audit trail intact.

### 7.4 `RightToBeForgottenService` — the GDPR Article 17 nuance

Read the Javadoc on this class carefully — it documents an important and easy-to-miss design decision: **erasure does not delete everything.**

| Data | What happens on erasure |
|---|---|
| `CustomerContact` (email/phone) | Deleted |
| `CustomerDevice` (push tokens) | Deleted |
| `ChannelPreference` (toggles) | Deleted |
| `ConsentRecord` history | **Retained** — this is the proof of past lawful processing |
| `CustomerProfile` | Anonymized, not deleted (preserves FK integrity of historical `dispatch_log`/`audit_event` rows) |

This is a common point of confusion when people first implement "right to be forgotten" — full deletion would actually *destroy* the compliance evidence the regulation requires you to keep.

---

## 8. Phase 4 — `notification-rules`

**Purpose:** given that consent already says "allowed," decide **when** and **whether** it actually goes out — bypassing for critical alerts, delaying for quiet hours, suppressing for frequency caps, or bundling low-priority items into a digest.

```
notification-rules/
└── src/main/java/com/enterprise/notification/rules/
    ├── dto/
    │   └── RuleEvaluationResult.java
    └── service/
        ├── BundlingService.java
        ├── FrequencyCapService.java
        └── NotificationRulesEngine.java
```

### 8.1 Read `RuleEvaluationResult` first

Four possible actions, defined as an enum nested inside the record: `DISPATCH_NOW`, `DELAY_UNTIL`, `BUNDLE`, `SUPPRESS`. Four static factories construct one each — same explainability pattern as `ConsentDecision`.

### 8.2 `FrequencyCapService` — Redis atomic counters

```java
Long currentCount = redisTemplate.opsForValue().increment(key);
if (currentCount != null && currentCount == 1L) {
    redisTemplate.expire(key, secondsUntilEndOfUtcDay());
}
```

Read this method closely — it's a textbook pattern for **race-safe rate limiting across multiple application instances**. `INCR` is atomic in Redis even under concurrent access from many pods; a plain "read count, compare, write count+1" in Postgres would race. The `== 1L` check is how the *first* increment of the day sets the expiry — every increment after that just bumps the counter without touching the TTL.

Caps are tiered by priority: `LOW` (marketing) = 3/day, `MEDIUM` = 10/day, `HIGH` = 50/day, `CRITICAL` = unlimited (the caller never even calls this for `CRITICAL` — see the rules engine below).

### 8.3 `BundlingService` — Redis list + tracking set

Two ideas to understand:

1. **The bundle itself** is a Redis list at key `bundle:{customerId}:{category}`. `addToBundle()` does `rightPush` and sets a 10-minute TTL **only on the first push** (checked via `getExpire`) — this is what creates the "10-minute accumulation window" behaviour.
2. **`ripeBundleKeys()`** solves a problem you'll hit in real systems: how does a scheduled sweep *find* all the active bundles without scanning the entire Redis keyspace? The answer is a second Redis structure — a `Set` at `bundle:active-keys` — that every `addToBundle()` call registers into. The sweep only has to check membership of that one set, not scan millions of keys.

### 8.4 `NotificationRulesEngine.evaluate()` — the second decision tree

```mermaid
flowchart TD
    START(["evaluate(customerId, category, channel, priority)"]) --> CRIT{"priority.isCritical()?"}
    CRIT -- yes --> DISPATCH1["DISPATCH_NOW<br/>bypasses everything"]
    CRIT -- no --> QH{"consentEngine.isWithinQuietHours()?"}
    QH -- yes --> DELAY["DELAY_UNTIL<br/>quietHoursEndInstant()"]
    QH -- no --> CAP{"frequencyCapService<br/>.checkAndIncrement()<br/>withinCap?"}
    CAP -- no --> SUPPRESS["SUPPRESS<br/>cap exceeded"]
    CAP -- yes --> LOWCHECK{"priority == LOW AND<br/>channel is bundleable?<br/>(PUSH/IN_APP/EMAIL)"}
    LOWCHECK -- yes --> BUNDLE["BUNDLE"]
    LOWCHECK -- no --> DISPATCH2["DISPATCH_NOW"]
```

Notice this engine **calls back into `notification-consent`** for one thing only: `consentPreferenceEngine.isWithinQuietHours(customerId)` and `.quietHoursEndInstant(customerId)`. This is intentional layering — the consent module owns all knowledge of *how* quiet hours are configured and computed; the rules engine just asks the question and acts on the answer. Don't duplicate quiet-hours math here if you extend this engine — call the existing method.

Also notice SMS is deliberately excluded from bundling (`isBundleableChannel()` only allows `PUSH`, `IN_APP`, `EMAIL`) — bundling four separate updates into one long SMS would be a poor, possibly unreadable, experience.

---

## 9. Phase 5 — `notification-template`

**Purpose:** turn a template code + raw variables into channel-ready content, with a versioned approval workflow so business teams can edit copy without code deploys.

```
notification-template/
└── src/main/java/com/enterprise/notification/template/
    ├── compliance/
    │   └── TemplateComplianceScanner.java
    └── service/
        ├── TemplateApprovalService.java
        ├── TemplateRenderingService.java
        └── TemplateResolutionService.java
```

### 9.1 `TemplateResolutionService` — three-tier locale fallback

```mermaid
flowchart TD
    START(["resolve(templateCode, channel, locale)<br/>e.g. ('OTP_LOGIN', SMS, 'hi-IN')"]) --> EXACT{"exact match<br/>found?"}
    EXACT -- yes --> RETURN1["return it"]
    EXACT -- no --> BASE{"base language match?<br/>'hi-IN' → 'hi'"}
    BASE -- yes --> RETURN2["return it<br/>(log debug)"]
    BASE -- no --> DEFAULT{"platform default<br/>'en-GB' match?"}
    DEFAULT -- yes --> RETURN3["return it<br/>(log warn)"]
    DEFAULT -- no --> THROW["throw<br/>TemplateNotFoundException"]
```

This guarantees a missing translation never blocks a critical notification — it degrades gracefully to the base language, then to the platform default, and only throws if literally nothing is approved for that template code on that channel. The whole method is wrapped in `@Cacheable("templateVersions")` since it's read on every single dispatch but template content changes rarely — see Phase 11 for how the cache is configured (Redis, 1-hour TTL, explicit eviction on approval).

### 9.2 `TemplateRenderingService` — Mustache per channel

Read `render()` top to bottom. Three things happen for every dispatch:
1. `subject` is rendered only if the template has one (email-only).
2. `body` is always rendered from `bodyTemplate`.
3. `shortBody` is rendered from `shortBodyTemplate` if present, **or** derived by stripping HTML from `body` and truncating to `SMS_HARD_LIMIT = 320` chars.

Then `renderActions()` parses the `actionsJson` JSONB column into `RenderedNotification.RenderedAction` records — this is how push notification buttons and deep-links get built. Note the SMS-specific safety check right after rendering: if the rendered short body still exceeds 320 chars (a template author's mistake), it's force-truncated with a warning logged rather than silently sent over-length.

### 9.3 `TemplateComplianceScanner` — rule-based content gate

A simple regex-based scanner, deliberately described in its own Javadoc as a *starting point* ("in production this would typically be backed by a more sophisticated NLP/ML classifier"). Two checks: a denylist of risky phrases (`"guaranteed returns"`, `"risk-free"`, etc.), and — only for marketing categories — a requirement that unsubscribe/opt-out language is present (CAN-SPAM/TCPA compliance). Returns `PASSED` or `FLAGGED`, never silently passes through unscanned content.

### 9.4 `TemplateApprovalService` — the CMS workflow

```mermaid
stateDiagram-v2
    [*] --> DRAFT: createDraftVersion()
    DRAFT --> PENDING_APPROVAL: submitForApproval()<br/>(scan PASSED or FLAGGED)
    DRAFT --> REJECTED: submitForApproval()<br/>(scan FAILED)
    PENDING_APPROVAL --> APPROVED: approve()
    PENDING_APPROVAL --> REJECTED: reject()
    REJECTED --> PENDING_APPROVAL: submitForApproval()<br/>(resubmit after edits)
    APPROVED --> RETIRED: retire()
    RETIRED --> [*]
```

Read `submitForApproval()` closely — it runs the compliance scanner **synchronously** before allowing the transition, and a `FAILED` outcome auto-rejects (skipping human review entirely), while `FLAGGED` still proceeds to `PENDING_APPROVAL` but attaches the findings to `metadataJson` so a human reviewer sees them. `approve()` carries `@CacheEvict(value = "templateVersions", allEntries = true)` — this is the other half of the caching story from 9.1: the cache is only ever invalidated on approval, never on a timer alone.

---

## 10. Phase 6 — `notification-audit`

**Purpose:** an immutable, tamper-evident record of every decision the platform makes. One class, `AuditTrailService`, read it fully — every other module from here on calls into it.

```
notification-audit/
└── src/main/java/com/enterprise/notification/audit/
    └── service/
        └── AuditTrailService.java
```

### 10.1 The hash chain, explained

```mermaid
flowchart LR
    G["GENESIS"] -->|"hash of record 1<br/>+ GENESIS"| H1["hash₁"]
    H1 -->|"hash of record 2<br/>+ hash₁"| H2["hash₂"]
    H2 -->|"hash of record 3<br/>+ hash₂"| H3["hash₃"]
    H3 -.->|"..."| Hn["hashₙ"]
```

Every `AuditEvent` row stores `recordHash` (this row's hash) and `previousRecordHash` (the previous row's hash). `record()` is `synchronized` deliberately — the chain must be built strictly in order, one write at a time, or the hash linkage breaks. Read `computeHash()`: it concatenates `auditId | dispatchId | eventId | customerId | action | channel | occurredAt | serializedDetail | previousHash` and runs SHA-256 over the result.

**Why this matters:** if anyone edits a historical row directly in the database (bypassing the application and even the `CREATE RULE ... DO INSTEAD NOTHING` guards from Phase 2), the row's stored `recordHash` will no longer match what `computeHash()` recomputes for it — and every hash *after* it in the chain becomes invalid too, because each one incorporates the previous hash. `verifyChainIntegrity()` replays the entire table in id order and recomputes every hash to detect exactly this. This is the same core idea as a blockchain, simplified to a single linear append-only chain rather than a distributed consensus structure (which isn't needed here — there's one writer, the application).

### 10.2 The convenience methods

`AuditTrailService` exposes one generic `record(...)` plus seven named wrappers: `recordConsentChecked()`, `recordSuppressed()`, `recordRendered()`, `recordSent()`, `recordDeliveryFailed()`, `recordDeadLettered()`, `recordErasureApplied()`. You don't need to memorize their bodies — just notice the pattern: each one is a thin call into `record()` with the `action` string and `detail` map pre-filled for that specific event type. When you read the orchestrator and dispatcher in later phases, you'll recognise calls to these methods at every decision point in the pipeline.

---

## 11. Phase 7 — channel adapters

**Purpose:** the actual "send the bytes to a real provider" layer. Three modules, identical shape, each implementing the `ChannelSender` SPI from Phase 1.

```
notification-channel-email/   notification-channel-sms/     notification-channel-push/
├── provider/                 ├── provider/                 ├── provider/
│   ├── EmailProviderClient   │   ├── SmsProviderClient     │   ├── PushProviderClient
│   ├── SmtpEmailProvider..   │   ├── TwilioStyleSms..      │   └── FcmPushProviderClient
│   └── SecondaryEmailProv..  │   └── SecondarySmsProvider  └── service/
└── service/                  └── service/                      └── PushChannelSender
    └── EmailChannelSender        └── SmsChannelSender
```

### 11.1 Read `notification-channel-email` fully — it's the template for the other two

```mermaid
flowchart TD
    SEND(["EmailChannelSender.send()"]) --> RESOLVE["resolveDestination()<br/>override map → CustomerContactRepository"]
    RESOLVE --> LOOP{"for each provider<br/>in priority order"}
    LOOP --> TRY["provider.send()"]
    TRY --> SUCCESS{"success?"}
    SUCCESS -- yes --> RETURN_OK["DeliveryResult.success()"]
    SUCCESS -- no --> RETRYABLE{"outcome.retryable()?"}
    RETRYABLE -- no --> BREAK["stop trying — return failure"]
    RETRYABLE -- yes --> NEXT["try next provider"]
    NEXT --> LOOP
    BREAK --> RETURN_FAIL["DeliveryResult.failure(retryable=false)"]
    LOOP -- "all exhausted, all retryable" --> THROW["throw ProviderUnavailableException"]
```

Two provider implementations exist: `SmtpEmailProviderClient` (primary — real SMTP via Spring's `JavaMailSender`, configured to point at AWS SES) and `SecondaryEmailProviderClient` (fallback — a REST-based ESP like SendGrid). `EmailChannelSender` receives `List<EmailProviderClient>` via constructor injection — Spring collects every bean implementing that interface, and **declaration order in this slice is what determines failover priority** (a real production build would make this explicit via config rather than relying on bean ordering — worth knowing as a deliberate simplification if you extend this).

The critical branch to understand: a **non-retryable** failure (e.g. invalid email address) stops the loop immediately rather than wasting time trying the secondary provider with an address that will fail there too. A **retryable** failure (timeout, 5xx) moves on to the next provider. If every provider in the list fails and all failures were retryable, the method throws `ProviderUnavailableException` — this is the signal the dispatcher (Phase 8) catches to apply its own circuit-breaker/retry layer on top.

### 11.2 `notification-channel-sms` — same shape, plus a rate limiter

`TwilioStyleSmsProviderClient` wraps its REST call in a Resilience4j `RateLimiter` configured for the provider's contracted throughput (default 100/sec). Read the `send()` method's first few lines: `rateLimiter.acquirePermission()` is called *before* the network call, and a `RequestNotPermitted` exception is caught and converted into a retryable `SmsSendOutcome.failure()` — the system **self-throttles** instead of hammering the provider and getting 429'd, which would burn retry budget for no benefit.

### 11.3 `notification-channel-push` — the one that's structurally different

Unlike email/SMS (one destination per customer), push fans out to **every active device** a customer has registered. Read `PushChannelSender.send()`:

```mermaid
flowchart TD
    START(["send(command, rendered)"]) --> DEVICES["customerDeviceRepository<br/>.findByCustomerIdAndActiveTrue()"]
    DEVICES --> EMPTY{"empty?"}
    EMPTY -- yes --> FAIL1["failure: no devices"]
    EMPTY -- no --> LOOP{"for each device"}
    LOOP --> SEND["provider.send(token, ...)"]
    SEND --> OUTCOME{"outcome?"}
    OUTCOME -- success --> COUNT["successCount++"]
    OUTCOME -- invalidToken --> DEACTIVATE["device.setActive(false)<br/>save()"]
    OUTCOME -- "other failure" --> LOGFAIL["log, remember reason"]
    COUNT --> LOOP
    DEACTIVATE --> LOOP
    LOGFAIL --> LOOP
    LOOP -- done --> ANY{"successCount > 0?"}
    ANY -- yes --> SUCCESS["DeliveryResult.success()<br/>(partial success still counts)"]
    ANY -- no --> ALLDEAD{"all devices<br/>now inactive?"}
    ALLDEAD -- yes --> FAIL2["failure, non-retryable<br/>(no valid destination)"]
    ALLDEAD -- no --> THROW["throw ProviderUnavailableException<br/>(genuine outage, worth retry)"]
```

The key design decision: **the overall result is a success if *any* device received it.** A customer with the app on both a phone and a tablet, where the tablet's token has gone stale, still gets marked as successfully notified — and the stale tablet token gets quietly deactivated (`device.setActive(false)`) so it isn't retried forever. Only when *every* device fails does the method have to decide between "all tokens are genuinely dead" (non-retryable) and "the provider itself seems to be down" (retryable, worth the dispatcher's retry layer).

---

## 12. Phase 8 — `notification-dispatcher`

**Purpose:** the resilience layer. Wraps every channel send with idempotency checking, circuit breakers, retries, automatic cross-channel fallback, and dead-letter handling. This is the most complex module in the codebase — read it last among the "engine" modules, after everything it depends on is already familiar.

```
notification-dispatcher/
└── src/main/java/com/enterprise/notification/dispatcher/
    ├── config/
    │   ├── ChannelFallbackChain.java
    │   └── ResilienceConfig.java
    ├── kafka/
    │   └── DeadLetterPublisher.java
    └── service/
        ├── ChannelSenderRegistry.java
        └── ResilientDispatchService.java
```

### 12.1 Read the small files first

**`ChannelFallbackChain`** — a static `Map<Channel, List<Channel>>` describing fallback topology: `PUSH → [SMS, EMAIL]`, `SMS → [EMAIL]`, `EMAIL → []` (no fallback — it *is* the fallback), `IN_APP → [PUSH, EMAIL]`. One method, `fallbacksFor()`. Memorize the `PUSH → SMS → EMAIL` chain — you'll see it referenced constantly.

**`ResilienceConfig`** — defines a `CircuitBreakerRegistry` and `RetryRegistry`, each with **one named instance per channel** (`EMAIL`, `SMS`, `PUSH`, `IN_APP`), so a struggling SMS provider's open circuit doesn't affect email. Circuit breaker: 50% failure threshold, 30s wait-in-open. Retry: 4 max attempts, exponential-random backoff from 500ms up to a 10s cap, and — important — `retryOnException()` is scoped to only `ProviderUnavailableException`. Non-retryable exceptions are never retried, by config, not just by convention.

**`ChannelSenderRegistry`** — receives `List<ChannelSender>` (every bean across all three channel modules, collected by Spring) and indexes them into a `Map<Channel, ChannelSender>` via `Collectors.toMap(ChannelSender::channel, identity())`. `get(Channel)` and `supports(Channel)` are the only two methods. This is the runtime half of the "dispatcher never imports concrete channel modules" design from Phase 1.

### 12.2 `ResilientDispatchService.dispatch()` — the centerpiece

This is the single most important method to understand deeply. Read it method-by-method in this order: `dispatch()` → `attemptChannelWithFallback()` → `sendWithResilience()` → `maybeFallback()`.

```mermaid
flowchart TD
    START(["dispatch(command)"]) --> DUP{"existsByIdempotencyKey()?"}
    DUP -- yes --> SKIP["SkippedDuplicate"]
    DUP -- no --> EXP{"command.isExpired()?"}
    EXP -- yes --> EXPIRED["persist EXPIRED<br/>audit, return Expired"]
    EXP -- no --> QUEUE["persistLog(QUEUED)"]
    QUEUE --> ATTEMPT["attemptChannelWithFallback(channel, allowFallback=true)"]
    ATTEMPT --> RESULT{"result.status?"}
    RESULT -- SENT --> SENTLOG["persist SENT<br/>audit recordSent()<br/>→ Delivered"]
    RESULT -- other --> DLLOG["persist DEAD_LETTERED<br/>audit recordDeadLettered()<br/>→ DeadLettered"]
```

Then inside `attemptChannelWithFallback()`:

```mermaid
flowchart TD
    A(["attemptChannelWithFallback(command, channel, allowFallback)"]) --> TRY["sendWithResilience(command, channel)"]
    TRY --> CB{"CallNotPermittedException?<br/>(circuit open)"}
    CB -- yes --> FB1["maybeFallback()"]
    TRY --> EXH{"all retries exhausted?"}
    EXH -- yes --> FB2["maybeFallback()"]
    TRY --> OK{"result.status == SENT?"}
    OK -- yes --> RETURN["return result"]
    OK -- no --> FB3["maybeFallback()<br/>(non-retryable failure on this channel)"]
```

And `maybeFallback()` is where the `PUSH → SMS → EMAIL` chain actually gets walked — but only if **(a)** `allowFallback` is true and **(b)** the command's priority is `MEDIUM` or higher. A `LOW`-priority marketing push that fails does **not** silently become an SMS — that would be poor UX and potentially a separate TCPA consent violation (SMS consent is often scoped independently of push consent). Note also the recursion guard: `attemptChannelWithFallback(fallbackCommand, fallbackChannel, false)` — the third argument is `false`, meaning a fallback's fallback is never attempted. One hop only, by design, to avoid a systemic provider outage cascading through every channel for every customer simultaneously.

`sendWithResilience()` is where the actual circuit breaker + retry wrapping happens:
```java
Supplier<DeliveryResult> decoratedSupplier = CircuitBreaker.decorateSupplier(breaker,
        Retry.decorateSupplier(retry, () -> sender.send(command, rendered)));
```
Read this line carefully — it's Resilience4j's functional decoration pattern. The innermost lambda calls the actual `ChannelSender`. `Retry.decorateSupplier` wraps it so retries happen first; `CircuitBreaker.decorateSupplier` wraps *that*, so the breaker sees the retry-exhausted outcome, not each individual attempt.

### 12.3 `DispatchOutcome` — sealed interface pattern

```java
public sealed interface DispatchOutcome {
    ChannelDispatchCommand command();
    record Delivered(...) implements DispatchOutcome {}
    record DeadLettered(...) implements DispatchOutcome {}
    record SkippedDuplicate(...) implements DispatchOutcome {}
    record Expired(...) implements DispatchOutcome {}
}
```
A modern Java pattern worth understanding if you haven't seen it: `sealed` means the compiler knows the *complete* list of implementations, so a `switch` over a `DispatchOutcome` (which you'll see in the orchestrator, Phase 9) can be exhaustive without a `default` branch — if a fifth outcome type is ever added, every `switch` that doesn't handle it fails to compile, rather than silently falling through.

### 12.4 `DeadLetterPublisher` — what happens after total exhaustion

A small class — publishes a `DeadLetterEnvelope` (the original command + failure reason + timestamp) to the `notification.dispatch.dlq` Kafka topic, partitioned by `customerId` so a given customer's failed messages stay in relative order for any future replay tooling. This is called by the *orchestrator*, not by `ResilientDispatchService` itself — keep that separation in mind for Phase 9.

---

## 13. Phase 9 — `notification-orchestrator`

**Purpose:** the pipeline driver. Consumes events from Kafka and pushes each one through consent → rules → sequencing → dispatch, in that order, for every candidate channel. By the time you reach this module, every method it calls should already be familiar — this is where it all clicks together.

```
notification-orchestrator/
└── src/main/java/com/enterprise/notification/orchestrator/
    ├── config/
    │   └── KafkaConsumerConfig.java
    ├── kafka/
    │   └── NotificationEventConsumer.java
    ├── scheduler/
    │   └── BundleSweepScheduler.java
    └── service/
        ├── EventOrchestrationService.java
        ├── FanOutService.java
        └── SequencingService.java
```

### 13.1 `FanOutService` — which channels does a category go to?

`candidateChannelsFor(category)` is a `switch` mapping each `NotificationCategory` to a default `List<Channel>` — e.g. `FRAUD_ALERT → [PUSH, SMS, EMAIL]` (redundancy matters when money's at risk), `MARKETING_PROMOTIONAL → [PUSH, IN_APP]` (no SMS, by design). `buildCommand()` constructs the `ChannelDispatchCommand` for one channel, and `computeIdempotencyKey()` derives a SHA-256 hex digest from `eventId:customerId:channel` — **deterministic**, so if Kafka redelivers the same source event (consumer rebalance, retry), the same idempotency key is produced both times, and the dispatcher's `existsByIdempotencyKey()` check (Phase 8) correctly recognises it as already-processed.

### 13.2 `SequencingService` — ordering for multi-step journeys

Read the class Javadoc first — it explains *why* this exists: even though delivery is async across different channels and providers with different latencies, a customer shouldn't see "here's what to do next" arrive before "your account was locked." `isReadyToDispatch(correlationId, sequenceNumber, eventOccurredAt)`:

```mermaid
flowchart TD
    START(["isReadyToDispatch(correlationId, seq, occurredAt)"]) --> FIRST{"seq <= 1?"}
    FIRST -- yes --> READY1["true — always ready"]
    FIRST -- no --> TIMEOUT{"now > occurredAt + 5min?"}
    TIMEOUT -- yes --> READY2["true — hold timeout exceeded,<br/>dispatch out-of-order rather than<br/>block forever (log warning)"]
    TIMEOUT -- no --> WATERMARK["read Redis watermark<br/>for this correlationId"]
    WATERMARK --> CHECK{"watermark >= seq - 1?"}
    CHECK -- yes --> READY3["true"]
    CHECK -- no --> NOTREADY["false — hold"]
```

`markDispatched()` advances the watermark, but **only forward** — read the `RedisCallback` implementation: it reads the current value, and only writes if `sequenceNumber > currentVal`. This makes the operation safe against Kafka redelivery of an *earlier* step after a *later* step has already been marked dispatched.

### 13.3 `EventOrchestrationService.process()` — the master method

This is the payoff. Read `process()` then `processChannel()` then `dispatchNow()`, in that order:

```mermaid
flowchart TD
    PROCESS(["process(event)"]) --> LOCALE["resolveLocale(event)"]
    LOCALE --> CANDIDATES["fanOutService.candidateChannelsFor(category)"]
    CANDIDATES --> FOREACH{"for each candidate channel"}
    FOREACH --> PC["processChannel(event, channel, locale)"]
    PC --> RESULT["OrchestrationOutcome"]
```

`processChannel()` is where Phases 3, 4, and 8 all get called in sequence for one (event, channel) pair:

```mermaid
flowchart TD
    PC(["processChannel(event, channel, locale)"]) --> CONSENT["consentPreferenceEngine.evaluate()<br/>+ audit.recordConsentChecked()"]
    CONSENT --> ALLOWED{"decision.allowed()?"}
    ALLOWED -- no --> BLOCKED["return ChannelOutcome.blocked()"]
    ALLOWED -- yes --> RULES["rulesEngine.evaluate()"]
    RULES --> ACTION{"ruleResult.action()"}
    ACTION -- SUPPRESS --> SUP["audit.recordSuppressed()<br/>return suppressed"]
    ACTION -- DELAY_UNTIL --> DEL["return delayed<br/>(extension point — see note)"]
    ACTION -- BUNDLE --> BUN["bundlingService.addToBundle()<br/>return bundled"]
    ACTION -- DISPATCH_NOW --> DN["dispatchNow(event, channel, command)"]
```

And `dispatchNow()` is where Phases 8 and 13.2 connect:

```mermaid
flowchart TD
    DN(["dispatchNow(event, channel, command)"]) --> SEQ{"event.isPartOfSequence()?"}
    SEQ -- yes --> READY{"sequencingService<br/>.isReadyToDispatch()?"}
    READY -- no --> HELD["return ChannelOutcome.held()"]
    READY -- yes --> DISPATCH
    SEQ -- no --> DISPATCH["dispatchService.dispatch(command)<br/>(Phase 8 — ResilientDispatchService)"]
    DISPATCH --> MARK{"isTerminalSuccess(outcome)<br/>AND isPartOfSequence?"}
    MARK -- yes --> ADVANCE["sequencingService.markDispatched()"]
    MARK -- no --> SWITCH
    ADVANCE --> SWITCH{"outcome type<br/>(sealed interface switch)"}
    SWITCH -- DeadLettered --> DLQ["deadLetterPublisher.publish()<br/>return deadLettered"]
    SWITCH -- Delivered --> DEL2["return delivered"]
    SWITCH -- SkippedDuplicate --> DUP["return duplicate"]
    SWITCH -- Expired --> EXP["return expiredOutcome"]
```

Notice the `instanceof` pattern matching used on the sealed `DispatchOutcome` from Phase 8 — this is exactly the exhaustiveness benefit mentioned in 12.3 in action. Also notice the documented gap: the `DELAY_UNTIL` branch currently just returns a `delayed` outcome with a log message — the Javadoc on `processChannel()` explicitly flags this as "would be published to a delayed-delivery topic/scheduler" in a fuller implementation. If you extend this system, that's a clearly marked seam.

### 13.4 `KafkaConsumerConfig` and `NotificationEventConsumer` — getting events in

Read `KafkaConsumerConfig` first. Three decisions worth understanding:
- **`ErrorHandlingDeserializer`** wraps the JSON deserializer so one malformed/poison Kafka message doesn't kill the whole consumer thread.
- **Manual ack mode** (`ContainerProperties.AckMode.MANUAL`) — the offset is committed only after `NotificationEventConsumer.onEvent()` calls `acknowledgment.acknowledge()`, which only happens *after* `EventOrchestrationService.process()` fully returns. A crash mid-processing means Kafka redelivers the message — safe, because of the idempotency key chain traced back to 13.1.
- **`DefaultErrorHandler` with `ExponentialBackOff`** — retries transient failures (e.g. a DB blip during a consent lookup) up to a capped elapsed time before giving up on that specific record and moving on, so one bad record can't permanently block a partition.

`NotificationEventConsumer.onEvent()` itself is short: log, call `orchestrationService.process(event)`, acknowledge, or — on any exception — **don't acknowledge and rethrow**, letting the container's error handler take over.

### 13.5 `BundleSweepScheduler` — closing the bundling loop from Phase 4

`@Scheduled(fixedDelayString = ...)`, default every 60 seconds. Calls `bundlingService.ripeBundleKeys()` (Phase 4 §8.3), then for each ripe key: `drainBundle()` (atomic read+delete — safe even with multiple pods running this same scheduled job, since only the pod that successfully drains gets non-empty results), parses the bundle key back into `customerId` + `category`, builds a synthetic digest `ChannelDispatchCommand` with a template code convention of `{CATEGORY}_DIGEST`, and dispatches it through the same `ResilientDispatchService` from Phase 8. This is the only place in the codebase where a `ChannelDispatchCommand` is built *outside* of `FanOutService` — worth noting if you're tracing where commands originate.

---

## 14. Phase 10 — `notification-api`

**Purpose:** the human/external-system-facing REST surface. Every controller here is thin — it validates input, calls a service you already understand from Phases 3–10, and maps the result to a response DTO. Read quickly.

```
notification-api/
└── src/main/java/com/enterprise/notification/api/
    ├── controller/
    │   ├── AuditController.java
    │   ├── ConsentController.java
    │   ├── NotificationEventController.java
    │   └── TemplateController.java
    └── dto/
        └── ApiDtos.java
```

| Controller | Endpoints | Calls into |
|---|---|---|
| `NotificationEventController` | `POST /api/v1/events` | `EventOrchestrationService` (Phase 9) — a synchronous REST alternative to publishing onto Kafka, for source systems that can't produce to Kafka directly |
| `ConsentController` | `POST/GET /api/v1/customers/{id}/consent`, `DELETE .../erasure` | `ConsentRecordingService`, `RightToBeForgottenService` (Phase 3) |
| `TemplateController` | full CRUD + workflow under `/api/v1/templates` | `TemplateApprovalService` (Phase 5) |
| `AuditController` | inbox, dispatch audit, customer audit, chain integrity check | `AuditEventRepository`, `DispatchLogRepository` (Phase 2), `AuditTrailService.verifyChainIntegrity()` (Phase 6) |

`ApiDtos.java` holds every request/response record in one file — `PublishEventRequest`, `ConsentUpdateRequest`, `CreateTemplateVersionRequest`, and their responses, plus a shared `ApiError` record. Notice these are intentionally **not** the same records as `notification-common`'s event types — the API layer has its own DTOs so the wire contract can evolve independently of the internal event contracts.

---

## 15. Phase 11 — `notification-app`

**Purpose:** the executable. One main class, one big `application.yml`. This is where every `${ENV_VAR:default}` property you've seen referenced throughout (e.g. `ResilienceConfig`'s thresholds, `TwilioStyleSmsProviderClient`'s rate limit) gets its actual configured value.

```
notification-app/
└── src/main/java/com/enterprise/notification/app/
    └── NotificationPlatformApplication.java
└── src/main/resources/
    └── application.yml
```

`NotificationPlatformApplication` is six lines of substance: `@SpringBootApplication(scanBasePackages = "com.enterprise.notification")` picks up every `@Service`/`@Component`/`@Repository`/`@RestController` across all 13 modules, and three enabling annotations activate features you've now seen used throughout: `@EnableCaching` (Phase 5's `@Cacheable`), `@EnableKafka` (Phase 9's `@KafkaListener`), `@EnableScheduling` (Phase 9's `@Scheduled` bundle sweep).

`application.yml` is organized into clear blocks — read it top to bottom once, matching each block back to the phase that uses it:

| YAML block | Used by (phase) |
|---|---|
| `spring.datasource`, `spring.jpa`, `spring.flyway` | Phase 2 |
| `spring.data.redis` | Phases 4, 9 (Redis counters, bundles, sequencing) |
| `spring.kafka` | Phase 9 |
| `spring.mail` | Phase 7 (email) |
| `spring.cache` | Phase 5 |
| `resilience4j.circuitbreaker` / `.retry` | Phase 8 |
| `notification.email` / `.sms` / `.push` | Phase 7 provider credentials |
| `notification.bundle-sweep.interval-ms` | Phase 9's scheduler |

The file also has a `local` Spring profile at the bottom (`---` separator) that overrides connection strings for `docker compose up`.

---

## 16. End-to-end data flow — one event, fully traced

Now that every module is familiar, here's a single fraud alert traced through the **entire** system, phase by phase, so you can see the whole machine running at once:

```mermaid
sequenceDiagram
    participant Up as Upstream system<br/>(fraud engine)
    participant K as Kafka topic<br/>notification.events.in
    participant Cons as NotificationEventConsumer
    participant Orch as EventOrchestrationService
    participant Fan as FanOutService
    participant CE as ConsentPreferenceEngine
    participant RE as NotificationRulesEngine
    participant Seq as SequencingService
    participant Disp as ResilientDispatchService
    participant Tmpl as TemplateRendering/ResolutionService
    participant CS as ChannelSender (e.g. SMS)
    participant Aud as AuditTrailService
    participant DLQ as DeadLetterPublisher

    Up->>K: publish NotificationEvent<br/>(category=FRAUD_ALERT)
    K->>Cons: @KafkaListener onEvent()
    Cons->>Orch: process(event)
    Orch->>Fan: candidateChannelsFor(FRAUD_ALERT)
    Fan-->>Orch: [PUSH, SMS, EMAIL]

    loop for each channel
        Orch->>CE: evaluate(customerId, category, channel)
        CE-->>Orch: ConsentDecision (mandatory → allowed)
        Orch->>Aud: recordConsentChecked()
        Orch->>RE: evaluate(customerId, category, channel, priority)
        RE-->>Orch: RuleEvaluationResult (CRITICAL → DISPATCH_NOW)
        Orch->>Seq: isReadyToDispatch() (if sequenced)
        Seq-->>Orch: true
        Orch->>Disp: dispatch(command)
        Disp->>Disp: existsByIdempotencyKey()? no
        Disp->>Tmpl: resolve() + render()
        Tmpl-->>Disp: RenderedNotification
        Disp->>Aud: recordRendered()
        Disp->>CS: send(command, rendered)<br/>(wrapped in circuit breaker + retry)
        alt success
            CS-->>Disp: DeliveryResult.success()
            Disp->>Aud: recordSent()
            Disp-->>Orch: Delivered
        else all providers/retries exhausted
            Disp->>Aud: recordDeadLettered()
            Disp-->>Orch: DeadLettered
            Orch->>DLQ: publish(command, result)
        end
        Orch->>Seq: markDispatched() (if sequenced + delivered)
    end

    Orch-->>Cons: OrchestrationOutcome
    Cons->>K: acknowledge() (commit offset)
```

Walk through this diagram with the actual source files open — every arrow corresponds to a method call you've now read in Phases 1–11. This is the single best exercise to consolidate everything: pick any one event category (try `MARKETING_PROMOTIONAL` instead of `FRAUD_ALERT` to see the bundling path light up instead) and re-trace it yourself from `NotificationEventConsumer` down to either `Delivered` or `DeadLettered`.

---

## 17. Where to extend the system

A quick reference for the seams that were deliberately left open, so you know where to start if you build on this:

| Want to add... | Touch these files |
|---|---|
| A new channel (e.g. WhatsApp) | New module implementing `ChannelSender` (Phase 1 §5.4) — nothing in dispatcher/orchestrator changes |
| A new suppression rule | `NotificationRulesEngine.evaluate()` (Phase 4 §8.4) — add a branch before the final `DISPATCH_NOW` |
| Delayed delivery (currently a stub) | `EventOrchestrationService.processChannel()`'s `DELAY_UNTIL` case (Phase 9 §13.3) — needs a delayed-delivery topic + scheduler, same shape as `BundleSweepScheduler` |
| A smarter compliance scanner | `TemplateComplianceScanner.scan()` (Phase 5 §9.3) — swap the regex denylist for an NLP/ML classifier call |
| Multi-provider push failover | `PushChannelSender` (Phase 7 §11.3) currently takes a single `PushProviderClient` — change to `List<PushProviderClient>` exactly like `EmailChannelSender` |
| New audit query views | `AuditController` (Phase 10) + new repository methods on `AuditEventRepository` (Phase 2) |
| Real-time delivery webhooks (provider confirms "delivered"/"read") | New Kafka topic + listener updating `DispatchLog.status` from `SENT` → `DELIVERED`/`READ`, audited via `AuditTrailService` |

---

*End of guide. If you're picking this codebase back up after time away, the fastest re-orientation path is: skim section 3's dependency graph, re-read section 16's sequence diagram once, then jump straight to whichever phase covers the file you're about to change.*
