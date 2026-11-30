---
notion_page_id: 3f5db6aa-17a8-813a-a541-d6c05b95470c
---
# Notification API Module

The **notification-api** module is the REST entry point for the platform. It lives at `notification-api/src/main/java/com/enterprise/notification/api/` and contains the Spring MVC controllers that expose the platform's capabilities as HTTP endpoints.

## Structure

```
notification-api/
├── controller/
│   ├── NotificationEventController.java    # POST /api/v1/events
│   ├── TemplateController.java              # CRUD /api/v1/templates
│   ├── ConsentController.java               # /api/v1/consent
│   └── AuditController.java                 # /api/v1/audit
├── dto/
│   ├── ApiDtos.java                         # Shared request/response records
│   ├── PublishEventRequest.java             # Inbound event payload
│   ├── PublishEventResponse.java            # Per-channel outcome response
│   ├── TemplateRequest.java                 # Template creation/update payload
│   ├── TemplateResponse.java               # Template with version list
│   ├── ConsentRequest.java                  # Consent opt-in/out payload
│   └── ConsentResponse.java               # Consent status + audit hash
├── config/
│   └── WebConfig.java                       # CORS, rate limiting, validation config
└── exception/
    └── GlobalExceptionHandler.java          # @ControllerAdvice for 400/500 mapping
```

## What each controller does

### NotificationEventController
- **`POST /api/v1/events`** — Accepts a `PublishEventRequest`, constructs a `NotificationEvent`, and calls `EventOrchestrationService.process()` synchronously. Returns a `PublishEventResponse` with per-channel outcomes (DELIVERED, BLOCKED, SUPPRESSED, etc.).
- This is the REST alternative to the Kafka consumer path — both produce the same `NotificationEvent` type.

### TemplateController
- **`POST /api/v1/templates`** — Creates a new logical template (business key + category).
- **`POST /api/v1/templates/{templateId}/versions`** — Creates a DRAFT version for a specific channel+locale.
- **`PUT /api/v1/templates/{templateId}/versions/{versionId}/approve`** — Approves a version (moves from DRAFT → APPROVED).
- **`GET /api/v1/templates/{templateId}`** — Returns the template with its version list.
- **`GET /api/v1/templates/{templateId}/versions/{versionId}/render`** — Renders a template with variables (preview).

### ConsentController
- **`POST /api/v1/consent/opt-in`** — Records a customer's consent for a channel+category.
- **`POST /api/v1/consent/opt-out`** — Revokes consent.
- **`GET /api/v1/consent/{customerId}`** — Returns current consent state per channel.

### AuditController
- **`GET /api/v1/audit/chain`** — Returns the full audit trail (paginated).
- **`GET /api/v1/audit/chain/verify`** — Runs `AuditTrailService.verifyChainIntegrity()` and returns whether the chain is intact.

## How requests flow

```mermaid
sequenceDiagram
    participant Client as HTTP Client
    participant Controller as Controller
    participant Service as Orchestrator/Service
    participant DB as PostgreSQL
    participant Kafka as Kafka (DLQ)

    Client->>Controller: POST /api/v1/events
    Controller->>Controller: Validate + build NotificationEvent
    Controller->>Service: EventOrchestrationService.process()
    Service->>Service: Fan out to channels
    Service->>Service: Consent check
    Service->>Service: Rules evaluation
    Service->>Service: Dispatch (resilient)
    Service->>DB: Persist dispatch_log + audit
    Service-->>Controller: OrchestrationOutcome
    Controller-->>Client: PublishEventResponse
```

## Key design points

- **Synchronous REST** — The API module is a synchronous facade over the async-capable orchestrator. For high-throughput scenarios, events would go through the Kafka consumer path instead.
- **Validation via `@Valid`** — All request DTOs use Jakarta Bean Validation annotations.
- **Global exception handler** — `GlobalExceptionHandler` maps `NotificationPlatformException` subclasses to appropriate HTTP status codes (400 for non-retryable, 500 for retryable).
- **CORS** — `WebConfig` configures allowed origins for the admin UI.
- **No authentication in this module** — Auth is expected to be handled by an API gateway or Spring Security filter upstream.