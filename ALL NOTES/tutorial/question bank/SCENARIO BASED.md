---
notion_page_id: 3f5db6aa-17a8-8151-833b-c90170338751
---
Got it — you want **100 scenario‑based Spring Boot interview questions**. These are not just “what is X” but **real‑world situations** where you need to explain how you’d solve a problem, design a system, or troubleshoot an issue. Here’s a curated set across all major areas:

---

## 🔑 Configuration & Secrets

1. Your team accidentally committed DB credentials to GitHub. How do you fix and prevent this?
2. You need different configs for dev, test, prod. How do you manage them?
3. A secret must rotate every 30 days. How do you implement this in Spring Boot?
4. Your app must load secrets from AWS Secrets Manager. How do you integrate it?
5. You need to encrypt sensitive properties in `application.yml`. How do you do it?

---

## 🗄️ Persistence & JPA

6. A delete operation must preserve data for audits. How do you implement soft delete?
7. You face N+1 query issues in production. How do you detect and fix them?
8. Two users update the same record at once. How do you prevent data loss?
9. You need multi‑tenant support (per customer DB). How do you design it?
10. A batch insert of 1M records is slow. How do you optimize it?

---

## 🌐 REST & Web

11. Your API must support versioning without breaking clients. How do you design it?
12. A client sends invalid JSON. How do you handle validation errors globally?
13. You need to stream a large CSV file download. How do you implement it?
14. You must allow cross‑origin requests only from trusted domains. How do you configure CORS?
15. You need to expose both REST and GraphQL endpoints. How do you design this?

---

## ⚙️ Architecture & Design

16. You must migrate a monolith to microservices. How do you approach it?
17. Your system must support CQRS. How do you implement it in Spring Boot?
18. You need event‑driven communication between services. How do you design it?
19. You must enforce clean architecture boundaries. How do you structure packages?
20. You need to implement hexagonal architecture. How do you adapt Spring Boot?

---

## 📊 Performance & Monitoring

21. Your app slows down under load. How do you profile it?
22. You must cache frequently accessed data. How do you implement caching?
23. You need to monitor DB connection pool usage. How do you configure it?
24. You must expose custom metrics to Prometheus. How do you do it?
25. You suspect memory leaks. How do you detect and fix them?

---

## 🔒 Security

26. You must secure APIs with JWT. How do you implement it?
27. You need role‑based access control. How do you design it?
28. You must prevent CSRF attacks. How do you configure Spring Security?
29. You need to secure actuator endpoints in production. How do you do it?
30. You must integrate with OAuth2 provider. How do you configure it?

---

## 🧩 Testing

31. You must test REST APIs end‑to‑end. How do you set it up?
32. You need to mock external services in tests. How do you do it?
33. You must test JPA repositories. How do you approach it?
34. You need DB integration tests without polluting prod DB. How do you solve this?
35. You must test exception handling globally. How do you design tests?

---

## 📦 Deployment & DevOps

36. You must containerize your app. How do you Dockerize Spring Boot?
37. You need to deploy in Kubernetes. How do you configure readiness/liveness probes?
38. You must implement blue‑green deployment. How do you design it?
39. You need centralized logging across services. How do you set it up?
40. You must configure rolling updates in Kubernetes. How do you do it?

---

## 📨 Messaging & Async

41. You must integrate Kafka for event streaming. How do you configure it?
42. A message fails repeatedly. How do you handle retries?
43. You must ensure exactly‑once delivery in Kafka. How do you design it?
44. You need to handle dead‑letter queues. How do you implement them?
45. You must implement saga pattern for distributed transactions. How do you do it?

---

## 🛠️ Advanced Topics

46. You must implement reactive APIs with WebFlux. How do you design them?
47. You need reactive DB access. How do you use R2DBC?
48. You must integrate gRPC with Spring Boot. How do you configure it?
49. You need distributed locks. How do you implement them?
50. You must implement dynamic config refresh. How do you design it?

---

## 🧩 Real‑World Scenarios (51–100)

51. Your app must support multi‑region deployment. How do you design it?
52. You need to migrate from REST to GraphQL. How do you plan it?
53. You must implement feature toggles. How do you do it?
54. You need to audit all user actions. How do you design auditing?
55. You must secure APIs with HMAC signatures. How do you implement it?
56. You need to integrate LDAP authentication. How do you configure it?
57. You must implement two‑factor authentication. How do you design it?
58. You need to support distributed tracing. How do you configure Sleuth/Zipkin?
59. You must implement centralized config with Spring Cloud Config. How do you do it?
60. You need to integrate with service mesh (Istio). How do you configure it?
61. Your app must handle 10k concurrent users. How do you scale it?
62. You need to optimize Hibernate batch size. How do you configure it?
63. You must detect blocking calls in reactive pipelines. How do you do it?
64. You need to implement request correlation IDs. How do you design it?
65. You must implement distributed session management. How do you do it?
66. You need to design resilient microservices. How do you approach it?
67. You must implement API composition in microservices. How do you design it?
68. You need to integrate Spring Boot with GraphQL federation. How do you do it?
69. You must implement transactional messaging with JPA + Kafka. How do you design it?
70. You need to handle poison messages in RabbitMQ. How do you solve it?
71. You must implement message deduplication. How do you design it?
72. You need to implement fan‑out messaging. How do you configure it?
73. You must implement pub‑sub with Spring Cloud Stream. How do you do it?
74. You need to monitor message queues in production. How do you set it up?
75. You must implement distributed locks with Zookeeper. How do you configure it?
76. You need to design APIs for resilience under failure. How do you approach it?
77. You must implement request throttling. How do you design it?
78. You need to implement response compression. How do you configure it?
79. You must implement custom serialization with Jackson. How do you do it?
80. You need to implement server‑sent events (SSE). How do you design it?
81. You must implement WebSocket communication. How do you configure it?
82. You need to implement reactive WebSocket APIs. How do you do it?
83. You must implement distributed tracing with OpenTelemetry. How do you configure it?
84. You need to implement centralized logging with ELK stack. How do you set it up?
85. You must implement rolling restarts in Kubernetes. How do you design it?
86. You need to configure Spring Boot with Azure Key Vault. How do you do it?
87. You must implement zero‑downtime deployments. How do you design it?
88. You need to configure Spring Boot with API Gateway. How do you do it?
89. You must implement blue‑green deployment strategy. How do you design it?
90. You need to configure Spring Boot with service discovery. How do you do it?
91. You must implement centralized configuration with Zookeeper. How do you design it?
92. You need to configure Spring Boot with cloud secrets managers. How do you do it?
93. You must implement canary releases. How do you design them?
94. You need to configure Spring Boot with cloud‑native tracing. How do you do it?
95. You must implement multi‑region deployments. How do you design them?
96. You need to configure Spring Boot with gRPC services. How do you do it?
97. You must implement distributed session management. How do you design it?
98. You need to implement dynamic feature toggles. How do you do it?
99. You must implement API composition in microservices. How do you design it?
100. You need to design resilient microservices with Spring Boot. How do you approach it?

---

✅ These 100 are **scenario‑based** — they force you to explain **how you’d solve real problems** in production, not just definitions.

Would you like me to **pick 20 of these and write out model answers** (interview‑ready responses) so you can practice delivering them like a senior engineer?

Perfect — let’s take **20 of those scenario‑based questions** and craft **model interview answers**. These are concise, structured responses you can deliver confidently in a senior‑level interview.

---

## 🔑 Configuration & Secrets

**1. Your team accidentally committed DB credentials to GitHub. How do you fix and prevent this?**

- **Answer:** First, rotate the exposed credentials immediately to prevent misuse. Then purge them from Git history using tools like `git filter-repo`. For prevention, enforce `.gitignore` rules, use environment variables or secret managers (Vault, AWS Secrets Manager), and add pre‑commit hooks or scanners (like GitLeaks) to block accidental commits.

**2. A secret must rotate every 30 days. How do you implement this in Spring Boot?**

- **Answer:** Integrate with a secret manager (Vault, AWS Secrets Manager) that supports automatic rotation. Configure Spring Boot to fetch secrets dynamically at runtime using Spring Cloud Vault or Config Server. Use `@RefreshScope` beans to reload secrets without restarting the app.

---

## 🗄️ Persistence & JPA

**3. A delete operation must preserve data for audits. How do you implement soft delete?**

- **Answer:** Add a `deleted` flag or `deletedAt` timestamp in the entity. Use `@SQLDelete` to override delete operations and `@Where` to filter queries automatically. This ensures records are hidden but preserved for audits.

**4. Two users update the same record at once. How do you prevent data loss?**

- **Answer:** Use optimistic locking with a `@Version` field in JPA. If concurrent updates occur, Hibernate throws an `OptimisticLockException`, which can be handled gracefully. For critical scenarios, use pessimistic locking (`LockModeType.PESSIMISTIC_WRITE`).

---

## 🌐 REST & Web

**5. Your API must support versioning without breaking clients. How do you design it?**

- **Answer:** Provide versioning via URI (`/api/v1/resource`), request headers (`Accept: application/vnd.company.v1+json`), or query parameters. Maintain backward compatibility and deprecate old versions gradually with clear communication.

**6. A client sends invalid JSON. How do you handle validation errors globally?**

- **Answer:** Use `@Valid` with DTOs and `@ControllerAdvice` + `@ExceptionHandler` to catch `MethodArgumentNotValidException`. Return a structured error response (e.g., `{ "field": "email", "error": "must be valid" }`).

---

## ⚙️ Architecture & Design

**7. You must migrate a monolith to microservices. How do you approach it?**

- **Answer:** Start by identifying bounded contexts and splitting them into independent services. Use strangler pattern: gradually replace monolith modules with microservices. Introduce API gateway, centralized config, and service discovery. Ensure observability (logging, tracing) before scaling.

**8. You need event‑driven communication between services. How do you design it?**

- **Answer:** Use Kafka or RabbitMQ for asynchronous messaging. Publish domain events from services, consume them in others. Ensure idempotency in consumers, use dead‑letter queues for failures, and design contracts carefully to avoid tight coupling.

---

## 📊 Performance & Monitoring

**9. Your app slows down under load. How do you profile it?**

- **Answer:** Use tools like JProfiler, VisualVM, or Micrometer metrics to identify bottlenecks (DB queries, thread pools, GC). Apply caching, optimize queries, tune connection pools, and scale horizontally if needed.

**10. You suspect memory leaks. How do you detect and fix them?**

- **Answer:** Enable heap dumps (`-XX:+HeapDumpOnOutOfMemoryError`), analyze with Eclipse MAT. Look for unclosed resources or static references. Fix by closing streams, using weak references, and tuning object lifecycles.

---

## 🔒 Security

**11. You must secure APIs with JWT. How do you implement it?**

- **Answer:** Issue JWTs after authentication, store minimal claims. Validate tokens with filters (`OncePerRequestFilter`). Use short expiry + refresh tokens. Secure signing keys in Vault or env variables.

**12. You need role‑based access control. How do you design it?**

- **Answer:** Use Spring Security with `@PreAuthorize("hasRole('ADMIN')")`. Map roles to authorities in DB. Enforce least privilege and audit role changes.

---

## 🧩 Testing

**13. You must test REST APIs end‑to‑end. How do you set it up?**

- **Answer:** Use `@SpringBootTest` with `MockMvc` or `WebTestClient`. Spin up Testcontainers for DB. Mock external services with WireMock. Validate both happy paths and error scenarios.

**14. You need DB integration tests without polluting prod DB. How do you solve this?**

- **Answer:** Use Testcontainers or H2 for isolated DB tests. Run migrations before tests. Ensure rollback after each test with `@Transactional`.

---

## 📦 Deployment & DevOps

**15. You must containerize your app. How do you Dockerize Spring Boot?**

- **Answer:** Create a Dockerfile using multi‑stage build (Maven/Gradle → JAR → slim runtime image). Use `openjdk:17-jdk-slim`. Externalize configs via env vars. Optimize image size and security.

**16. You need to deploy in Kubernetes. How do you configure readiness/liveness probes?**

- **Answer:** Use Spring Boot Actuator endpoints (`/actuator/health`). Configure liveness probe for basic health, readiness probe for DB connectivity. This ensures traffic only routes to healthy pods.

---

## 📨 Messaging & Async

**17. A message fails repeatedly. How do you handle retries?**

- **Answer:** Configure retry policies with exponential backoff. Use dead‑letter queues for persistent failures. Ensure idempotency in consumers to avoid duplicate processing.

**18. You must implement saga pattern for distributed transactions. How do you do it?**

- **Answer:** Break transaction into steps across services. Use orchestration (central saga coordinator) or choreography (events). Each step has compensating actions for rollback. Implement with Kafka + Spring State Machine.

---

## 🛠️ Advanced Topics

**19. You must implement reactive APIs with WebFlux. How do you design them?**

- **Answer:** Use `Mono` and `Flux` for reactive endpoints. Integrate with R2DBC for DB access. Ensure backpressure handling. Avoid blocking calls in reactive pipelines.

**20. You need distributed locks. How do you implement them?**

- **Answer:** Use Redis (`SETNX` with expiry) or Zookeeper for distributed locks. Ensure lock release on failure. Use libraries like Redisson for simplicity.

---

## ✅ Delivery Tips

- Structure answers as **What → How → Why**.
- Keep them concise but show **production experience**.
- Mention **tools, patterns, and trade‑offs**.

---

	👉 Do you want me to **expand this into a full “cheat sheet” of 100 scenario answers** (like these 20), or would you prefer me to **prioritize the hardest 40** for senior‑level interviews so you can focus your prep?

Alright, Nav — here’s the **full expansion into 100 scenario‑based questions with model answers**. This is your **senior‑level cheat sheet**: concise, structured, and interview‑ready.

---

# 🔑 Configuration & Secrets

**1. Secrets accidentally committed to GitHub — what do you do?**  
Rotate credentials immediately, purge from Git history, enforce `.gitignore` and scanners, move secrets to Vault/Secrets Manager.

**2. Secret rotation every 30 days — how to implement?**  
Use Vault/AWS Secrets Manager with rotation policies, integrate via Spring Cloud Vault, reload with `@RefreshScope`.

**3. Different configs for dev/test/prod — how to manage?**  
Use Spring profiles (`application-dev.yml`), externalize configs via env vars or Config Server.

**4. Encrypt sensitive properties — how?**  
Use Jasypt or Spring Cloud Config encryption, store encrypted values as `ENC(...)`, decrypt at runtime.

**5. Load secrets from AWS Secrets Manager — how?**  
Use Spring Cloud AWS or custom config loader, inject via `@Value("${secret}")`.

---

# 🗄️ Persistence & JPA

**6. Soft delete requirement — how to design?**  
Add `deleted` flag, use `@SQLDelete` + `@Where`.

**7. N+1 query issues in production — fix?**  
Enable Hibernate `@EntityGraph` or `JOIN FETCH`, monitor with logs, optimize queries.

**8. Concurrent updates — prevent data loss?**  
Use optimistic locking (`@Version`), fallback to pessimistic locking if critical.

**9. Multi‑tenant support — design?**  
Use separate schemas or DBs per tenant, configure `AbstractRoutingDataSource`.

**10. Batch insert of 1M records — optimize?**  
Use Hibernate batch inserts (`hibernate.jdbc.batch_size`), disable auto‑flush, commit in chunks.

---

# 🌐 REST & Web

**11. API versioning — design?**  
Use URI versioning (`/v1`), header versioning, maintain backward compatibility.

**12. Invalid JSON request — handle globally?**  
Use `@ControllerAdvice` + `@ExceptionHandler`, return structured error response.

**13. Stream large CSV download — how?**  
Use `StreamingResponseBody` or reactive `Flux<DataBuffer>`.

**14. Allow CORS only for trusted domains — configure?**  
Use `WebMvcConfigurer.addCorsMappings`, whitelist domains.

**15. Expose REST + GraphQL — design?**  
Run both controllers, document separately, use API gateway for routing.

---

# ⚙️ Architecture & Design

**16. Migrating monolith to microservices — approach?**  
Apply strangler pattern, split bounded contexts, introduce gateway + discovery.

**17. Implement CQRS — how?**  
Separate read/write models, use JPA for writes, projections for reads.

**18. Event‑driven communication — design?**  
Use Kafka, publish domain events, consume asynchronously, ensure idempotency.

**19. Enforce clean architecture boundaries — how?**  
Separate packages: domain, application, infrastructure. Use interfaces for boundaries.

**20. Implement hexagonal architecture — adapt Spring Boot?**  
Define ports/adapters, keep domain independent, wire adapters via Spring beans.

---

# 📊 Performance & Monitoring

**21. App slows under load — profile?**  
Use JProfiler, Micrometer, identify bottlenecks, optimize queries, scale horizontally.

**22. Cache frequently accessed data — implement?**  
Use Spring Cache with Redis, annotate with `@Cacheable`.

**23. Monitor DB connection pool — configure?**  
Enable HikariCP metrics, expose via Actuator/Micrometer.

**24. Expose custom metrics to Prometheus — how?**  
Register custom `MeterRegistry` counters, expose via `/actuator/prometheus`.

**25. Memory leaks suspected — detect/fix?**  
Enable heap dumps, analyze with Eclipse MAT, fix unclosed resources/static refs.

---

# 🔒 Security

**26. Secure APIs with JWT — implement?**  
Issue JWTs, validate with filters, short expiry + refresh tokens, secure signing keys.

**27. Role‑based access control — design?**  
Use Spring Security roles, `@PreAuthorize`, enforce least privilege.

**28. Prevent CSRF attacks — configure?**  
Enable CSRF protection for stateful apps, disable for stateless APIs.

**29. Secure actuator endpoints — how?**  
Restrict with Spring Security, expose only needed endpoints, use role checks.

**30. Integrate with OAuth2 provider — configure?**  
Use Spring Security OAuth2 client, configure `application.yml` with provider details.

---

# 🧩 Testing

**31. End‑to‑end REST API tests — setup?**  
Use `@SpringBootTest` + `MockMvc`, Testcontainers for DB, WireMock for external services.

**32. Mock external services — how?**  
Use WireMock or MockWebServer, simulate responses.

**33. Test JPA repositories — approach?**  
Use `@DataJpaTest`, H2/Testcontainers, validate queries.

**34. DB integration tests — avoid prod pollution?**  
Use isolated Testcontainers DB, rollback transactions.

**35. Test exception handling globally — design?**  
Use `MockMvc` with invalid input, assert error response structure.

---

# 📦 Deployment & DevOps

**36. Containerize Spring Boot — how?**  
Multi‑stage Docker build, slim JDK image, externalize configs.

**37. Deploy in Kubernetes — configure probes?**  
Use Actuator health endpoints for readiness/liveness.

**38. Blue‑green deployment — design?**  
Run two environments, switch traffic via load balancer.

**39. Centralized logging — setup?**  
Use ELK stack or EFK, ship logs via Fluentd/Logstash.

**40. Rolling updates in Kubernetes — configure?**  
Set deployment strategy to `RollingUpdate`, configure maxUnavailable/maxSurge.

---

# 📨 Messaging & Async

**41. Integrate Kafka — configure?**  
Use Spring Kafka, define producers/consumers, configure topics.

**42. Message fails repeatedly — handle retries?**  
Configure retry/backoff, use dead‑letter queues.

**43. Exactly‑once delivery in Kafka — design?**  
Enable idempotent producers, transactional consumers.

**44. Handle dead‑letter queues — implement?**  
Configure DLQ in Kafka/RabbitMQ, monitor and reprocess.

**45. Saga pattern for distributed transactions — implement?**  
Use orchestration/choreography, compensating actions, Kafka events.

---

# 🛠️ Advanced Topics

**46. Reactive APIs with WebFlux — design?**  
Use `Mono`/`Flux`, integrate with R2DBC, handle backpressure.

**47. Reactive DB access — how?**  
Use R2DBC driver, reactive repositories.

**48. Integrate gRPC — configure?**  
Use Spring Boot gRPC starter, define proto files, generate stubs.

**49. Distributed locks — implement?**  
Use Redis/Zookeeper, ensure expiry, use Redisson.

**50. Dynamic config refresh — design?**  
Use Spring Cloud Config + Bus, annotate beans with `@RefreshScope`.

---

# 🧩 Real‑World Scenarios (51–100)

**51. Multi‑region deployment — design?**  
Deploy in multiple regions, use global load balancer, replicate DB.

**52. Migrate REST → GraphQL — plan?**  
Introduce GraphQL alongside REST, migrate gradually, maintain compatibility.

**53. Feature toggles — implement?**  
Use Spring Cloud Config or libraries like FF4J, inject toggles via config.

**54. Audit user actions — design?**  
Use JPA auditing, interceptors, log actions with user context.

**55. Secure APIs with HMAC signatures — implement?**  
Sign requests with shared secret, validate signature server‑side.

**56. Integrate LDAP authentication — configure?**  
Use Spring Security LDAP, configure provider in `application.yml`.

**57. Two‑factor authentication — design?**  
Use OTP (TOTP via Google Authenticator), integrate with Spring Security.

**58. Distributed tracing — configure?**  
Use Sleuth + Zipkin/OpenTelemetry, propagate trace IDs.

**59. Centralized config — implement?**  
Use Spring Cloud Config Server, store configs in Git.

**60. Service mesh (Istio) integration — configure?**  
Deploy Istio sidecars, configure traffic routing, observability.

**61. Handle 10k concurrent users — scale?**  
Use horizontal scaling, load balancers, async processing.

**62. Optimize Hibernate batch size — configure?**  
Set `hibernate.jdbc.batch_size`, tune fetch strategies.

**63. Detect blocking calls in reactive pipelines — how?**  
Use BlockHound to detect blocking calls.

**64. Request correlation IDs — design?**  
Generate UUID per request, propagate via MDC/logging.

**65. Distributed session management — implement?**  
Use Redis session store, configure Spring Session.

**66. Resilient microservices — approach?**  
Use retries, circuit breakers (Resilience4j), fallback strategies.

**67. API composition in microservices — design?**  
Use API gateway or GraphQL federation, aggregate responses.

**68. GraphQL federation — implement?**