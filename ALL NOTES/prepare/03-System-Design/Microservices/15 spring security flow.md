---
notion_page_id: 3f5db6aa-17a8-816f-a9f6-cc122c0486c4
---
### Introduction to Spring Security Authentication and Authorization Flow

Spring Security's authentication and authorization processes are designed for servlet-based applications (e.g., web apps) and are highly modular, allowing customization via interfaces and configurable implementations. 

- **Authentication Flow**: Handles verifying user identity (e.g., via username/password). It involves creating an unauthenticated `Authentication` object from a request, processing it through an `AuthenticationManager` (which delegates to providers), and storing the authenticated result in a `SecurityContext` for the current thread or session.
- **Authorization Flow**: Occurs after authentication and decides if the authenticated user (via their `Authentication` and `GrantedAuthority` objects) can access a protected resource (e.g., URL or method). It uses modern components like `AuthorizationManager` or legacy ones like `AccessDecisionManager` to evaluate permissions.

Objects are typically created by the Spring container (via `@Bean` definitions or auto-configuration) and injected into filters, interceptors, or chains. The flow is triggered by HTTP requests processed through a `FilterChainProxy` (which manages security filters like `UsernamePasswordAuthenticationFilter`).

Below, I'll break it down step by step, covering authentication first, then authorization. For each key component, I'll specify:
- **Type**: Interface or class.
- **Default Implementation**: Common out-of-the-box class (if applicable).
- **Creator**: Who instantiates or loads the object.
- **Key Methods**: Methods central to the flow.
- **Role in Flow**: How it fits, including interactions.

This is based on Spring Security's servlet architecture for typical username/password scenarios.

### Step-by-Step Breakdown of Authentication Flow

The authentication flow starts when a user attempts to access a protected resource without credentials or submits credentials (e.g., via a login form). It ends with an authenticated `Authentication` object stored in the `SecurityContextHolder`, ready for authorization checks.

#### Step 1: Request for Protected Resource (Unauthenticated)
- An HTTP request hits the application. The `FilterChainProxy` (Spring Security's main filter chain manager) detects if authentication is required but missing.
- If credentials are needed, the flow triggers a challenge (e.g., redirect to login page).

Key Component: **AuthenticationEntryPoint**
- **Type**: Interface (`org.springframework.security.web.AuthenticationEntryPoint`).
- **Default Implementation**: Varies; e.g., `LoginUrlAuthenticationEntryPoint` for form login (redirects to a login page) or `HttpStatusEntryPoint` for API responses (sends 401 Unauthorized).
- **Creator**: Spring container (configured via `HttpSecurity` in security configuration, e.g., `formLogin()`).
- **Key Methods**: `commence(HttpServletRequest request, HttpServletResponse response, AuthenticationException authException)` – Sends a response to request credentials (e.g., redirect or WWW-Authenticate header).
- **Role in Flow**: Invoked by security filters (e.g., `ExceptionTranslationFilter`) when access is denied due to lack of authentication. Prompts the user for credentials, leading to Step 2.

#### Step 2: Credential Submission and Initial Authentication Object Creation
- User submits credentials (e.g., username/password via form POST). A filter intercepts the request and creates an unauthenticated `Authentication` object.

Key Component: **AbstractAuthenticationProcessingFilter**
- **Type**: Abstract class (`org.springframework.security.web.authentication.AbstractAuthenticationProcessingFilter`).
- **Default Implementation**: `UsernamePasswordAuthenticationFilter` (for form-based login).
- **Creator**: Spring container (added to the filter chain via `HttpSecurity.formLogin()`).
- **Key Methods**: `attemptAuthentication(HttpServletRequest request, HttpServletResponse response)` – Extracts credentials from the request and creates an unauthenticated `Authentication`; then calls `AuthenticationManager.authenticate()`. On success: Calls `successfulAuthentication()` (sets `Authentication` in `SecurityContextHolder`, notifies strategies); on failure: `unsuccessfulAuthentication()`.
- **Role in Flow**: Intercepts login requests (e.g., at `/login`). Creates an unauthenticated `Authentication` (e.g., `UsernamePasswordAuthenticationToken`) from request parameters. Passes it to the `AuthenticationManager` for verification. Handles post-authentication logic like session creation or remember-me.

Key Component: **Authentication**
- **Type**: Interface (`org.springframework.security.core.Authentication`).
- **Default Implementation**: `UsernamePasswordAuthenticationToken` (for username/password auth).
- **Creator**: Filters like `UsernamePasswordAuthenticationFilter` (from HTTP request data) or authentication providers (populated version on success).
- **Key Methods**: `getPrincipal()` (returns the identity, e.g., username or `UserDetails` post-auth); `getCredentials()` (e.g., password; cleared post-auth); `getAuthorities()` (collection of `GrantedAuthority`); `isAuthenticated()` (false pre-auth, true post-auth); `getName()` (username).
- **Role in Flow**: Represents the authentication request/response. Starts unauthenticated (created by filter). Passed to `AuthenticationManager.authenticate()`. Returned authenticated with `UserDetails` as principal and `GrantedAuthority` list. Stored in `SecurityContext`.

#### Step 3: Authentication Processing and User Loading
- The `AuthenticationManager` delegates to providers to verify credentials and load user details.

Key Component: **AuthenticationManager**
- **Type**: Interface (`org.springframework.security.authentication.AuthenticationManager`).
- **Default Implementation**: `ProviderManager`.
- **Creator**: Spring container (as a bean; often auto-configured).
- **Key Methods**: `authenticate(Authentication authentication)` – Delegates to providers; returns authenticated `Authentication` or throws `AuthenticationException`.
- **Role in Flow**: Orchestrates authentication. Receives unauthenticated `Authentication` from the filter. Iterates through `AuthenticationProvider`s. On success, returns populated `Authentication`. Can have a parent for fallback.

Key Component: **ProviderManager**
- **Type**: Class (implements `AuthenticationManager`).
- **Default Implementation**: N/A (it is the default).
- **Creator**: Spring container (with injected list of `AuthenticationProvider`s).
- **Key Methods**: `authenticate(Authentication authentication)` – Loops through providers; erases credentials post-success if configured (via `setEraseCredentialsAfterAuthentication(true)` – default true).
- **Role in Flow**: Implements delegation. Checks each provider's `supports()`; calls `authenticate()` on matching one. Clears sensitive data (e.g., password) from `Authentication` or `UserDetails` to prevent leaks.

Key Component: **AuthenticationProvider**
- **Type**: Interface (`org.springframework.security.authentication.AuthenticationProvider`).
- **Default Implementation**: `DaoAuthenticationProvider` (for DAO-based user loading).
- **Creator**: Spring container (beans injected into `ProviderManager`).
- **Key Methods**: `authenticate(Authentication authentication)` – Verifies credentials and returns authenticated `Authentication`; `supports(Class<?> authentication)` – Checks if it handles the `Authentication` type (e.g., `UsernamePasswordAuthenticationToken`).
- **Role in Flow**: Performs actual verification. For `DaoAuthenticationProvider`, calls `UserDetailsService.loadUserByUsername()` to load `UserDetails`, compares passwords (using `PasswordEncoder`), and populates `GrantedAuthority`. Returns new authenticated `Authentication` with `UserDetails` as principal.

Key Component: **UserDetailsService**
- **Type**: Interface (`org.springframework.security.core.userdetails.UserDetailsService`).
- **Default Implementation**: `InMemoryUserDetailsManager` (for testing) or `JdbcUserDetailsManager` (for database).
- **Creator**: Spring container (user-provided bean, e.g., integrating with JPA).
- **Key Methods**: `loadUserByUsername(String username)` – Returns `UserDetails` or throws `UsernameNotFoundException`.
- **Role in Flow**: Bridge to user store. Called by `AuthenticationProvider` to fetch `UserDetails` (including password and authorities). Enables custom user loading.

Key Component: **UserDetails**
- **Type**: Interface (`org.springframework.security.core.userdetails.UserDetails`).
- **Default Implementation**: `User` (simple class from Spring Security).
- **Creator**: Loaded by `UserDetailsService` (from database, LDAP, etc.).
- **Key Methods**: `getUsername()`, `getPassword()`, `getAuthorities()` (returns `GrantedAuthority` collection), `isAccountNonExpired()`, `isAccountNonLocked()`, `isCredentialsNonExpired()`, `isEnabled()`.
- **Role in Flow**: Represents loaded user. Set as `principal` in authenticated `Authentication`. Provides authorities for authorization. Password is encoded and compared during auth.

Key Component: **GrantedAuthority**
- **Type**: Interface (`org.springframework.security.core.GrantedAuthority`).
- **Default Implementation**: `SimpleGrantedAuthority` (string-based, e.g., "ROLE_USER").
- **Creator**: `AuthenticationProvider` (populated from `UserDetails`).
- **Key Methods**: `getAuthority()` – Returns string representation (e.g., "ROLE_ADMIN").
- **Role in Flow**: Represents permissions/roles. Loaded into `Authentication.getAuthorities()`. Used in authorization to check access.

#### Step 4: Storing the Authenticated Context
- Successful authentication stores the result for the request/session.

Key Component: **SecurityContext**
- **Type**: Interface (`org.springframework.security.core.context.SecurityContext`).
- **Default Implementation**: Simple holder (created via `SecurityContextHolder.createEmptyContext()`).
- **Creator**: Application code or filters (via `SecurityContextHolder`).
- **Key Methods**: `getAuthentication()`, `setAuthentication(Authentication authentication)`.
- **Role in Flow**: Holds the `Authentication`. Created empty, populated post-auth, and stored in `SecurityContextHolder`.

Key Component: **SecurityContextHolder**
- **Type**: Class (static utility).
- **Default Implementation**: Uses `ThreadLocal` strategy (MODE_THREADLOCAL).
- **Creator**: Spring container (configured at startup).
- **Key Methods**: `getContext()`, `setContext(SecurityContext context)`, `createEmptyContext()`, `clearContext()`.
- **Role in Flow**: Manages thread-local storage. Filter sets authenticated `SecurityContext` here. Cleared post-request. Allows access to `Authentication` anywhere (e.g., `SecurityContextHolder.getContext().getAuthentication()`).

#### Step 5: Success/Failure Handling
- On success: Filter notifies `SessionAuthenticationStrategy`, `RememberMeServices`, publishes events, and redirects (via `AuthenticationSuccessHandler`).
- On failure: Throws `AuthenticationException` (e.g., `BadCredentialsException`), handled by `AuthenticationFailureHandler`.

### Step-by-Step Breakdown of Authorization Flow

Authorization kicks in after authentication, when accessing a protected resource (e.g., URL via `SecurityFilterChain` or method via AOP interceptors). It evaluates the `Authentication`'s `GrantedAuthority` against rules. Modern flow uses `AuthorizationManager`; legacy uses voters/managers.

#### Step 1: Secure Object Invocation
- A request or method call triggers an interceptor/filter.

Key Component: **AbstractSecurityInterceptor**
- **Type**: Abstract class (base for interceptors).
- **Default Implementation**: `FilterSecurityInterceptor` (for HTTP), `MethodSecurityInterceptor` (for methods).
- **Creator**: Spring container (in `SecurityFilterChain` or method security config).
- **Key Methods**: Implicit: Calls authorization decision before/after invocation.
- **Role in Flow**: Wraps the secure object (e.g., `HttpServletRequest` or `MethodInvocation`). Supplies `Authentication` and object to the decision manager.

#### Step 2: Pre-Invocation Authorization Decision
- Checks if access is allowed before proceeding.

Key Component: **AuthorizationManager**
- **Type**: Interface (`org.springframework.security.authorization.AuthorizationManager`).
- **Default Implementation**: `AuthorityAuthorizationManager` (authority-based), `AuthenticatedAuthorizationManager` (auth level), `RequestMatcherDelegatingAuthorizationManager` (for HTTP delegation).
- **Creator**: Spring container (configured in `HttpSecurity.authorizeHttpRequests()` or `@EnableMethodSecurity`).
- **Key Methods**: `check(Supplier<Authentication> authentication, Object secureObject)` – Returns `AuthorizationDecision`; `verify(...)` – Throws `AccessDeniedException` on deny.
- **Role in Flow**: Modern core. Receives `Authentication` and object. Inspects `GrantedAuthority` via `Authentication.getAuthorities()`. Composes decisions (e.g., delegates by request matcher). Positive decision allows invocation.

Key Component: **AuthorizationDecision**
- **Type**: Class.
- **Default Implementation**: N/A (simple holder).
- **Creator**: `AuthorizationManager` during `check()`.
- **Key Methods**: Constructor with boolean (granted/denied).
- **Role in Flow**: Encapsulates decision. If positive, proceed; else deny.

Key Component: **RoleHierarchy** (and **RoleHierarchyImpl**)
- **Type**: Interface; class for impl.
- **Default Implementation**: `RoleHierarchyImpl`.
- **Creator**: Spring container (as bean).
- **Key Methods**: Builder methods like `role("ADMIN").implies("USER")`.
- **Role in Flow**: Enhances checks by implying hierarchies (e.g., ADMIN includes USER). Injected into managers/voters for evaluating `GrantedAuthority`.

#### Step 3: Legacy Decision (Backward Compatibility)
- For older configs.

Key Component: **AccessDecisionManager**
- **Type**: Interface.
- **Default Implementation**: `AffirmativeBased` (grants if any voter approves).
- **Creator**: Spring container (injected into interceptors).
- **Key Methods**: `decide(Authentication authentication, Object secureObject, Collection<ConfigAttribute> attrs)` – Throws `AccessDeniedException` on deny.
- **Role in Flow**: Polls voters using `Authentication` and attributes (e.g., required roles). Adapts to modern via wrappers.

Key Component: **AccessDecisionVoter**
- **Type**: Interface.
- **Default Implementation**: `RoleVoter` (role-based), `AuthenticatedVoter` (auth level).
- **Creator**: Spring container (list in manager).
- **Key Methods**: `vote(Authentication authentication, Object object, Collection<ConfigAttribute> attrs)` – Returns GRANTED/DENIED/ABSTAIN.
- **Role in Flow**: Votes by checking `GrantedAuthority` against attributes (e.g., "ROLE_USER").

#### Step 4: Post-Invocation Check (Optional)
- After execution, for return value filtering.

Key Component: **AfterInvocationManager** (and **AfterInvocationProviderManager**)
- **Type**: Interface; class for impl.
- **Default Implementation**: `AfterInvocationProviderManager`.
- **Creator**: Spring container (for method security).
- **Key Methods**: Implicit: Modifies return object or denies.
- **Role in Flow**: Post-execution, uses `GrantedAuthority` to filter results (e.g., hide sensitive data).

#### Step 5: Outcome
- Granted: Proceeds.
- Denied: Throws `AccessDeniedException`, handled by `AccessDeniedHandler` (e.g., 403 response).

### How Authentication and Authorization Tie Together
- Authentication produces the `Authentication` object with `GrantedAuthority` (from `UserDetails`).
- Authorization consumes it: Managers/voters inspect `getAuthorities()` to match rules (e.g., `@PreAuthorize("hasRole('USER')")`).
- The `SecurityContextHolder` bridges them, making `Authentication` available globally.

This covers the core flow; customizations (e.g., OAuth, JWT) extend these components. For code examples, refer to Spring docs.