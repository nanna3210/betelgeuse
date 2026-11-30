---
notion_page_id: 3f5db6aa-17a8-81b9-b327-fe7d6ed4a48b
---
To implement a circuit breaker in an **API Gateway** using Spring Boot, you can use **Resilience4j** or **Spring Cloud Gateway**'s built-in circuit breaker support (via **Spring Cloud Circuit Breaker**).

Here’s how you can set it up step by step:

---

### **1. Add Dependencies**

Add the following dependencies to your `pom.xml` for Spring Cloud Gateway and Resilience4j support:

```xml
<dependency>
    <groupId>org.springframework.cloud</groupId>
    <artifactId>spring-cloud-starter-gateway</artifactId>
</dependency>
<dependency>
    <groupId>org.springframework.cloud</groupId>
    <artifactId>spring-cloud-starter-circuitbreaker-resilience4j</artifactId>
</dependency>
```

If using Maven, ensure you include the correct Spring Cloud BOM in your `dependencyManagement`:

```xml
<dependencyManagement>
    <dependencies>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-dependencies</artifactId>
            <version>2023.0.3</version> <!-- Use the appropriate version -->
            <type>pom</type>
            <scope>import</scope>
        </dependency>
    </dependencies>
</dependencyManagement>
```

---

### **2. Configure Circuit Breaker in `application.yml`**

Define the routes and configure the circuit breaker in the `application.yml` file:

```yaml
spring:
  cloud:
    gateway:
      routes:
        - id: example-service
          uri: http://localhost:8081 # Target microservice
          predicates:
            - Path=/example/**
          filters:
            - name: CircuitBreaker
              args:
                name: exampleCircuitBreaker
                fallbackUri: forward:/fallback # Fallback endpoint
resilience4j.circuitbreaker:
  instances:
    exampleCircuitBreaker:
      register-health-indicator: true
      failure-rate-threshold: 50
      wait-duration-in-open-state: 10000ms
      permitted-number-of-calls-in-half-open-state: 5
      sliding-window-size: 10
      sliding-window-type: COUNT_BASED
```

In this example:

- Requests to `/example/**` are forwarded to the `example-service`.
- The circuit breaker named `exampleCircuitBreaker` is applied.
- When the circuit breaker is open, requests are routed to `/fallback`.

---

### **3. Create a Fallback Endpoint**

Define a fallback endpoint in a `@RestController` to handle failed requests:

```java
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class FallbackController {

    @GetMapping("/fallback")
    public String fallback() {
        return "Fallback response: The service is currently unavailable. Please try again later.";
    }
}
```

---

### **4. Enable Gateway Circuit Breaker**

Add `@EnableCircuitBreaker` in your main application class if needed:

```java
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class ApiGatewayApplication {
    public static void main(String[] args) {
        SpringApplication.run(ApiGatewayApplication.class, args);
    }
}
```

---

### **5. Test the Circuit Breaker**

1. Start your **API Gateway** application and the downstream service (e.g., `example-service` on port `8081`).
2. Simulate a failure in the downstream service (e.g., shut it down or force an exception).
3. Access the API Gateway route (e.g., `http://localhost:8080/example/some-endpoint`):
    - When the downstream service is healthy, requests are forwarded.
    - When the downstream service fails, the fallback endpoint is invoked.

---

### **6. Customize Fallback Logic (Optional)**

You can extend the fallback to include more detailed responses or dynamic behavior. For example:

```java
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.HashMap;
import java.util.Map;

@RestController
public class FallbackController {

    @RequestMapping("/fallback")
    public Map<String, Object> fallback() {
        Map<String, Object> response = new HashMap<>();
        response.put("message", "Service is unavailable");
        response.put("timestamp", System.currentTimeMillis());
        response.put("status", "FAILED");
        return response;
    }
}
```

---

### **7. Advanced: Use Java DSL for Configuration**

If you prefer Java-based configuration, you can configure the circuit breaker programmatically:

```java
import org.springframework.cloud.gateway.route.RouteLocator;
import org.springframework.cloud.gateway.route.builder.RouteLocatorBuilder;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class GatewayConfig {

    @Bean
    public RouteLocator routes(RouteLocatorBuilder builder) {
        return builder.routes()
            .route("example-service", r -> r.path("/example/**")
                .filters(f -> f.circuitBreaker(c -> c.setName("exampleCircuitBreaker")
                                                     .setFallbackUri("forward:/fallback")))
                .uri("http://localhost:8081"))
            .build();
    }
}
```

---

This setup allows your **API Gateway** to gracefully handle failures and fallback scenarios with a circuit breaker mechanism! Would you like further clarification or an example for a specific use case?