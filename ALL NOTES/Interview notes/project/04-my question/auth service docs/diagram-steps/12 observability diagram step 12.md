---
notion_page_id: 3f5db6aa-17a8-81ef-9d84-eb8e1d200ab9
---
# 12 Observability Diagram Step 12

## Correlation ID Lifecycle

```mermaid
flowchart TD
    A[Incoming HTTP request] --> B[CorrelationIdFilter]
    B --> C{X-Correlation-Id present?}
    C -->|Yes| D[Use incoming value]
    C -->|No| E[Generate UUID]
    D --> F[Put MDC correlationId]
    E --> F
    F --> G[Call next filter/controller]
    G --> H[Set response X-Correlation-Id]
    H --> I[Log method/path/status/duration]
    I --> J[Clear MDC]
```

## Error Trace Flow

```mermaid
sequenceDiagram
    participant C as Client
    participant F as CorrelationIdFilter
    participant API as Controller/UseCase
    participant GEH as GlobalExceptionHandler
    participant L as Logger

    C->>F: request
    F->>F: set MDC(correlationId)
    F->>API: continue
    API-->>GEH: exception
    GEH->>L: log code + path + message (same correlationId)
    GEH-->>C: ApiErrorResponse
    F->>L: request summary log
```

## Log Correlation View

```mermaid
flowchart LR
    A[Request log line] --> D[shared corr id]
    B[Business warning/error line] --> D
    C[GlobalExceptionHandler line] --> D
    D --> E[Single traceable request story]
```
