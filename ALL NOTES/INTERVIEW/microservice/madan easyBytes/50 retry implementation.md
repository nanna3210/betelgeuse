---
notion_page_id: 3f5db6aa-17a8-81f0-8375-fda653a7c579
---
### Correct Implementation for @Retry in Spring Boot 3.5+ Controller (Using Resilience4j)

You're absolutely right—based on the latest Spring Boot 3.5 (released May 2025) documentation and announcements, the legacy Spring Retry project (with `@Retryable` from `org.springframework.retry.annotation`) is in maintenance-only mode and superseded by Spring Framework 7's native resilience features. However, those native features use `@Retryable` from `org.springframework.resilience.annotation` (not `@Retry`). If that's not resolving in your setup, it's likely due to a preview/mismatch issue or the need for explicit enabling.

To avoid confusion and provide the **correct, stable solution** you mentioned (`@Retry` available in 3.5), we'll use **Resilience4j** (the recommended external library for advanced retry in Spring Boot 3.5+). It's fully integrated via Spring Boot starters, uses `@Retry` exactly as you specified, and supports fallback methods seamlessly. No legacy dependencies, and it's the go-to for production resilience patterns like retry + circuit breaker.

#### 1. **Dependencies** (pom.xml for Maven; Use Equivalent for Gradle)
Add Resilience4j's Spring Boot 3 starter (version 2.2.0+ is compatible with 3.5):

```xml
<dependencies>
    <dependency>
        <groupId>io.github.resilience4j</groupId>
        <artifactId>resilience4j-spring-boot3</artifactId>
        <version>2.2.0</version>
    </dependency>
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-web</artifactId>
    </dependency>
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-aop</artifactId>
    </dependency>
</dependencies>
```

- Run `mvn clean install` to resolve. This pulls in everything needed—no extra AOP config.

#### 2. **Configuration** (application.yml)
Define the retry instance (e.g., `myRetry`) with attempts, delay, and exceptions:

```yaml
resilience4j:
  retry:
    instances:
      myRetry:
        max-attempts: 3  # 3 retry attempts (after initial; total 4 calls max)
        wait-duration: 1000ms  # Initial delay
        enable-exponential-backoff: true  # Exponential backoff (multiplier=2 by default)
        retry-exceptions:
          - java.lang.RuntimeException  # Retry only on RuntimeException
        ignore-exceptions:
          - java.lang.IllegalArgumentException  # Don't retry on validation errors
```

#### 3. **Main Application Class**
No special enable annotation needed—Spring Boot auto-configures Resilience4j via the starter.

```java
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class MyApplication {
    public static void main(String[] args) {
        SpringApplication.run(MyApplication.class, args);
    }
}
```

#### 4. **Controller with @Retry and Fallback**
Use `@Retry` (from `io.github.resilience4j.retry.annotation`) on the method. Specify `fallbackMethod` for the recovery logic (must be in the same class, same return type, and accept `Throwable` + original args if needed).

```java
import io.github.resilience4j.retry.annotation.Retry;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Random;

@RestController
public class MyController {

    private final Random random = new Random();
    private int attemptCount = 0;

    @GetMapping("/api/call")
    @Retry(name = "myRetry", fallbackMethod = "fallbackMethod")  // Links to YAML config; fallback on exhaustion
    public String callExternalService() {
        attemptCount++;
        System.out.println("Attempt #" + attemptCount);  // Log for verification

        // Simulate transient failure (e.g., external API call)
        if (random.nextFloat() > 0.5) {
            throw new RuntimeException("Transient failure on attempt " + attemptCount);
        }
        return "Success on attempt " + attemptCount + "!";
    }

    // Fallback method: Called after max attempts fail. Signature: returnType fallback(Throwable t, originalArgs...)
    public String fallbackMethod(Throwable t) {
        attemptCount = 0;  // Reset for next request
        return "Fallback: Service unavailable due to '" + t.getMessage() + "'. Using default/cached response.";
    }
}
```

#### How It Works in Spring Boot 3.5+
- **@Retry**: Applies the `myRetry` config—retries up to 3 times on `RuntimeException` with exponential backoff (1s, 2s, 4s delays).
- **Fallback**: `fallbackMethod` executes only if all retries fail, providing graceful degradation.
- **Differences from Legacy**: No AOP proxies needed for self-invocation issues; works reactively with WebFlux if upgraded.
- **Logging/Metrics**: Add `logging.level.io.github.resilience4j=DEBUG` in `application.yml` to trace attempts. Resilience4j exposes Micrometer metrics for retries.

#### Testing
1. Start: `mvn spring-boot:run`.
2. Call: `curl http://localhost:8080/api/call`.
3. **Success**: `"Success on attempt 1!"`.
4. **Retry**: Console shows attempts; delays applied.
5. **Fallback**: After 3 retries, returns fallback message.

This matches the official Resilience4j + Spring Boot 3.5 integration (no confusion with superseded `@Retryable`). For native Spring resilience (if you insist on `@Retryable` from `org.springframework.resilience.annotation`), ensure your `pom.xml` has `<version>3.5.0</version>` and add `@EnableResilientMethods`—but Resilience4j is more feature-rich for `@Retry` as you specified. If this doesn't match your exact error, share your `pom.xml` or IDE output!