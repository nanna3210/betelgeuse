---
notion_page_id: 3f5db6aa-17a8-8148-9cce-fd61901c5d0d
---
**`/actuator/circuitbreakerevents`** endpoint
Great question 👍 Let’s go step by step into the **`/actuator/circuitbreakerevents`** endpoint in **Spring Boot** when using **Resilience4j Circuit Breaker**.

---

## 🔹 What is `/actuator/circuitbreakerevents`?

It is an **Actuator endpoint** exposed by **Resilience4j** that shows all **circuit breaker state transitions and events** happening inside your application.  
It lets you see:

- When a **circuit breaker opens, closes, or half-opens**
    
- When a **call is successful, failed, or ignored**
    
- When **fallbacks are applied**
    

This is very useful for debugging **resilience behavior**.

---

## 🔹 Example Response (`/actuator/circuitbreakerevents`)

If you hit:

```
http://localhost:8080/actuator/circuitbreakerevents
```

You might see JSON like this:

```json
{
  "circuitBreakerEvents": [
    {
      "circuitBreakerName": "paymentService",
      "type": "ERROR",
      "creationTime": "2025-10-02T12:15:42.123Z",
      "errorMessage": "java.net.ConnectException: Connection refused",
      "durationInMs": 10
    },
    {
      "circuitBreakerName": "paymentService",
      "type": "NOT_PERMITTED",
      "creationTime": "2025-10-02T12:15:43.456Z"
    },
    {
      "circuitBreakerName": "paymentService",
      "type": "SUCCESS",
      "creationTime": "2025-10-02T12:15:44.789Z",
      "durationInMs": 5
    },
    {
      "circuitBreakerName": "paymentService",
      "type": "STATE_TRANSITION",
      "stateTransition": "CLOSED_TO_OPEN",
      "creationTime": "2025-10-02T12:15:43.500Z"
    }
  ]
}
```

---

## 🔹 Event Types

Resilience4j produces several **event types**:

- `SUCCESS` → Call succeeded
    
- `ERROR` → Call failed (exception)
    
- `IGNORED_ERROR` → Call failed but ignored due to configuration (e.g., ignoring certain exceptions)
    
- `NOT_PERMITTED` → Request blocked because circuit breaker was **OPEN**
    
- `STATE_TRANSITION` → Circuit breaker state changed (CLOSED → OPEN, OPEN → HALF_OPEN, etc.)
    

---

## 🔹 How to Enable It

1. **Add dependencies**  
    In `pom.xml`:
    
    ```xml
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-actuator</artifactId>
    </dependency>
    <dependency>
        <groupId>io.github.resilience4j</groupId>
        <artifactId>resilience4j-spring-boot3</artifactId>
    </dependency>
    ```
    
2. **Expose actuator endpoints** in `application.yml`:
    
    ```yaml
    management:
      endpoints:
        web:
          exposure:
            include: health, info, metrics, circuitbreakerevents
    ```
    
3. **Configure circuit breakers**:
    
    ```yaml
    resilience4j:
      circuitbreaker:
        instances:
          paymentService:
            registerHealthIndicator: true
            slidingWindowSize: 5
            minimumNumberOfCalls: 3
            failureRateThreshold: 50
            waitDurationInOpenState: 10s
    ```
    
4. **Access endpoint**:
    
    ```
    GET http://localhost:8080/actuator/circuitbreakerevents
    ```
    

---

## 🔹 Usefulness

- **Debugging**: See why requests are failing.
    
- **Monitoring**: Detect when a service becomes unstable.
    
- **Observability**: Combine with `metrics` and `health` endpoints.
    

---

👉 Nanna, do you want me to also show you how to **visualize these events in real-time** (e.g., using **Spring Boot Admin Dashboard** or streaming them via **Kafka/Log**)?