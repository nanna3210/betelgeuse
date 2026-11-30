---
notion_page_id: 3f5db6aa-17a8-8184-94af-ed5eddcdabd6
---
# 13 Request Source Tracing Diagram Step 13

## Request Observability Dimensions

```mermaid
flowchart LR
    A[HTTP Request] --> B[CorrelationIdFilter]
    B --> C[Correlation ID]
    B --> D[Client IP]
    B --> E[User-Agent]
    C --> F[Log Context]
    D --> F
    E --> F
    F --> G[Trace + Audit friendly logs]
```

## Client IP Resolution

```mermaid
flowchart TD
    A[Incoming request] --> B{X-Forwarded-For present?}
    B -->|Yes| C[Take first IP in list]
    B -->|No| D[Use remoteAddr]
    C --> E[clientIp in logs]
    D --> E
```
