---
notion_page_id: 3f5db6aa-17a8-81cb-abc9-ce79fef56f9a
---
**Answer: Ingestion happens in two places:**

### 1. **Primary Ingestion (Recommended) — Kafka** (Async, High Volume)

**Location:**
- **Class**: `NotificationEventConsumer` (in `notification-orchestrator` module)
- **Package**: `com.enterprise.notification.orchestrator.kafka`

**How it works:**
- Listens to Kafka topic: `notification.events.in` (configurable via `notification.kafka.topics.inbound`)
- Uses `@KafkaListener`
- Consumes `NotificationEvent` objects
- Forwards them to `EventOrchestrationService.process(event)`

This is the **main production path** — upstream systems (core banking, fraud engine, payments, etc.) publish events directly to Kafka.

---

### 2. **Secondary Ingestion — REST API** (Sync, for convenience)

**Location:**
- **Class**: `NotificationEventController`
- **Package**: `com.enterprise.notification.api.controller`
- **Endpoint**: `POST /api/v1/events`

**How it works:**
- Accepts `PublishEventRequest` via REST
- Converts it into a `NotificationEvent`
- Calls the same `EventOrchestrationService.process(event)` as Kafka path
- Returns immediate response with per-channel outcomes

This is useful for:
- Systems that cannot publish to Kafka (e.g., legacy systems, branch apps, test harnesses)
- Synchronous use cases

---

### Summary of Ingestion Flow

```mermaid
graph TD
    A[Upstream Systems] --> B[Kafka Topic: notification.events.in]
    A --> C[REST: POST /api/v1/events]
    B --> D[NotificationEventConsumer]
    C --> E[NotificationEventController]
    D --> F[EventOrchestrationService]
    E --> F
    F --> G[Consent → Rules → Dispatcher]
```

**Key Point**: Both paths eventually converge at **`EventOrchestrationService.process()`**, so the rest of the pipeline (consent, rules, templating, dispatch, audit) is identical.

Would you like me to show you the exact code for either the Kafka consumer or the REST controller?