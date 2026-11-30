---
notion_page_id: 3f5db6aa-17a8-8155-9919-cac6887210e3
---
Alright Nav, let’s move into **security/session data caching** — another real‑world scenario in banking/insurance. Authentication and authorization checks (like **JWT validation** or **user permission lookups**) are expensive if repeated for every request. Caching them makes the system faster and reduces load on DB/identity servers.

---

## ⚙️ Industry Example: Caching User Permissions

Imagine a **banking app** where every API call needs to check if a user has permission to perform an action (like “apply for loan” or “view premium quote”). Permissions are stored in DB or fetched from an IAM service.

### **Service Layer**

```java
@Service
public class PermissionService {

    private final PermissionRepository permissionRepository;

    public PermissionService(PermissionRepository permissionRepository) {
        this.permissionRepository = permissionRepository;
    }

    @Cacheable(value = "userPermissions", key = "#userId")
    public Set<String> getPermissionsForUser(Long userId) {
        // Expensive DB call
        return permissionRepository.findPermissionsByUserId(userId);
    }

    @CacheEvict(value = "userPermissions", key = "#userId")
    public void invalidatePermissions(Long userId) {
        // Called when user roles/permissions change
    }
}
```

### **Usage in Security Filter**

```java
@Component
public class AuthorizationFilter extends OncePerRequestFilter {

    private final PermissionService permissionService;

    public AuthorizationFilter(PermissionService permissionService) {
        this.permissionService = permissionService;
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request,
                                    HttpServletResponse response,
                                    FilterChain filterChain)
                                    throws ServletException, IOException {
        Long userId = extractUserIdFromJwt(request);

        Set<String> permissions = permissionService.getPermissionsForUser(userId);

        if (!permissions.contains("APPLY_LOAN")) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Not authorized");
            return;
        }

        filterChain.doFilter(request, response);
    }
}
```

---

## 🗄️ What Gets Cached

- **Cache name**: `userPermissions`
- **Key**: `userId` (e.g., `501`)
- **Value**: Set of permissions like `["VIEW_PREMIUM", "APPLY_LOAN", "UPDATE_PROFILE"]`.

So when user `501` makes multiple requests:

- **First request** → DB hit → permissions cached.
- **Subsequent requests** → permissions returned instantly from cache.

---

## 🖼️ Mermaid Diagram: Permission Cache Flow

```mermaid
flowchart TD

    A["Client Request with JWT"]
        --> B["Authorization Filter"]

    B --> C{"Check Cache<br/>userPermissions[userId]"}

    C -->|Hit| D["Return cached permissions"]

    C -->|Miss| E["Fetch permissions from DB"]

    E --> F["Store permissions in Cache"]

    F --> D

    D --> G["Authorize or Reject Request"]
```

---

## 🎯 Interview Angle

If asked _“How would you use caching in security/session management?”_, you can say:

> “I cache user permissions keyed by userId. On the first request, permissions are fetched from DB and cached. Subsequent requests use the cached set, avoiding repeated DB hits. When roles change, I evict the cache entry. This balances performance with correctness in authentication flows.”

---

## 🚀 Next Step
This is actually a **very common enterprise authorization pattern** used in banking, insurance, healthcare, and fintech.

Examples:

- OTP verification valid for **10 minutes**
    
- Loan application approval valid for **10 minutes**
    
- Premium quote valid for **10 minutes**
    
- Password reset token valid for **15 minutes**
    
- High-value transaction authorization valid for **5 minutes**
    

The important thing is:

> The permission is **temporary**, not permanent.

---

# Problem Statement

Suppose the user clicks **Apply Loan**.

Normally RBAC checks

```
Does user have ROLE_CUSTOMER?
```

But your requirement is

```
Customer may apply for loan
ONLY
within next 10 minutes.
```

After 10 minutes

```
403 Forbidden
```

---

# Enterprise Architecture

```
                    +----------------+
                    | Authentication |
                    +-------+--------+
                            |
                        JWT Token
                            |
                            v
                 +--------------------+
                 | Permission Service |
                 +---------+----------+
                           |
          Generates Temporary Permission
                           |
                           v
                     Redis (TTL=10m)
                           |
                           |
        Every API Request checks Redis
```

---

# Temporary Permission with Redis TTL — Full Implementation

Let me build this **end-to-end** for your loan-apply scenario. I'll show the code, then the diagrams.

---

## 🎯 The Requirement (Restated)

| Rule | Detail |
|---|---|
| **Who** | Only `ROLE_CUSTOMER` users |
| **What** | Apply for loan (`APPLY_LOAN` permission) |
| **When** | Only within a **10-minute window** |
| **After 10 min** | `403 Forbidden` |
| **Cleanup** | None — Redis TTL handles it |

---

## 🏗️ Architecture Overview

```mermaid
flowchart TB
    A["User logs in"] --> B["JWT issued<br/>(who you are)"]
    B --> C["POST /loan/request"]
    C --> D["Eligibility checks<br/>KYC, credit, fraud"]
    D -->|"pass"| E["Store in Redis:<br/>bank:permission:customer:101:APPLY_LOAN<br/>value=true<br/>TTL=600s"]
    D -->|"fail"| F["403 Forbidden"]
    E --> G["User calls<br/>POST /loan/apply"]
    G --> H["Authorization Filter"]
    H --> I{"Redis lookup<br/>permission key"}
    I -->|"exists"| J["✅ Proceed to controller"]
    I -->|"missing/expired"| K["403 Forbidden"]

    style E fill:#800000,color:#fff
    style I fill:#800000,color:#fff
    style J fill:#e6ffe6,stroke:#00aa00
    style K fill:#ffe6e6,stroke:#cc0000
```

---

# 💻 The Code

## 1. Constants

```java
public final class PermissionKeys {
    private PermissionKeys() {}

    private static final String APP = "bank";
    private static final String ENV = "prod";

    public static String forCustomer(Long customerId, String permission) {
        return APP + ":" + ENV + ":permission:customer:" + customerId + ":" + permission;
    }

    public static final String APPLY_LOAN = "APPLY_LOAN";
    public static final Duration LOAN_PERMISSION_TTL = Duration.ofMinutes(10);
}
```

**Why the long prefix?** Namespacing. In a shared Redis you want `bank:prod:...` so nothing collides with other apps, other environments.

---

## 2. The Permission Service

```java
@Service
public class TemporaryPermissionService {

    private final RedisTemplate<String, String> redisTemplate;

    public TemporaryPermissionService(RedisTemplate<String, String> redisTemplate) {
        this.redisTemplate = redisTemplate;
    }

    /** Grant a temporary permission with TTL. */
    public void grant(Long customerId, String permission, Duration ttl) {
        String key = PermissionKeys.forCustomer(customerId, permission);
        redisTemplate.opsForValue().set(key, "true", ttl);
    }

    /** Check whether the permission exists. Returns false if expired. */
    public boolean has(Long customerId, String permission) {
        String key = PermissionKeys.forCustomer(customerId, permission);
        return Boolean.TRUE.equals(redisTemplate.hasKey(key));
    }

    /** Optional: revoke immediately (e.g. after use). */
    public void revoke(Long customerId, String permission) {
        redisTemplate.delete(PermissionKeys.forCustomer(customerId, permission));
    }
}
```

**The key insight:** `set(key, "true", ttl)` — the TTL is the entire expiry mechanism. No cron. No scheduler. Redis self-cleans.

---

## 3. Loan Request Controller — Step 1

```java
@RestController
@RequestMapping("/loan")
public class LoanController {

    private final LoanEligibilityService eligibilityService;
    private final TemporaryPermissionService permissionService;

    public LoanController(LoanEligibilityService eligibilityService,
                          TemporaryPermissionService permissionService) {
        this.eligibilityService = eligibilityService;
        this.permissionService = permissionService;
    }

    @PostMapping("/request")
    @PreAuthorize("hasRole('CUSTOMER')")
    public LoanRequestResponse requestLoan(@AuthenticationPrincipal JwtUser user) {

        Long customerId = user.getCustomerId();

        // 1. Business checks: KYC, credit, fraud, eligibility
        EligibilityResult result = eligibilityService.check(customerId);

        if (!result.isEligible()) {
            throw new ForbiddenException(result.getReason());
        }

        // 2. Grant temporary APPLY_LOAN permission for 10 minutes
        permissionService.grant(
            customerId,
            PermissionKeys.APPLY_LOAN,
            PermissionKeys.LOAN_PERMISSION_TTL
        );

        return new LoanRequestResponse(
            "Permission Granted",
            "10 minutes",
            Instant.now().plus(PermissionKeys.LOAN_PERMISSION_TTL)
        );
    }

    @PostMapping("/apply")
    public LoanApplicationResponse applyLoan(@AuthenticationPrincipal JwtUser user,
                                             @RequestBody LoanApplicationRequest req) {
        // Note: no @PreAuthorize here — the filter checks Redis
        Long customerId = user.getCustomerId();
        return new LoanApplicationResponse("Submitted", customerId);
    }
}
```

**Why `@PreAuthorize("hasRole('CUSTOMER')")` on `/request`?** That's the RBAC gate — role check. The temporary permission is **on top of** RBAC, not instead of it.

---

## 4. The Filter — Step 2 (the heart of the design)

```java
@Component
public class TemporaryPermissionFilter extends OncePerRequestFilter {

    private final TemporaryPermissionService permissionService;

    public TemporaryPermissionFilter(TemporaryPermissionService permissionService) {
        this.permissionService = permissionService;
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request,
                                    HttpServletResponse response,
                                    FilterChain chain) throws ServletException, IOException {

        // Only guard the apply endpoint
        if (!isLoanApplyRequest(request)) {
            chain.doFilter(request, response);
            return;
        }

        // 1. Extract JWT-authenticated user (JWT filter runs earlier)
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null || !(auth.getPrincipal() instanceof JwtUser user)) {
            writeForbidden(response, "Unauthenticated");
            return;
        }

        // 2. Check the temporary permission in Redis
        boolean allowed = permissionService.has(
            user.getCustomerId(),
            PermissionKeys.APPLY_LOAN
        );

        if (!allowed) {
            writeForbidden(response, "Permission expired or not granted");
            return;
        }

        // 3. Allowed → continue to controller
        chain.doFilter(request, response);
    }

    private boolean isLoanApplyRequest(HttpServletRequest req) {
        return "POST".equalsIgnoreCase(req.getMethod())
            && "/loan/apply".equals(req.getRequestURI());
    }

    private void writeForbidden(HttpServletResponse response, String reason)
            throws IOException {
        response.setStatus(HttpServletResponse.SC_FORBIDDEN);
        response.setContentType("application/json");
        response.getWriter().write(
            "{\"error\":\"Forbidden\",\"reason\":\"" + reason + "\"}"
        );
    }
}
```

---

## 5. Wiring the Filter

```java
@Configuration
public class SecurityConfig {

    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http,
                                           JwtAuthenticationFilter jwtFilter,
                                           TemporaryPermissionFilter permFilter)
                                           throws Exception {

        http
            .csrf(csrf -> csrf.disable())
            .authorizeHttpRequests(auth -> auth
                .requestMatchers("/loan/request").authenticated()
                .requestMatchers("/loan/apply").authenticated()
                .anyRequest().permitAll()
            )
            .addFilterBefore(jwtFilter, UsernamePasswordAuthenticationFilter.class)
            .addFilterAfter(permFilter, JwtAuthenticationFilter.class);

        return http.build();
    }
}
```

**Order matters:**
1. **JWT filter first** → sets `SecurityContextHolder` with the user
2. **Permission filter second** → reads Redis using the authenticated user

---

## 6. Redis Configuration (with `StringRedisTemplate`)

Since we're only storing `"true"` strings, use `StringRedisTemplate` — simpler and faster.

```java
@Configuration
public class RedisConfig {

    @Bean
    public StringRedisTemplate stringRedisTemplate(RedisConnectionFactory factory) {
        return new StringRedisTemplate(factory);
    }
}
```

---

# 🎬 Full Request Flow

```mermaid
sequenceDiagram
    participant U as User
    participant JWT as JWT Filter
    participant C as LoanController
    participant E as EligibilityService
    participant P as PermissionService
    participant R as Redis
    participant F as PermissionFilter

    Note over U,R: Step 1 — Request permission
    U->>JWT: POST /loan/request (JWT)
    JWT->>C: Authenticated as user 101
    C->>E: check(101)
    E-->>C: eligible=true
    C->>P: grant(101, APPLY_LOAN, 10m)
    P->>R: SET bank:prod:permission:customer:101:APPLY_LOAN "true" EX 600
    C-->>U: {"status":"Permission Granted","expiresIn":"10 min"}

    Note over U,R: Step 2 — Apply (within 10 min)
    U->>JWT: POST /loan/apply (JWT)
    JWT->>F: Authenticated
    F->>P: has(101, APPLY_LOAN)
    P->>R: EXISTS bank:prod:permission:customer:101:APPLY_LOAN
    R-->>P: 1 (exists)
    F->>C: continue
    C-->>U: {"status":"Submitted"}

    Note over U,R: Step 3 — Apply after 10 min
    U->>JWT: POST /loan/apply (JWT)
    JWT->>F: Authenticated
    F->>P: has(101, APPLY_LOAN)
    P->>R: EXISTS bank:prod:permission:customer:101:APPLY_LOAN
    R-->>P: 0 (expired — Redis auto-deleted)
    F-->>U: 403 Forbidden
```

---

# 📊 Redis Key Lifecycle

```mermaid
flowchart LR
    Grant["grant()"] -->|"SET key 'true' EX 600"| Redis[(Redis)]
    Redis --> Live["⏱️ Key exists<br/>TTL counting down"]
    Live -->|"user calls /loan/apply"| Check{"has()?"}
    Check -->|"exists"| Allow["✅ 200 OK"]
    Live -->|"after 600s"| Auto["🗑️ Redis auto-deletes"]
    Auto --> Next["Next call → MISS"]
    Next --> Deny["❌ 403 Forbidden"]

    style Redis fill:#800000,color:#fff
    style Auto fill:#ffe6e6,stroke:#cc0000
    style Allow fill:#e6ffe6,stroke:#00aa00
    style Deny fill:#ffe6e6,stroke:#cc0000
```

---

# 🔑 Why This Design Is Correct

| Property | How it's achieved |
|---|---|
| **Role check** | `@PreAuthorize("hasRole('CUSTOMER')")` on `/request` |
| **Business checks** | EligibilityService (KYC, credit, fraud) |
| **Time window** | Redis TTL = 600s |
| **Auto-expiry** | Redis native — no cron, no scheduler |
| **Distributed** | Any instance can check Redis |
| **Stateless JWT** | JWT still identifies the user |
| **Revocable** | `revoke()` deletes the key immediately |
| **One-time use** | Call `revoke()` after successful apply (optional) |
| **No DB pressure** | Redis exists-check is sub-millisecond |
| **Fail-safe** | Redis down → 403 (fail-closed) |

---

# ⚡ Production Hardening

### 1. **Fail-closed on Redis errors**

```java
public boolean has(Long customerId, String permission) {
    try {
        return Boolean.TRUE.equals(
            redisTemplate.hasKey(PermissionKeys.forCustomer(customerId, permission))
        );
    } catch (RedisConnectionFailureException e) {
        // Fail CLOSED — deny access if Redis is down
        log.error("Redis unavailable, denying permission check", e);
        return false;
    }
}
```

**Never fail-open on security.** If Redis is down, deny.

### 2. **Race condition guard — one-time-use apply**

If two requests hit `/loan/apply` in the same millisecond, both see `has() = true`. To make it **atomic one-time-use**:

```java
public boolean consume(Long customerId, String permission) {
    String key = PermissionKeys.forCustomer(customerId, permission);
    // Atomic GETDEL (Redis 6.2+) — returns value and deletes in one shot
    String value = redisTemplate.opsForValue().getAndDelete(key);
    return "true".equals(value);
}
```

Then in the filter:

```java
if (!permissionService.consume(user.getCustomerId(), APPLY_LOAN)) {
    writeForbidden(response, "Permission expired or already used");
    return;
}
```

Now only **one** request can consume the permission. Atomic via Redis's `GETDEL`.

### 3. **Sliding window vs fixed window**

Your design is a **fixed 10-minute window** from grant time.

If you want a **sliding window** (each request extends it), use `EXPIRE` on every hit:

```java
redisTemplate.expire(key, Duration.ofMinutes(10));  // reset TTL on each check
```

**But:** for loan applications, **fixed window is correct**. You don't want the user extending it by poking the endpoint.

### 4. **Audit trail**

Even with TTL, log the grant and deny events:

```java
log.info("PERMISSION_GRANTED user={} perm={} expiresAt={}",
         customerId, permission, Instant.now().plus(ttl));
```

Regulators (banking) will ask.

---

# 🎯 Summary Table

| Concern | Solution |
|---|---|
| **Role check** | JWT + `@PreAuthorize("hasRole('CUSTOMER')")` |
| **Business eligibility** | `EligibilityService.check()` |
| **10-minute window** | Redis `SET ... EX 600` |
| **Enforcement** | Custom filter checks Redis on `/loan/apply` |
| **Expiry cleanup** | Redis TTL — no scheduler needed |
| **Distributed** | Redis shared across instances |
| **Revocation** | `DEL key` on demand |
| **One-time-use** | `GETDEL` (atomic) |
| **Fail-closed** | Catch Redis errors → deny |
| **Audit** | Log grant/deny events |

---

# 📌 One-Line Takeaway

> **RBAC says *"can this role do it?"* — your design adds a second layer: *"is this user allowed right now?"* Redis with TTL answers the second question for free, with zero cleanup code.**

---

Would you like me to show the **`GETDEL`-based one-time-use version** in full (controller + filter + tests), or the **admin revoke endpoint** that lets a compliance team kill a pending permission immediately? Both are common additions in banking systems.



# Enterprise Flow Diagram

```text
                  Login
                    │
                    ▼
               JWT Authentication
                    │
                    ▼
        User requests loan eligibility
                    │
                    ▼
     Eligibility / Fraud / KYC checks pass
                    │
                    ▼
  Redis SET permission:101:APPLY_LOAN = true
               TTL = 10 minutes
                    │
                    ▼
         User calls POST /loan/apply
                    │
                    ▼
         Permission Filter checks Redis
          ┌─────────────────────────┐
          │ Key exists?             │
          └──────────┬──────────────┘
                     │
          Yes        │        No
           ▼         │         ▼
      Continue       │   403 Permission Expired
           │
           ▼
   Business Logic Executes
           │
           ▼
  (Optional) Delete key if single-use
```

# Which approach do large banks use?

Most enterprise banking systems use this combination:

|Responsibility|Technology|
|---|---|
|User identity|JWT or OAuth2 Access Token|
|Permanent authorization (roles/permissions)|RBAC database or IAM system|
|Temporary, time-bound permissions|Redis with TTL|
|Automatic expiration|Redis TTL|
|Immediate revocation|Delete the Redis key|
|High performance|Redis lookup (O(1))|

This approach gives you:

- **Fast authorization checks** (no database hit on every request).
    
- **Automatic expiration** without scheduled cleanup jobs.
    
- **Immediate revocation** when needed.
    
- **Support for single-use or reusable permissions**, depending on the business rule.
    

For a Spring Boot banking application, this is generally considered the most scalable and maintainable pattern.
