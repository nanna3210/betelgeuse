---
notion_page_id: 3f5db6aa-17a8-81b8-9c72-ed98dc5a5797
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
    A[Client Request with JWT] --> B[Authorization Filter]
    B --> C{Check Cache userPermissions[userId]}
    C -->|Hit| D[Return cached permissions]
    C -->|Miss| E[Fetch permissions from DB]
    E --> F[Store permissions in Cache]
    F --> D
    D --> G[Authorize or Reject Request]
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

# Option 1 (Recommended)

## Store Temporary Permission in Redis

Imagine user id = 101

Permission

```
APPLY_LOAN
```

Store

```
Key

permission:101:APPLY_LOAN
```

Value

```
true
```

TTL

```
10 Minutes
```

Redis

```
permission:101:APPLY_LOAN

Value = true

TTL = 600 seconds
```

After 10 minutes

Redis automatically deletes it.

No cron job.

No cleanup.

No scheduler.

Nothing.

---

## User flow

### Step 1

User requests

```
POST /loan/request
```

System validates

- KYC
    
- Credit score
    
- Fraud
    
- Eligibility
    

If everything passes

Store

```
permission:101:APPLY_LOAN

TTL=10 minutes
```

Return

```
{
   "status":"Permission Granted",
   "expiresIn":"10 minutes"
}
```

---

### Step 2

User calls

```
POST /loan/apply
```

Authorization filter checks

```
permission:101:APPLY_LOAN
```

Redis returns

```
true
```

Proceed.

---

### Step 3

After 10 minutes

Redis

```
permission:101:APPLY_LOAN
```

is gone.

Next request

```
403 Forbidden

Permission expired
```

No code needed to remove it.

TTL handled everything.

---

# Spring Boot Flow

```
Controller

↓

Service

↓

PermissionService

↓

Redis

↓

Allowed?
```

---

PermissionService

```java
public boolean hasPermission(Long userId, String permission) {

    String key = "permission:" + userId + ":" + permission;

    return Boolean.TRUE.equals(redisTemplate.hasKey(key));
}
```

Grant permission

```java
public void grantPermission(Long userId, String permission) {

    String key = "permission:" + userId + ":" + permission;

    redisTemplate.opsForValue()
                 .set(key, true, Duration.ofMinutes(10));
}
```

---

# Authorization Filter

Every request

```
POST /loan/apply
```

goes through

```
JwtFilter

↓

PermissionFilter

↓

Controller
```

PermissionFilter

```java
if(permissionService.hasPermission(userId,"APPLY_LOAN")){

    filterChain.doFilter(request,response);

}else{

    response.sendError(403,"Permission Expired");
}
```

---

# Why Redis?

Because checking

```
Redis O(1)

≈ 1 ms
```

Database

```
5-20 ms
```

Millions of requests

Huge difference.

---

# Option 2

Store expiry in Database

Table

```
temporary_permission
```

|User|Permission|Expiry|
|---|---|---|
|101|APPLY_LOAN|10:45|

Every request

```
SELECT expiry
```

If

```
expiry > now()
```

Allow.

Otherwise deny.

---

Problems

Every API

↓

Database

↓

Heavy load

---

# Option 3

Store inside JWT

JWT

```json
{
   "sub":101,
   "permissions":[
      "APPLY_LOAN"
   ],
   "exp":1718000200
}
```

JWT expires after 10 minutes.

---

Problem

Suppose admin revokes permission after 2 minutes.

JWT is still valid.

Cannot revoke easily.

That's why banks rarely use JWT alone for temporary permissions.

---

# Option 4 (Enterprise Banking)

Banks usually combine **JWT + Redis**.

```
User Login

↓

JWT

↓

Request

↓

Permission Filter

↓

Redis

↓

Controller
```

JWT identifies

```
Who are you?
```

Redis answers

```
Are you still allowed?
```

This is much safer.

---

# Redis Key Design

Simple

```
permission:101:APPLY_LOAN
```

Better

```
bank:permission:customer:101:APPLY_LOAN
```

Enterprise

```
bank:prod:permission:user:101:APPLY_LOAN
```

---

# What if the user performs the action?

Suppose the permission is **single-use** (e.g., apply for a loan only once after eligibility is granted). After a successful application:

```java
redisTemplate.delete("permission:101:APPLY_LOAN");
```

Now the permission cannot be reused, even if the 10-minute TTL has not expired.

---

# What if the user can retry within 10 minutes?

If the action is **idempotent** or retries are allowed (for example, a payment failed due to a network timeout), then **do not delete the key**. Let Redis expire it naturally after 10 minutes.

---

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
