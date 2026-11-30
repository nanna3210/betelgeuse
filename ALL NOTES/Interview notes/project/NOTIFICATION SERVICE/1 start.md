---
notion_page_id: 3f5db6aa-17a8-81e8-8145-ee8e7879feee
---
Here's a structured reading path — from the outermost entry point all the way down to every internal module, in the exact order a developer should follow to understand the system:Here's the exact reading path, class by class, with what to look for at each stop:

---
![pasted image 20260619061301.png](.assets/obsidian-1796022676920/Interview-notes-Pasted-image-20260619061301.png)
**Phase 1 — notification-common** (read everything here first, ~30 min)

Start with `enums/` in this order: `NotificationPriority` → `NotificationCategory` → `Channel` → `DeliveryStatus` → `ConsentStatus`. These five files define the business vocabulary the entire platform speaks. Then read `event/NotificationEvent.java` — this is the Kafka message contract produced by upstream systems (core banking, fraud engine). Understand every field. Then read `event/ChannelDispatchCommand.java` — this is the internal fan-out message one event becomes (one per channel). Then read `spi/ChannelSender.java` — a tiny interface but the most important design decision in the codebase: the dispatcher never knows which channel module it's calling.

---

**Phase 2 — notification-domain** (read schema before entities, ~40 min)

Open `db/migration/V1__core_schema.sql` first and read it top to bottom. Every table, every index, every column comment tells you what the system remembers and why. Then match each table to its entity class in `entity/`. Pay special attention to three entities: `DispatchLog` (the `idempotency_key` unique constraint is how duplicate sends are prevented), `ConsentRecord` (there is no `UPDATE` — it's append-only by design), and `AuditEvent` (notice the `record_hash` and `previous_record_hash` columns — that's the hash chain). The repositories are thin interfaces; skim them for the custom `@Query` methods.

---

**Phase 3 — business rule modules** (can be read in parallel, ~60 min total)

For `notification-consent`: read `dto/ConsentDecision.java` to understand the result shape, then `service/ConsentPreferenceEngine.java` and follow the `evaluate()` method's precedence rules — mandatory category bypass → channel toggle → explicit consent record → conservative default. For `notification-rules`: read `dto/RuleEvaluationResult.java` first, then `FrequencyCapService` (Redis `INCR`/`EXPIRE` atomic counter), then `BundlingService` (Redis list + tracking set), then `NotificationRulesEngine` which ties them together. For `notification-template`: start with `TemplateResolutionService` (three-tier locale fallback), then `TemplateRenderingService` (Mustache per channel), then `TemplateApprovalService` (CMS state machine: `DRAFT → PENDING_APPROVAL → APPROVED`).

---

**Phase 4 — notification-audit** (one file, read completely, ~20 min)

`AuditTrailService.java` is a single file. Read the `record()` method carefully — it's synchronized because the hash chain must be constructed sequentially. Then read `computeHash()` to see how SHA-256 links each record to the previous one. Then read `verifyChainIntegrity()` to understand how tampering is detected.

---

**Phase 5 — channel adapters** (read one, skim the rest, ~30 min)

Read `notification-channel-email` fully: `EmailProviderClient` interface → `SmtpEmailProviderClient` (primary) → `SecondaryEmailProviderClient` (fallback) → `EmailChannelSender` (the SPI implementation that does destination lookup and provider failover). The SMS and Push modules follow exactly the same pattern — just skim them for the differences (SMS has a Resilience4j rate limiter, Push has multi-device fan-out and dead-token deactivation).

---

**Phase 6 — notification-dispatcher** (the most complex module, ~60 min)

Read in this exact order: `ChannelFallbackChain` (the static `push→SMS→email` topology map) → `ResilienceConfig` (circuit breaker and retry settings — understand the numbers) → `ChannelSenderRegistry` (how Spring collects all `ChannelSender` beans into a map by channel) → `ResilientDispatchService` (read the `dispatch()` method line by line — this is where idempotency check, render, circuit breaker wrap, fallback cascade, and audit writes all happen) → `DeadLetterPublisher` (what happens to messages that exhaust all retries).

---

**Phase 7 — orchestrator + API + app** (the final picture, ~45 min)

In `notification-orchestrator` read: `FanOutService` (which channels a category fans out to, and how the idempotency key is derived) → `SequencingService` (Redis watermark for correlated event ordering) → `EventOrchestrationService` (the master `process()` method — this calls consent, then rules, then dispatch in a loop over candidate channels — this is the pipeline in action) → `KafkaConsumerConfig` (why manual ack mode matters) → `NotificationEventConsumer` (the `@KafkaListener` entry point) → `BundleSweepScheduler`. Then read the four API controllers in `notification-api` (they're thin wrappers, read quickly). Finish with `application.yml` in `notification-app` — every `${ENV_VAR:default}` property tells you what the platform needs to run — and finally `docker-compose.yml` to understand the full infrastructure stack.