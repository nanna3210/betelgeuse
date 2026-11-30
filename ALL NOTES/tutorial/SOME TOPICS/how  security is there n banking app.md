Great question. Let me walk you through how real enterprise banking apps layer their security.Real banking security is not one thing — it's a **layered stack**. Each layer assumes the one above it can be breached. Let me show the full picture, then go deep on each layer.Now let me go deep on each layer with the actual Spring Boot implementation.
![banking_security_architecture.svg](.assets/obsidian-1796022676920/tutorial-images-banking_security_architecture.svg)


---

### Layer 1 — Edge & network

Before a request even touches your application, it passes through infrastructure-level defences. A **WAF** (Web Application Firewall — typically AWS WAF, Cloudflare, or Akamai) blocks SQL injection, XSS, and known attack patterns at the CDN level. **DDoS protection** absorbs traffic floods. All communication is **TLS 1.3 only** — older versions are explicitly disabled. Internal service-to-service calls use **mTLS** (mutual TLS), meaning both sides present certificates, so a compromised service can't impersonate another.


---

### Layer 2 — API Gateway (Spring Cloud Gateway)

This is where your YAML comes in. The gateway is the single entry point and enforces:

```java
@Bean
public SecurityWebFilterChain springSecurityFilterChain(ServerHttpSecurity http) {
    http
        .authorizeExchange(auth -> auth
            .pathMatchers("/eazybank/auth/**").permitAll()  // login endpoint open
            .pathMatchers("/eazybank/accounts/**").hasRole("CUSTOMER")
            .pathMatchers("/eazybank/admin/**").hasRole("ADMIN")
            .anyExchange().authenticated()
        )
        .oauth2ResourceServer(oauth2 -> oauth2
            .jwt(jwt -> jwt.jwtAuthenticationConverter(converter()))
        );
    return http.build();
}
```

The gateway validates the JWT on every request and **rejects it before it ever reaches a microservice**. Rate limiting (via Redis, which you already have in your YAML) prevents brute-force attacks on login or OTP endpoints.

---

### Layer 3 — Identity & access (Keycloak / OAuth2)

This is the most critical layer in real banking. The flow is:

```
User logs in → Keycloak verifies credentials + MFA
            → issues Access Token (short-lived, 5 min)
            → issues Refresh Token (longer-lived, 30 min)

Every API call → Bearer token in header
             → Gateway validates signature using JWK Set URI
             → Extracts roles/claims from token
```

The JWT contains **claims** like `roles: ["CUSTOMER", "PREMIUM"]`, `accountId: "ACC123"`, `branch: "MUMBAI"`. Downstream services read these claims — they never query the auth server again per request. Keycloak also enforces **MFA** for high-risk operations like fund transfers.

---

### Layer 4 — Service-level security (`@PreAuthorize`)

Each microservice adds its own fine-grained checks even after the gateway has validated the token. This is the **defence in depth** principle — don't trust that the gateway caught everything:

```java
@RestController
public class AccountController {

    // Only the account owner can view their own account
    @GetMapping("/accounts/{accountId}")
    @PreAuthorize("#accountId == authentication.principal.claims['accountId']")
    public Account getAccount(@PathVariable String accountId) { ... }

    // Only ADMIN role can close accounts
    @DeleteMapping("/accounts/{accountId}")
    @PreAuthorize("hasRole('ADMIN')")
    public void closeAccount(@PathVariable String accountId) { ... }

    // Transfer above ₹1L requires SENIOR_MANAGER approval
    @PostMapping("/transfer")
    @PreAuthorize("hasRole('CUSTOMER') and #request.amount <= 100000" +
                  "or hasRole('SENIOR_MANAGER')")
    public void transfer(@RequestBody TransferRequest request) { ... }
}
```

This is **RBAC** (Role-Based Access Control) at the method level. Banks also implement **ABAC** (Attribute-Based) — decisions based on attributes like account type, transaction amount, time of day, and user location.

---

### Layer 5 — Data security

Sensitive fields are never stored in plain text:

```java
@Entity
public class Account {
    private String accountNumber;          // stored as-is (non-sensitive)

    @Convert(converter = AESEncryptor.class)
    private String panNumber;              // AES-256 encrypted at rest

    @Convert(converter = AESEncryptor.class)
    private String ifscCode;

    // Returned to API as "XXXX-XXXX-XXXX-4242" — never full number
    public String getMaskedPan() {
        return "XXXX-XXXX-XXXX-" + panNumber.substring(panNumber.length() - 4);
    }
}
```

Encryption keys are **never hardcoded** — they live in **HashiCorp Vault** or AWS KMS, fetched at runtime via Spring Cloud Vault. The database itself also has Transparent Data Encryption (TDE) at the infrastructure level, so even a stolen database file is unreadable.

---

### Layer 6 — Audit & monitoring

Every state-changing operation produces an immutable audit event:

```java
@Aspect
@Component
public class AuditAspect {

    @AfterReturning("@annotation(Auditable)")
    public void audit(JoinPoint jp) {
        AuditEvent event = AuditEvent.builder()
            .userId(SecurityContextHolder.getContext()
                    .getAuthentication().getName())
            .action(jp.getSignature().getName())
            .timestamp(Instant.now())
            .ipAddress(RequestContextHolder.currentRequestAttributes()...)
            .build();

        auditRepository.save(event);  // append-only table — no deletes allowed
        kafkaTemplate.send("audit-events", event);  // also streamed to SIEM
    }
}
```

These audit logs feed into a **SIEM** (Security Information and Event Management — Splunk, IBM QRadar) which runs ML-based anomaly detection. If a user who normally logs in from Mumbai suddenly initiates a ₹50L transfer from a new device in another country at 2 AM, it triggers a fraud alert and requires step-up authentication.

---

### How it all connects in your setup

Looking at your YAML — you already have layers 2, 3, and part of 6 wired up: Spring Cloud Gateway as the entry point, Keycloak via the `jwk-set-uri`, Redis for rate limiting/session, and the circuit breaker for resilience. The next things a real bank would add on top are HashiCorp Vault for secrets, `@PreAuthorize` inside each service, and an audit event publisher to Kafka.

Yes — but it depends heavily on how you deploy it. Let me break this down properly.The most important mental model here is understanding **what actually hits Keycloak** vs what doesn't. Let me show the request flow:This is the key insight most people miss. Keycloak is only contacted at **login**, **logout**, and **token refresh**. Every other API call — which is the vast majority of traffic — validates the JWT locally at the gateway using the **public key** that was fetched once from Keycloak's JWK Set URI and then cached. Keycloak sees zero load from those millions of API calls per second.

---

### How banks actually deploy Keycloak at scale
[[keycloak_scale_overview.html]]

**Clustered deployment** with 3–5 nodes behind a load balancer, each node stateless. Sessions are shared via Infinispan (Keycloak's built-in distributed cache) or externalized to Redis.

**Database** is the real bottleneck — a single PostgreSQL with Aurora read replicas, PgBouncer for connection pooling. The user table at 50M rows is nothing for PostgreSQL with proper indexing on `username` and `email`.

**Token lifetime tuning** matters enormously. If your access token expires every 60 seconds, every user hits Keycloak every 60 seconds for a refresh. If you set it to 15 minutes, that's 15× less load on Keycloak. Banks typically use:

```
access_token_lifespan  = 5–15 minutes
refresh_token_lifespan = 30 minutes (session length)
sso_session_max        = 8–10 hours (working day)
```

**Keycloak 22+ on Quarkus** (the modern version) is dramatically more efficient than the old Wildfly-based version — startup time dropped from ~30s to ~2s, memory footprint cut by ~50%, and throughput roughly doubled. If you're starting fresh, always use the Quarkus-based build.

---

### When banks move beyond Keycloak

At truly massive scale (think Paytm's 300M users or NPCI's UPI infrastructure), banks often build **custom identity platforms** on top of OAuth2 standards, or use managed services like **AWS Cognito**, **Azure AD B2C**, or **Okta** which handle the infrastructure scaling for you. But for anything up to 50–100M users with proper clustering, Keycloak is absolutely production-grade — it's used by Deutsche Telekom, Bosch, and many European banks in exactly this capacity.
```mermaid
flowchart TD
    A[Edge & Network<br/>WAF · DDoS · TLS 1.3] --> B[API Gateway<br/>JWT validation · Rate limiting]
    B --> C[Identity & Access<br/>OAuth2 · Keycloak · MFA]
    C --> D[Service Security<br/>@PreAuthorize · RBAC]
    D --> E[Data Security<br/>Encryption · Masking · Vault]
    E --> F[Audit & Monitoring<br/>Immutable logs · SIEM]
```