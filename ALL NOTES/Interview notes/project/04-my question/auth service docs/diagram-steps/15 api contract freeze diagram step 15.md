---
notion_page_id: 3f5db6aa-17a8-818c-97f3-ef1f4c7f78b4
---
# 15 API Contract Freeze Diagram Step 15

## Contract Publication Flow

```mermaid
flowchart TD
    A[Controller DTO + Validation] --> B[OpenAPI Annotations]
    B --> C[Springdoc Generation]
    C --> D[/api-docs JSON]
    C --> E[/swagger-ui.html]
    D --> F[Postman / Consumer alignment]
    E --> F
    F --> G[Contract frozen for auth module]
```

## Error Contract Standardization

```mermaid
flowchart LR
    A[Exception] --> B[GlobalExceptionHandler]
    B --> C[ApiErrorResponse]
    C --> D[code + message + timestamp]
    D --> E[Consistent 4xx/5xx responses]
```

## Security and Docs Access

```mermaid
flowchart TD
    A[Request] --> B{Path}
    B -->|/swagger-ui.html or /api-docs| C[permitAll]
    B -->|/api/v1/auth/admin/**| D[hasRole ADMIN]
    B -->|/api/v1/auth/me| E[authenticated]
    B -->|public auth endpoints| C
```
