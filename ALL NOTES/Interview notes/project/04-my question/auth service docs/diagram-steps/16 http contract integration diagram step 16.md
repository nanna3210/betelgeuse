---
notion_page_id: 3f5db6aa-17a8-81ea-8ef7-d304c0c26874
---
# 16 HTTP Contract Integration Diagram Step 16

## SpringBoot + MockMvc + Testcontainers Flow

```mermaid
flowchart TD
    A[JUnit test start] --> B[Start MySQL Testcontainer]
    B --> C[Bind datasource via DynamicPropertySource]
    C --> D[Spring context + Flyway migrations]
    D --> E[MockMvc sends real HTTP requests]
    E --> F[Security filters + controllers + use cases + repositories]
    F --> G[MySQL persistence assertions via responses]
```

## HTTP Contract Cases

```mermaid
flowchart LR
    A[Register request] --> A1[201 + token pair]
    A1 --> B[/me with token]
    B --> B1[200 user payload]
    C[/admin/ping with USER token] --> C1[403 AUTH_FORBIDDEN]
    D[Repeated wrong login] --> D1[429 AUTH_LOGIN_TEMP_BLOCKED]
```
