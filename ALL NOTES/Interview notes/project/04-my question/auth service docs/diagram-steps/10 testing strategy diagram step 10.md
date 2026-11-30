---
notion_page_id: 3f5db6aa-17a8-81b3-a827-ea3026deea04
---
# 10 Testing Strategy Diagram Step 10

## Test Pyramid for Auth Service

```mermaid
flowchart TD
    A[Automated Test Suite] --> B[Unit Tests]
    A --> C[WebMvc Security Tests]
    A --> D[Future Integration Tests]

    B --> B1[RegisterUseCaseTest]
    B --> B2[LoginUseCaseTest]
    B --> B3[RefreshTokenUseCaseTest]

    C --> C1[AuthControllerSecurityTest]
    C1 --> C2[/auth/me -> 401,200]
    C1 --> C3[/auth/admin/ping -> 403,200]

    D --> D1[Flyway + JPA + MySQL path]
    D --> D2[Token lifecycle end-to-end]
```

## Unit Test Interaction Pattern

```mermaid
sequenceDiagram
    participant T as Unit Test
    participant U as UseCase
    participant R as Repository Port
    participant S as Service/Provider Mock

    T->>U: execute(command)
    U->>R: query/save
    U->>S: helper call
    R-->>U: controlled mock response
    S-->>U: controlled mock response
    U-->>T: result/exception
    T->>T: assert output + side effects
```

## Security Test Flow (`WebMvcTest`)

```mermaid
flowchart LR
    A[MockMvc request] --> B[SecurityFilterChain]
    B --> C[JwtAuthenticationFilter]
    C --> D{Token + roles}
    D -->|missing/invalid| E[401 entry point]
    D -->|valid USER| F{endpoint policy}
    D -->|valid ADMIN| F
    F -->|admin endpoint + USER| G[403 access denied]
    F -->|policy satisfied| H[Controller executes]
```
