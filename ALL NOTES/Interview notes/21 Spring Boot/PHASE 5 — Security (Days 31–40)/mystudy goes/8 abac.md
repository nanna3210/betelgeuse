---
notion_page_id: 3f5db6aa-17a8-81cc-9ab7-c0e859325753
---
Excellent Nanna 👩‍💻🔥  
Now we move from theory → **real implementation of ABAC in Spring Boot**.

I’ll show you a **clean, production-style approach** (no controller bloating).

---

# 🧠 What We Are Building

We want:

- 👤 User can read their own profile
    
- 👑 Admin can read any profile
    
- 🏢 HR can read anyone
    
- 🌍 Regional Manager can read users in same region
    

Without writing messy controller logic.

---

# 🏗 Architecture Overview

```mermaid
flowchart LR
    A[Request] --> B[Controller]
    B --> C[Spring Security]
    C --> D[Policy Engine]
    D --> E{Evaluate Attributes}
    E -->|Allow| F[Service Logic]
    E -->|Deny| G[403 Forbidden]
```

---

# 🔑 Step 1 — Add Attributes to JWT

Your JWT should include claims:

```json
{
  "sub": "101",
  "role": "MANAGER",
  "department": "HR",
  "region": "APAC"
}
```

These claims become attributes for ABAC.

---

# 🧾 Step 2 — Create Policy Engine Component

Create a custom Policy Service.

```java
@Component
public class PolicyEngine {

    public boolean canReadProfile(Authentication auth, Long targetUserId, String targetRegion) {

        CustomUserPrincipal user = (CustomUserPrincipal) auth.getPrincipal();

        // SELF
        if (user.getUserId().equals(targetUserId)) {
            return true;
        }

        // ADMIN
        if (user.getRole().equals("ADMIN")) {
            return true;
        }

        // HR can read anyone
        if (user.getDepartment().equals("HR")) {
            return true;
        }

        // Regional Manager
        if (user.getRole().equals("MANAGER") &&
            user.getRegion().equals(targetRegion)) {
            return true;
        }

        return false;
    }
}
```

This is your mini policy engine.

---

# 🎯 Step 3 — Use It in Controller (Clean Way)

Instead of messy if-else:

```java
@PreAuthorize("@policyEngine.canReadProfile(authentication, #id, #region)")
@GetMapping("/profiles/{id}")
public Profile getProfile(@PathVariable Long id,
                          @RequestParam String region) {
    return profileService.getById(id);
}
```

Now controller stays clean.

---

# 🔐 Step 4 — Enable Method Security

In Spring Boot 3:

```java
@Configuration
@EnableMethodSecurity
public class SecurityConfig {
}
```

---

# 🧠 What Is Happening Internally

```mermaid
sequenceDiagram
    participant Client
    participant Controller
    participant SpringSecurity
    participant PolicyEngine

    Client->>Controller: GET /profiles/101
    Controller->>SpringSecurity: @PreAuthorize
    SpringSecurity->>PolicyEngine: canReadProfile()
    PolicyEngine-->>SpringSecurity: true/false
    SpringSecurity-->>Controller: allow/deny
```

---

# 🔥 Cleaner Advanced Version (Dynamic Policy Model)

Instead of hardcoding rules, you can create:

```java
public interface PolicyRule {
    boolean evaluate(User user, Resource resource, Action action);
}
```

Then register rules dynamically.

That becomes closer to enterprise ABAC.

---

# ⚖ RBAC vs ABAC in Your Booking System

### ❌ RBAC

```java
hasRole('ADMIN')
```

### ✅ ABAC

```java
user.region == booking.region
```

More flexible.

---

# 🏦 Real Banking Example

Rule:

> Fraud team can read only flagged accounts

That rule uses:

- user.role
    
- account.status
    

Not just roles.

---

# 🚀 Production-Grade ABAC Options

If system grows big:

You can integrate:

## Open Policy Agent

OPA lets you define rules like:

```rego
allow {
  input.user.department == "HR"
}
```

And evaluate via REST.

---

# 🎯 Interview-Ready Answer

> ABAC in Spring Boot can be implemented by extracting user attributes from JWT claims and evaluating authorization rules via a policy engine component invoked using @PreAuthorize. This keeps controller logic clean and supports dynamic, attribute-based access decisions beyond simple role checks.

---

# 🔥 For Your Level (Microservices + Kafka + JWT)

Next level would be:

- Centralized Authorization Service
    
- Policy engine per microservice
    
- OPA sidecar model
    
- Combining ABAC with event-driven auditing
    

---

Now tell me 👀

Do you want:

1. 🔥 Full ABAC example with JWT filter + custom principal
    
2. 🧠 OPA integration with Spring Boot
    
3. 🏗 Centralized authorization microservice design
    
4. 🎯 ABAC + Kafka auditing flow
    

We go deeper.