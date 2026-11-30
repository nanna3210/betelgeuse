---
notion_page_id: 3f5db6aa-17a8-81e4-bd80-d71fc4af74f9
---
```mermaid
flowchart TD
    %% Incoming request
    A[Incoming HTTP Request] --> B[Servlet FilterChain]
    
    %% Security entry point
    B --> C[Delegating Filter Proxy]
    C --> D[Spring Security FilterChain]

    %% Filters in order simplified
    D --> D1[Security Context Persistence Filter]
    D --> D2[Header Writer Filter]
    D --> D3[Cors Filter]
    D --> D4[Csrf Filter]
    D --> D5[Logout Filter]
    D --> D6[Authentication Filter]
    D --> D7[Anonymous Authentication Filter]
    D --> D8[Session Management Filter]
    D --> D9[Exception Translation Filter]
    D --> D10[Filter Security Interceptor]

    %% HttpSecurity configuration
    D10 --> H[HttpSecurity Configuration]
    H --> H1[Authentication Methods]
    H --> H2[Authorization Rules]
    H --> H3[CSRF and CORS]
    H --> H4[Session Management]
    H --> H5[Headers]
    H --> H6[Exception Handling]
    H --> H7[Custom Filters]
    H --> H8[Advanced Integrations]

    %% Authorization rules examples
    H2 --> A1[Lambda DSL]
    H2 --> A2[Ant Pattern]
    H2 --> A3[Regex Matcher]
    H2 --> A4[Method Level Security]
    H2 --> A5[Custom Authorization Manager]

    %% Authentication flow
    D6 --> U[Authentication Manager]
    U --> P[Authentication Provider Dao]
    P --> Q[UserDetailsService]
    Q --> R[UserDetails or User object]
    P --> S[Password Encoder]
    S --> T[Password Match Check]
    T --> U1[Authentication Success SecurityContext]
    T --> U2[Authentication Failure Exception]
    Q --> V[UserDetailsManager]
    R --> W[Granted Authority Roles]

    %% Controller finally
    D10 --> Z[Dispatcher Servlet Controller]

```