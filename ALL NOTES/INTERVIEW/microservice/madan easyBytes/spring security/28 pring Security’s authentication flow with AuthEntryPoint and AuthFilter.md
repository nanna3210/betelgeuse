---
notion_page_id: 3f5db6aa-17a8-8194-a0f7-d197bea59dab
---
```mermaid
flowchart TD
    A[User submits request] --> B{Is resource protected?}
    B -- No --> C[Request proceeds normally]
    B -- Yes --> D{Is user authenticated?}
    D -- Yes --> C
    D -- No --> E[ExceptionTranslationFilter intercepts]
    E --> F[AuthenticationEntryPoint triggers]
    F --> G[Redirect to login page or return 401]
    G --> H[User submits login POST with credentials]
    H --> I[UsernamePasswordAuthenticationFilter handles login]
    I --> J[attemptAuthentication called]
    J --> K[AuthenticationManager authenticates]
    K -- Success --> L[successfulAuthentication called]
    L --> M[User logged in, session updated, redirect to requested page]
    K -- Failure --> N[unsuccessfulAuthentication called]
    N --> G



```
#_____________________________________ 


```mermaid
flowchart TD
    %% Step 1: User Request
    A[User requests protected resource] --> B{Is resource protected?}
    B -- No --> C[Request proceeds normally]
    B -- Yes --> D{Is user authenticated?}
    D -- Yes --> C
    D -- No --> E[ExceptionTranslationFilter intercepts]

    %% Step 2: Authentication Entry Point
    E --> F[AuthenticationEntryPoint triggers]
    F --> G[Redirect to login page or return 401]

    %% Step 3: User submits login
    G --> H[User submits login POST with credentials]
    H --> I[UsernamePasswordAuthenticationFilter handles login]

    %% Step 4: Authentication Attempt
    I --> J["attemptAuthentication called"]
    J --> K[AuthenticationManager authenticates]

    %% Step 5: UserDetailsService lookup
    K --> L["UserDetailsService loads user by username"]
    L --> M["Returns UserDetails object with username, password and authorities"]

    %% Step 6: Password Check
    M --> N["PasswordEncoder checks password"]
    N --> O{Password matches?}

    %% Step 7: Authentication Result
    O -- Yes --> P["successfulAuthentication called"]
    P --> Q[SecurityContext updated, user logged in, redirect]
    O -- No --> R["unsuccessfulAuthentication called"]
    R --> G

    %% Styling
    classDef authFilter fill:#f9f,stroke:#333,stroke-width:1px;
    class I,J,K,L,M,N,O,P,R authFilter;



```