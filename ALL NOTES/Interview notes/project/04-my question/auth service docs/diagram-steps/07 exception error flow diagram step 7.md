---
notion_page_id: 3f5db6aa-17a8-8138-b44a-ec8320ba62e9
---
# 07 Exception Error Flow Diagram Step 7

## End-to-End Error Handling Flow

```mermaid
flowchart TD
    A[HTTP Request] --> B[AuthController]
    B --> C{Error source}

    C -->|Validation| D[MethodArgumentNotValidException]
    C -->|Business Rule| E[Domain/Application Exception]
    C -->|Persistence/Infra| F[Runtime/DataAccess Exception]

    D --> G[GlobalExceptionHandler.handleValidation]
    E --> H{Exception Type}
    F --> I[Fallback handler]

    H -->|InvalidCredentialsException| H1[401 AUTH_INVALID_CREDENTIALS]
    H -->|InvalidRefreshTokenException| H2[401 AUTH_INVALID_REFRESH_TOKEN]
    H -->|UsernameAlreadyExistsException| H3[409 AUTH_USERNAME_EXISTS]
    H -->|NotFound or IllegalState| H4[400/404 mapped error]

    G --> J[ErrorResponse JSON]
    H1 --> J
    H2 --> J
    H3 --> J
    H4 --> J
    I --> K[500 AUTH_INTERNAL_ERROR]
    K --> J

    J --> L[Consistent error contract]
```

## Error Mapping Sequence

```mermaid
sequenceDiagram
    participant C as Client
    participant Ctrl as AuthController
    participant U as UseCase
    participant R as Repository/Adapter
    participant GEH as GlobalExceptionHandler

    C->>Ctrl: request
    Ctrl->>U: execute(...)
    U->>R: repository call

    alt business error
      U-->>Ctrl: throw InvalidCredentialsException
      Ctrl-->>GEH: exception bubbles
      GEH-->>C: 401 + ErrorResponse
    else validation error
      Ctrl-->>GEH: MethodArgumentNotValidException
      GEH-->>C: 400 + field errors
    else infra error
      R-->>U: throw DataAccessException
      U-->>Ctrl: runtime exception
      Ctrl-->>GEH: fallback handler
      GEH-->>C: 500 + generic error code
    end
```

## Error Contract Shape

```mermaid
classDiagram
    class ErrorResponse {
      +String code
      +String message
      +String path
      +Instant timestamp
      +List~FieldError~ fieldErrors
    }

    class FieldError {
      +String field
      +String message
    }

    ErrorResponse "1" o-- "0..*" FieldError
```
