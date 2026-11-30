---
notion_page_id: 3f5db6aa-17a8-8148-9fa3-e31dcbeb2992
---
# 18 Secrets Config Hardening Diagram Step 18

## Secret Resolution Flow

```mermaid
flowchart TD
    A[Application startup] --> B[Read application.yml placeholders]
    B --> C[Resolve AUTH_DB_* and AUTH_JWT_SECRET from env]
    C --> D{all required values present?}
    D -->|Yes| E[Datasource + JWT provider initialize]
    D -->|No| F[Startup failure (fail fast)]
```

## Environment Separation

```mermaid
flowchart LR
    A[Code repository] --> A1[No real secrets]
    B[Local shell / CI secrets store] --> B1[Real secret values]
    B1 --> C[Runtime env vars]
    C --> D[Spring property binding]
```
