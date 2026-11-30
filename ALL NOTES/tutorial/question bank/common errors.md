---
notion_page_id: 3f5db6aa-17a8-81a7-b094-d14a0179ff0f
---
Here’s a curated list of **50 common error logs** you’d typically see in **Grafana dashboards** (via Loki/Prometheus/ELK) when monitoring **Spring Boot microservices**. These are grouped by category so you can recognize patterns quickly:

---

## 🗄️ Database / JPA

1. `org.hibernate.LazyInitializationException: could not initialize proxy`
2. `org.hibernate.TransactionException: Transaction not active`
3. `javax.persistence.EntityNotFoundException`
4. `org.hibernate.StaleObjectStateException: Row was updated or deleted`
5. `org.springframework.dao.DataIntegrityViolationException`
6. `org.springframework.dao.DuplicateKeyException`
7. `org.springframework.dao.QueryTimeoutException`
8. `org.springframework.jdbc.BadSqlGrammarException`
9. `org.springframework.dao.EmptyResultDataAccessException`
10. `org.hibernate.exception.LockAcquisitionException`

---

## 🌐 REST / Web

11. `org.springframework.web.HttpRequestMethodNotSupportedException`
12. `org.springframework.web.HttpMediaTypeNotSupportedException`
13. `org.springframework.web.HttpMediaTypeNotAcceptableException`
14. `org.springframework.web.bind.MissingServletRequestParameterException`
15. `org.springframework.web.bind.MethodArgumentNotValidException`
16. `org.springframework.web.client.HttpClientErrorException: 404 Not Found`
17. `org.springframework.web.client.HttpServerErrorException: 500 Internal Server Error`
18. `org.springframework.web.client.ResourceAccessException`
19. `org.springframework.web.client.RestClientException`
20. `org.springframework.http.converter.HttpMessageNotReadableException`

---

## ⚙️ Microservices / Cloud

21. `org.springframework.cloud.client.discovery.NoSuchServiceException`
22. `org.springframework.cloud.netflix.zuul.filters.RouteNotFoundException`
23. `org.springframework.cloud.gateway.support.NotFoundException`
24. `com.netflix.hystrix.exception.HystrixRuntimeException: Circuit Breaker Open`
25. `io.github.resilience4j.circuitbreaker.CallNotPermittedException`
26. `org.springframework.cloud.client.loadbalancer.LoadBalancerRetryException`
27. `org.springframework.cloud.stream.binding.BindingException`
28. `org.springframework.cloud.stream.binder.BinderException`
29. `org.springframework.cloud.config.client.ConfigServerException`
30. `org.springframework.cloud.config.client.ConfigServerPropertySourceLocator$FailFastException`

---

## 🔒 Security / Auth

31. `org.springframework.security.authentication.BadCredentialsException`
32. `org.springframework.security.authentication.DisabledException`
33. `org.springframework.security.authentication.LockedException`
34. `org.springframework.security.oauth2.common.exceptions.InvalidTokenException`
35. `org.springframework.security.oauth2.common.exceptions.UnauthorizedClientException`
36. `org.springframework.security.oauth2.common.exceptions.InvalidGrantException`
37. `org.springframework.security.oauth2.common.exceptions.InvalidScopeException`
38. `org.springframework.security.oauth2.common.exceptions.AccessDeniedException`
39. `org.springframework.security.web.authentication.session.SessionAuthenticationException`
40. `org.springframework.security.web.authentication.rememberme.CookieTheftException`

---

## 📊 Infrastructure / Runtime

41. `java.lang.OutOfMemoryError: Java heap space`
42. `java.lang.OutOfMemoryError: GC overhead limit exceeded`
43. `java.lang.StackOverflowError`
44. `java.lang.IllegalStateException: Failed to load ApplicationContext`
45. `java.lang.NoClassDefFoundError`
46. `java.lang.ClassCastException`
47. `java.lang.NullPointerException`
48. `java.lang.IllegalArgumentException`
49. `java.lang.UnsupportedOperationException`
50. `org.springframework.beans.factory.BeanCreationException`

---

## ✅ How to Use This

- These logs are **common failure signatures** you’ll see in Grafana when scraping logs from microservices.
- Grouping them helps you quickly identify whether the issue is **DB, REST, microservice infra, security, or runtime**.
- In interviews, being able to **categorize and explain remediation steps** (e.g., “LazyInitializationException → fix with `@Transactional` or DTO mapping”) shows senior‑level experience.

---

👉 Do you want me to **map each of these 50 errors to their root cause + typical fix** (like a troubleshooting guide), so you can use it as a ready reference during interviews or production debugging?