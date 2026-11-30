---
notion_page_id: 3f5db6aa-17a8-814c-b983-f08db092fe91
---
Excellent observation.

You're absolutely right. What we've covered so far is the **theory** behind the Timeout pattern. In this course, I don't want to stop at theory—we should build production-quality implementations.

In fact, I want every chapter to follow this structure:

1. **Theory** (why the pattern exists)
    
2. **Internal working**
    
3. **Spring Boot implementation**
    
4. **How it works internally**
    
5. **Configuration options**
    
6. **Enterprise best practices**
    
7. **Interview questions**
    
8. **Common mistakes**
    
9. **Hands-on exercise**
    

So let's now build the Timeout pattern like you would in a real enterprise project.

---

# Step 1: Create a Simple Microservice Architecture

We'll build two services.

```text
+--------------------+          HTTP           +----------------------+
|  payment-service   |  -------------------->  |   fraud-service      |
|                    |                         |                      |
| Calls Fraud API    |                         | Sleeps for 5 seconds |
+--------------------+                         +----------------------+
```

The Fraud Service intentionally sleeps for **5 seconds** so we can observe timeout behavior.

---

# Step 2: Add Dependencies

## payment-service `pom.xml`

```xml
<dependencies>

    <!-- Spring Boot Web -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-web</artifactId>
    </dependency>

    <!-- Spring Boot Actuator -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-actuator</artifactId>
    </dependency>

    <!-- Resilience4j -->
    <dependency>
        <groupId>io.github.resilience4j</groupId>
        <artifactId>resilience4j-spring-boot3</artifactId>
        <version>2.3.0</version>
    </dependency>

    <!-- TimeLimiter -->
    <dependency>
        <groupId>io.github.resilience4j</groupId>
        <artifactId>resilience4j-timelimiter</artifactId>
        <version>2.3.0</version>
    </dependency>

</dependencies>
```

Notice something interesting.

**Resilience4j does not replace your HTTP client's timeout settings.**

It sits **above** the HTTP client and limits how long your business operation is allowed to run.

Think of it like this:

```text
Controller
      │
      ▼
Service
      │
      ▼
Resilience4j TimeLimiter
      │
      ▼
RestClient / WebClient / Feign
      │
      ▼
Fraud Service
```

---

# Step 3: Fraud Service

```java
@RestController
@RequestMapping("/fraud")
public class FraudController {

    @GetMapping("/validate")
    public String validate() throws Exception {

        Thread.sleep(5000);

        return "Fraud Check Passed";
    }

}
```

Every request takes **5 seconds**.

---

# Step 4: Create RestClient Bean

Spring Boot 3 recommends **RestClient** over the older `RestTemplate`.

```java
@Configuration
public class RestClientConfig {

    @Bean
    RestClient restClient() {

        return RestClient.builder()

                .baseUrl("http://localhost:8081")

                .build();
    }

}
```

---

# Step 5: Service Without Timeout

```java
@Service
public class PaymentService {

    private final RestClient restClient;

    public PaymentService(RestClient restClient) {
        this.restClient = restClient;
    }

    public String transferMoney() {

        return restClient.get()

                .uri("/fraud/validate")

                .retrieve()

                .body(String.class);

    }

}
```

Call this endpoint.

It waits

```text
5 seconds
```

because Fraud Service sleeps.

---

# Step 6: Configure Resilience4j TimeLimiter

`application.yml`

```yaml
resilience4j:

  timelimiter:

    instances:

      fraudService:

        timeout-duration: 2s

        cancel-running-future: true
```

Meaning

```text
Maximum wait

↓

2 seconds
```

After that

```text
TimeoutException
```

is thrown.

---

# Step 7: Why TimeLimiter Needs CompletableFuture

Here's something many developers find surprising.

The `@TimeLimiter` annotation **only works with asynchronous return types**.

This will **NOT** work:

```java
public String transferMoney() {

}
```

It **must** return:

```java
CompletableFuture<String>
```

because the time limiter measures the execution of an asynchronous task.

---

# Step 8: Payment Service with TimeLimiter

```java
@Service
public class PaymentService {

    private final RestClient restClient;

    public PaymentService(RestClient restClient) {
        this.restClient = restClient;
    }

    @TimeLimiter(name = "fraudService")
    public CompletableFuture<String> transferMoney() {

        return CompletableFuture.supplyAsync(() ->

                restClient.get()

                        .uri("/fraud/validate")

                        .retrieve()

                        .body(String.class)

        );

    }

}
```

Execution:

```text
Controller

↓

Payment Service

↓

CompletableFuture

↓

Resilience4j starts timer

↓

RestClient

↓

Fraud Service
```

---

# Step 9: Controller

```java
@RestController
@RequestMapping("/payment")
public class PaymentController {

    private final PaymentService paymentService;

    public PaymentController(PaymentService paymentService) {
        this.paymentService = paymentService;
    }

    @GetMapping("/transfer")
    public CompletableFuture<String> transfer() {

        return paymentService.transferMoney();

    }

}
```

---

# What Happens Internally?

Timeline

```text
0 ms

↓

Controller

↓

CompletableFuture starts

↓

HTTP Call
```

Fraud Service

```text
Sleeping

↓

1 second
```

Timer

```text
2 seconds

↓

Timeout reached
```

Resilience4j

```text
Throws TimeoutException
```

The client receives an error after about **2 seconds**, even though the Fraud Service continues sleeping until it completes.

---

# Step 10: Add Fallback

```java
@TimeLimiter(name = "fraudService",
        fallbackMethod = "fallback")
public CompletableFuture<String> transferMoney() {

    return CompletableFuture.supplyAsync(() ->

            restClient.get()

                    .uri("/fraud/validate")

                    .retrieve()

                    .body(String.class)

    );

}

public CompletableFuture<String> fallback(Throwable ex) {

    return CompletableFuture.completedFuture(
            "Fraud service unavailable. Try later."
    );

}
```

Now

```text
Fraud Service

↓

5 sec

↓

Timeout after 2 sec

↓

Fallback

↓

Client gets graceful response
```

---

# But Wait... Is This the Best Way?

This is where enterprise knowledge comes in.

Using:

```java
CompletableFuture.supplyAsync(...)
```

uses the **ForkJoinPool.commonPool()** by default.

In production, that's usually **not recommended** because:

- It shares threads across the JVM.
    
- Heavy tasks can starve unrelated work.
    
- You have limited control over sizing and monitoring.
    

A better approach is to provide your own `ExecutorService`.

```java
@Configuration
public class AsyncConfig {

    @Bean
    public ExecutorService paymentExecutor() {
        return Executors.newFixedThreadPool(20);
    }
}
```

Then:

```java
@Service
public class PaymentService {

    private final RestClient restClient;
    private final ExecutorService paymentExecutor;

    public PaymentService(RestClient restClient,
                          ExecutorService paymentExecutor) {
        this.restClient = restClient;
        this.paymentExecutor = paymentExecutor;
    }

    @TimeLimiter(name = "fraudService")
    public CompletableFuture<String> transferMoney() {

        return CompletableFuture.supplyAsync(() ->
                restClient.get()
                        .uri("/fraud/validate")
                        .retrieve()
                        .body(String.class),
                paymentExecutor
        );
    }
}
```

This gives you control over thread count, queue size, naming, monitoring, and rejection policies.

---

# One More Enterprise Reality

In real Spring Boot applications, there are **two different kinds of timeouts** that are often used together:

1. **HTTP client timeouts** (configured on `RestClient`, `WebClient`, or Feign) to control connection and read/write behavior.
    
2. **Resilience4j TimeLimiter** to enforce a maximum execution time for the business operation.
    

Large organizations typically configure **both**. The HTTP client prevents low-level network waits, while `TimeLimiter` provides business-level protection and integrates with retries, circuit breakers, and fallbacks.

---

## Next Lesson

Before moving to the Retry pattern, I'd like to spend one dedicated lesson on **HTTP client timeouts** in Spring Boot.

We'll implement and compare:

- `RestClient`
    
- `WebClient`
    
- OpenFeign
    
- Apache HttpClient
    
- Connection timeout vs read timeout vs response timeout
    
- Why `TimeLimiter` alone is **not** sufficient
    
- How enterprises combine HTTP timeouts with Resilience4j
    

That lesson is essential because many developers confuse **network timeouts** with **Resilience4j's TimeLimiter**, even though they solve different problems.