---
notion_page_id: 3f5db6aa-17a8-81da-a80c-f0f81482a544
---

# API Routes Overview

The platform exposes REST endpoints under `/api/v1/` across several controllers. Here's how they're organized:

## Controllers and Their Routes

| Controller | Base Path | Purpose |
|---|---|---|
| `NotificationEventController` | `/api/v1/events` | Publish notification events (REST alternative to Kafka) |
| `TemplateController` | `/api/v1/templates` | Template CMS with versioning and approval workflow |
| `ConsentController` | `/api/v1/consent` | Customer consent opt-in/opt-out management |
| `AuditController` | `/api/v1/audit` | Audit trail querying and chain integrity verification |

## Route Details

### Event Ingestion — `NotificationEventController`

**`POST /api/v1/events`** — Accepts a `PublishEventRequest` body, constructs a `NotificationEvent`, and drives it through the full orchestration pipeline synchronously. Returns per-channel outcomes (DELIVERED, BLOCKED, SUPPRESSED, etc.).

```java
// From notification-api/src/main/java/com/enterprise/notification/api/controller/NotificationEventController.java
@PostMapping
public ResponseEntity<?> publish(@Valid @RequestBody PublishEventRequest request) {
    UUID eventId = UUID.randomUUID();
    NotificationEvent event = new NotificationEvent(
        eventId, request.correlationId(), request.sequenceNumber(),
        request.customerId(), request.category(), request.priorityOverride(),
        request.eventType(), request.sourceSystem(), request.templateVariables(),
        request.context(), Instant.now(), request.expiresAt(),
        request.bypassSuppression(), request.preferredLocale()
    );
    var outcome = orchestrationService.process(event);
    // maps to PublishEventResponse with per-channel outcomes
}
```

### Template CMS — `TemplateController`

| Method | Path | Action |
|---|---|---|
| `POST` | `/api/v1/templates` | Create a new logical template (business key) |
| `POST` | `/api/v1/templates/{templateId}/versions` | Create a DRAFT version for a channel+locale |
| `POST` | `/api/v1/templates/versions/{versionId}/submit` | Submit DRAFT for compliance scan & approval |
| `POST` | `/api/v1/templates/versions/{versionId}/approve` | Approve a PENDING_APPROVAL version (makes it live) |
| `POST` | `/api/v1/templates/versions/{versionId}/reject` | Reject with a reason |
| `POST` | `/api/v1/templates/versions/{versionId}/retire` | Retire an APPROVED version |
| `GET` | `/api/v1/templates/pending-approval` | List all versions awaiting approval |

The template lifecycle is: **DRAFT → SUBMITTED → PENDING_APPROVAL → APPROVED** (or REJECTED), then APPROVED → RETIRED.

### Consent — `ConsentController`

**`POST /api/v1/consent/{customerId}`** — Accepts a `ConsentUpdateRequest` body with a purpose and action (`OPT_IN` or `OPT_OUT`). Returns the updated consent status with a timestamp.

### Audit — `AuditController`

| Method | Path | Action |
|---|---|---|
| `GET` | `/api/v1/audit/events` | Query audit events with filters (customerId, action, date range) |
| `GET` | `/api/v1/audit/chain/verify` | Run SHA-256 hash chain integrity check |

## Request Flow

```mermaid
sequenceDiagram
    participant Client
    participant Controller
    participant Orchestrator
    participant Dispatcher
    participant Audit

    Client->>Controller: POST /api/v1/events
    Controller->>Orchestrator: process(event)
    Orchestrator->>Orchestrator: consent check, rules eval, sequencing
    Orchestrator->>Dispatcher: dispatch(command)
    Dispatcher->>Dispatcher: idempotency, render, circuit breaker, retry
    Dispatcher->>Audit: record every step
    Dispatcher-->>Orchestrator: DispatchOutcome
    Orchestrator-->>Controller: OrchestrationOutcome
    Controller-->>Client: PublishEventResponse
```

## Key DTOs

All request/response types live in `notification-api/src/main/java/com/enterprise/notification/api/dto/ApiDtos.java`:

- **`PublishEventRequest`** — inbound event with customerId, category, templateVariables, etc.
- **`PublishEventResponse`** — eventId + list of `ChannelOutcomeDto` (channel, status, detail)
- **`ConsentUpdateRequest`** / **`ConsentUpdateResponse`** — opt-in/opt-out
- **`CreateTemplateVersionRequest`** / **`TemplateVersionResponse`** — template versioning
- **`ApiError`** — standard error envelope with errorCode, message, timestamp

## Error Handling

Every controller wraps its logic in try-catch blocks and returns `ApiError` responses with appropriate HTTP status codes (400 for bad request/illegal state, 500 for unexpected errors). The `ApiError` record auto-timestamps on construction.

## Follow-up suggestions
- Show me the orchestration pipeline flow
- Trace how consent checking works
- What are the template version states?