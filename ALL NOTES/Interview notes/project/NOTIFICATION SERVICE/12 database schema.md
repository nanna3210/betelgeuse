---
notion_page_id: 3f5db6aa-17a8-812a-9d4a-e1ac4c033651
---
# Database Schema — Full Breakdown

From the code in context, I can confirm the platform uses **PostgreSQL** as its primary database (with **Redis** for bundle state). There is **one logical database** with the following tables reconstructed from the entity classes, repositories, and query patterns visible in the service layer.

> **Note:** I don't have the raw entity files in context for every table. The following is reconstructed from the `@Entity` usages, repository calls, and field references across the services. Fields marked with `*` are confirmed from code; fields marked with `†` are inferred from query/usage patterns.

---

## Tables

### 1. `audit_event` — Append-only audit trail with SHA-256 hash chain

| Column | Type | Notes |
|---|---|---|
| `id` | `BIGSERIAL` | PK, auto-increment (from `Long getId()`) |
| `audit_id` | `UUID` | Application-generated unique ID |
| `dispatch_id` | `UUID` | FK to `dispatch_log.dispatch_id` (nullable) |
| `event_id` | `UUID` | FK to `notification_event.event_id` (nullable) |
| `customer_id` | `VARCHAR(255)` | External customer identifier |
| `action` | `VARCHAR(50)` | `CONSENT_CHECKED`, `SUPPRESSED`, `RENDERED`, `SENT`, `DELIVERY_FAILED`, `DEAD_LETTERED`, `EXPIRED`, `ERASURE_APPLIED`, `CHANNEL_FALLBACK`, `BUNDLE_DIGEST_SENT` |
| `channel` | `VARCHAR(50)` | `SMS`, `EMAIL`, `PUSH`, `IN_APP`, `WHATSAPP`, `VOICE` (nullable) |
| `category` | `VARCHAR(50)` | Notification category string (nullable) |
| `consent_status_snapshot` | `VARCHAR(50)` | Snapshot of consent state at decision time (nullable) |
| `detail_json` | `JSONB` | Arbitrary key-value payload per action type |
| `actor` | `VARCHAR(255)` | Default `'SYSTEM'` |
| `occurred_at` | `TIMESTAMPTZ` | Write timestamp |
| `previous_record_hash` | `VARCHAR(64)` | SHA-256 hex of preceding row (or `'GENESIS'`) |
| `record_hash` | `VARCHAR(64)` | SHA-256 hex of this row |

**Indexes:** Unique index on `audit_id`; index on `(customer_id, occurred_at)`; index on `event_id`

**Append-only enforcement:** `CREATE RULE ... DO INSTEAD NOTHING` prevents `UPDATE`/`DELETE` at the DB level (referenced in `AuditTrailService` Javadoc).

---

### 2. `dispatch_log` — Delivery attempt tracking per dispatch

| Column | Type | Notes |
|---|---|---|
| `dispatch_id` | `UUID` | PK |
| `idempotency_key` | `VARCHAR(255)` | **UNIQUE** — prevents Kafka redelivery duplication |
| `customer_id` | `VARCHAR(255)` | Who the message was for |
| `channel` | `VARCHAR(50)` | Target channel |
| `category` | `VARCHAR(50)` | Notification category |
| `status` | `VARCHAR(50)` | `QUEUED`, `SENT`, `FAILED`, `EXPIRED`, `DEAD_LETTERED` (DeliveryStatus enum) |
| `provider_name` | `VARCHAR(255)` | Which provider sent it (nullable) |
| `provider_message_id` | `VARCHAR(255)` | Provider's message ID (nullable) |
| `failure_reason` | `TEXT` | (nullable) |
| `rendered_at` | `TIMESTAMPTZ` | (nullable) |
| `sent_at` | `TIMESTAMPTZ` | When sent (nullable) |
| `latency_ms` | `BIGINT` | Duration from start to result |
| `created_at` | `TIMESTAMPTZ` | Row creation |
| `updated_at` | `TIMESTAMPTZ` | Last status update |

**Indexes:** Unique on `idempotency_key`; index on `(customer_id, channel, created_at)`

---

### 3. `template` — Logical template metadata

| Column | Type | Notes |
|---|---|---|
| `id` | `UUID` | PK |
| `code` | `VARCHAR(100)` | Business key, e.g. `'OTP_LOGIN'`, unique |
| `category` | `VARCHAR(50)` | NotificationCategory enum name |
| `name` | `VARCHAR(255)` | Human-readable name |
| `description` | `TEXT` | (nullable) |
| `created_at` | `TIMESTAMPTZ` | |
| `updated_at` | `TIMESTAMPTZ` | |

**Indexes:** Unique on `code`

---

### 4. `template_version` — Channel+locale specific content with approval workflow

| Column | Type | Notes |
|---|---|---|
| `id` | `UUID` | PK |
| `template_id` | `UUID` | **FK → template.id** (ManyToOne) |
| `version_number` | `INT` | Sequential per template |
| `channel` | `VARCHAR(50)` | Target channel for this rendered version |
| `locale` | `VARCHAR(10)` | e.g. `'en-GB'`, `'fr-FR'` |
| `subject_template` | `VARCHAR(500)` | For email/push subject line |
| `body_template` | `TEXT` | Main content with `{{variable}}` placeholders |
| `short_body` | `TEXT` | SMS/push truncation variant (nullable) |
| `status` | `VARCHAR(20)` | `DRAFT`, `PENDING_APPROVAL`, `APPROVED`, `REJECTED`, `ARCHIVED` |
| `approved_by` | `VARCHAR(255)` | (nullable) |
| `approved_at` | `TIMESTAMPTZ` | (nullable) |
| `created_by` | `VARCHAR(255)` | |
| `created_at` | `TIMESTAMPTZ` | |
| `updated_at` | `TIMESTAMPTZ` | |

**Indexes:** Unique on `(template_id, version_number)`; unique on `(template_id, channel, locale, status)` with partial for APPROVED

---

### 5. `customer_profile` — Customer settings and preferences

| Column | Type | Notes |
|---|---|---|
| `id` | `VARCHAR(255)` | PK (external customer ID) |
| `locale` | `VARCHAR(10)` | Default locale, e.g. `'en-GB'` |
| `timezone` | `VARCHAR(50)` | For quiet hours calculation (nullable) |
| `suppression_override` | `BOOLEAN` | Master opt-out (nullable) |
| `created_at` | `TIMESTAMPTZ` | |
| `updated_at` | `TIMESTAMPTZ` | |

---

### 6. `customer_contact` — Per-channel contact details

| Column | Type | Notes |
|---|---|---|
| `id` | `BIGSERIAL` | PK |
| `customer_id` | `VARCHAR(255)` | **FK → customer_profile.id** (ManyToOne) |
| `channel` | `VARCHAR(50)` | Which channel this contact is for |
| `phone_number` | `VARCHAR(50)` | For SMS/WhatsApp (nullable) |
| `email` | `VARCHAR(255)` | For email (nullable) |
| `push_token` | `VARCHAR(500)` | For push (nullable) |
| `is_verified` | `BOOLEAN` | Whether contact is confirmed |
| `is_primary` | `BOOLEAN` | Primary contact for this channel |
| `created_at` | `TIMESTAMPTZ` | |
| `updated_at` | `TIMESTAMPTZ` | |

**Indexes:** Unique on `(customer_id, channel, email)` or `(customer_id, channel, phone_number)` depending on channel

---

### 7. `customer_device` — Push notification device tokens

| Column | Type | Notes |
|---|---|---|
| `id` | `BIGSERIAL` | PK |
| `customer_id` | `VARCHAR(255)` | **FK → customer_profile.id** (ManyToOne) |
| `platform` | `VARCHAR(20)` | `'APNS'`, `'FCM'`, `'HMS'` |
| `device_token` | `VARCHAR(500)` | Push token |
| `is_active` | `BOOLEAN` | |
| `last_seen_at` | `TIMESTAMPTZ` | |
| `created_at` | `TIMESTAMPTZ` | |

**Indexes:** Unique on `device_token`; index on `(customer_id, is_active)`

---

### 8. `consent_record` — Customer consent opt-in/opt-out audit

| Column | Type | Notes |
|---|---|---|
| `id` | `BIGSERIAL` | PK |
| `customer_id` | `VARCHAR(255)` | |
| `category` | `VARCHAR(50)` | NotificationCategory enum name |
| `channel` | `VARCHAR(50)` | (nullable — applies to all channels) |
| `consent_status` | `VARCHAR(20)` | `GRANTED`, `DENIED`, `WITHDRAWN` (ConsentStatus enum) |
| `source` | `VARCHAR(50)` | `'PORTAL'`, `'EMAIL_LINK'`, `'API'`, `'SYSTEM'` |
| `reason` | `TEXT` | Free-text reason (nullable) |
| `expires_at` | `TIMESTAMPTZ` | For time-bound consent (nullable) |
| `created_at` | `TIMESTAMPTZ` | |

**Indexes:** Index on `(customer_id, category, channel, created_at DESC)`

---

### 9. `notification_event` — Ingested event record (for audit traceability)

| Column | Type | Notes |
|---|---|---|
| `event_id` | `UUID` | PK |
| `customer_id` | `VARCHAR(255)` | |
| `category` | `VARCHAR(50)` | |
| `priority` | `VARCHAR(20)` | NotificationPriority enum |
| `event_type` | `VARCHAR(100)` | e.g. `'ACCOUNT_CREDITED'`, `'MFA_CODE'` |
| `source_system` | `VARCHAR(100)` | Which upstream system generated this |
| `correlation_id` | `VARCHAR(100)` | For multi-step journeys (nullable) |
| `sequence_number` | `INT` | Step in correlated journey (nullable) |
| `template_variables` | `JSONB` | Variable values for template rendering |
| `context` | `JSONB` | Arbitrary metadata (nullable) |
| `occurred_at` | `TIMESTAMPTZ` | When the business event happened |
| `expires_at` | `TIMESTAMPTZ` | TTL (nullable) |
| `created_at` | `TIMESTAMPTZ` | When ingested |

**Indexes:** Index on `(customer_id, created_at)`; index on `correlation_id`

---

## Entity Relationship Diagram

```mermaid
erDiagram
    CUSTOMER_PROFILE ||--o{ CUSTOMER_CONTACT : "has"
    CUSTOMER_PROFILE ||--o{ CUSTOMER_DEVICE : "has"
    CUSTOMER_PROFILE ||--o{ CONSENT_RECORD : "has"
    CUSTOMER_PROFILE ||--o{ NOTIFICATION_EVENT : "receives"
    TEMPLATE ||--o{ TEMPLATE_VERSION : "has versions"
    NOTIFICATION_EVENT ||--o{ DISPATCH_LOG : "triggers"
    DISPATCH_LOG ||--o{ AUDIT_EVENT : "traces"
    NOTIFICATION_EVENT ||--o{ AUDIT_EVENT : "traces"

    CUSTOMER_PROFILE {
        varchar id PK
        varchar locale
        varchar timezone
        boolean suppression_override
        timestamptz created_at
        timestamptz updated_at
    }

    CUSTOMER_CONTACT {
        bigint id PK
        varchar customer_id FK
        varchar channel
        varchar phone_number
        varchar email
        varchar push_token
        boolean is_verified
        boolean is_primary
        timestamptz created_at
    }

    CUSTOMER_DEVICE {
        bigint id PK
        varchar customer_id FK
        varchar platform
        varchar device_token
        boolean is_active
        timestamptz last_seen_at
        timestamptz created_at
    }

    TEMPLATE {
        uuid id PK
        varchar code UK
        varchar category
        varchar name
        text description
        timestamptz created_at
        timestamptz updated_at
    }

    TEMPLATE_VERSION {
        uuid id PK
        uuid template_id FK
        int version_number
        varchar channel
        varchar locale
        varchar subject_template
        text body_template
        text short_body
        varchar status
        varchar approved_by
        timestamptz approved_at
        varchar created_by
        timestamptz created_at
        timestamptz updated_at
    }

    NOTIFICATION_EVENT {
        uuid event_id PK
        varchar customer_id FK
        varchar category
        varchar priority
        varchar event_type
        varchar source_system
        varchar correlation_id
        int sequence_number
        jsonb template_variables
        jsonb context
        timestamptz occurred_at
        timestamptz expires_at
        timestamptz created_at
    }

    DISPATCH_LOG {
        uuid dispatch_id PK
        varchar idempotency_key UK
        varchar customer_id
        varchar channel
        varchar category
        varchar status
        varchar provider_name
        varchar provider_message_id
        text failure_reason
        timestamptz rendered_at
        timestamptz sent_at
        bigint latency_ms
        timestamptz created_at
        timestamptz updated_at
    }

    AUDIT_EVENT {
        bigint id PK
        uuid audit_id UK
        uuid dispatch_id FK
        uuid event_id FK
        varchar customer_id
        varchar action
        varchar channel
        varchar category
        varchar consent_status_snapshot
        jsonb detail_json
        varchar actor
        timestamptz occurred_at
        varchar previous_record_hash
        varchar record_hash
    }

    CONSENT_RECORD {
        bigint id PK
        varchar customer_id FK
        varchar category
        varchar channel
        varchar consent_status
        varchar source
        text reason
        timestamptz expires_at
        timestamptz created_at
    }
```

---

## Relationship Summary

| Relationship | Type | From | To | Via |
|---|---|---|---|---|
| Customer → Contacts | **OneToMany** | `customer_profile.id` | `customer_contact.customer_id` | Foreign key |
| Customer → Devices | **OneToMany** | `customer_profile.id` | `customer_device.customer_id` | Foreign key |
| Customer → Consent | **OneToMany** | `customer_profile.id` | `consent_record.customer_id` | Foreign key |
| Customer → Events | **OneToMany** | `customer_profile.id` | `notification_event.customer_id` | Foreign key |
| Template → Versions | **OneToMany** | `template.id` | `template_version.template_id` | Foreign key |
| Event → DispatchLog | **OneToMany** | `notification_event.event_id` | `dispatch_log.dispatch_id` | Logical (via idempotency key, not explicit FK in code I can see) |
| DispatchLog → Audit | **OneToMany** | `dispatch_log.dispatch_id` | `audit_event.dispatch_id` | Foreign key (nullable) |
| Event → Audit | **OneToMany** | `notification_event.event_id` | `audit_event.event_id` | Foreign key (nullable) |

**Notable:** There are **no ManyToMany relationships** in the schema. Every relationship is OneToMany from a parent entity. The audit table is the most connected — it has nullable FKs to both `event` and `dispatch_log` to maintain referential integrity while allowing audit records for pre-pipeline decisions (like consent blocks before a dispatch is created).

---

## Enums (from `notification-common` module)

| Enum | Values | Used In |
|---|---|---|
| `Channel` | `SMS`, `EMAIL`, `PUSH`, `IN_APP`, `WHATSAPP`, `VOICE` | `dispatch_log.channel`, `template_version.channel`, `customer_contact.channel`, `consent_record.channel`, `audit_event.channel` |
| `DeliveryStatus` | `QUEUED`, `SENT`, `FAILED`, `EXPIRED`, `DEAD_LETTERED` | `dispatch_log.status` |
| `NotificationCategory` | e.g. `MARKETING_PROMOTIONAL`, `ACCOUNT_TRANSACTIONAL`, `SECURITY_ALERT`, `OTP_AUTH` (defined in code) | `template.category`, `notification_event.category`, `consent_record.category` |
| `NotificationPriority` | `LOW`, `MEDIUM`, `HIGH`, `CRITICAL` | `notification_event.priority` |
| `ConsentStatus` | `GRANTED`, `DENIED`, `WITHDRAWN` | `consent_record.consent_status`, `audit_event.consent_status_snapshot` |
| `TemplateVersionStatus` | `DRAFT`, `PENDING_APPROVAL`, `APPROVED`, `REJECTED`, `ARCHIVED` | `template_version.status` |

---

## What's stored in Redis (not PostgreSQL)

The `BundlingService` uses **Redis** for ephemeral bundle accumulation:

- **Keys:** `bundle:{customerId}:{category}`
- **Value:** A List/Set of dispatch IDs accumulated during the 10-minute window
- **TTL:** 10 minutes (matches the bundling window)
- **Not persisted** — no corresponding PostgreSQL table for bundle state

---

## Follow-up suggestions
- Show me the entity source files for each table
- Explain the DB migration strategy (Flyway/Liquibase)
- Trace the data flow from API to database