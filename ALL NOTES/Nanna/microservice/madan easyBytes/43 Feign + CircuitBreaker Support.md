---
notion_page_id: 3f5db6aa-17a8-81eb-9694-eacb184422bc
---
Got it 👍 Let me explain slowly and step by step, without mixing too much theory.

---

## 🚀 Step 1: What’s Feign?

- Feign is just a **Java interface** that lets you call another microservice easily.
    
- Instead of writing `RestTemplate` or `WebClient`, you just do:
    

```java
@FeignClient(name = "payment-service")
public interface PaymentClient {
   @GetMapping("/payments/status")
   String getStatus();
}
```

Now calling `paymentClient.getStatus()` actually makes an HTTP call to the `payment-service`.

---

## 🚀 Step 2: What’s CircuitBreaker?

- CircuitBreaker protects calls when a service is **down or slow**.
    
- It has **3 states**:
    
    - **Closed** → Everything works, requests pass normally.
        
    - **Open** → Service is failing, breaker opens, requests are blocked immediately.
        
    - **Half-Open** → After a pause, a few test requests are allowed. If success → goes back to Closed, else stays Open.
        

---

## 🚀 Step 3: Feign + CircuitBreaker Support

- Normally, Feign just makes HTTP calls. If the other service is down, your app **hangs or crashes**.
    
- With **Spring Cloud CircuitBreaker support**, Feign calls are **automatically wrapped** in a circuit breaker.
    
- That means **you can add a fallback method/class** so that your service still responds gracefully.
    

---

## 🚀 Step 4: Example

### 1️⃣ Add dependencies

```xml
<dependency>
    <groupId>org.springframework.cloud</groupId>
    <artifactId>spring-cloud-starter-openfeign</artifactId>
</dependency>

<dependency>
    <groupId>org.springframework.cloud</groupId>
    <artifactId>spring-cloud-starter-circuitbreaker-resilience4j</artifactId>
</dependency>
```

### 2️⃣ Enable Feign

```java
@SpringBootApplication
@EnableFeignClients
public class BookingServiceApplication {
    public static void main(String[] args) {
        SpringApplication.run(BookingServiceApplication.class, args);
    }
}
```

### 3️⃣ Feign Client with Fallback

```java
@FeignClient(
    name = "payment-service",
    url = "http://localhost:9090",   // payment service base URL
    fallback = PaymentClientFallback.class
)
public interface PaymentClient {
    @GetMapping("/payments/status")
    String getStatus();
}
```

### 4️⃣ Fallback Class

```java
@Component
public class PaymentClientFallback implements PaymentClient {
    @Override
    public String getStatus() {
        return "Payment Service is DOWN - fallback response!";
    }
}
```

### 5️⃣ Use in Service

```java
@Service
public class BookingService {
    private final PaymentClient paymentClient;

    public BookingService(PaymentClient paymentClient) {
        this.paymentClient = paymentClient;
    }

    public String processBooking() {
        return paymentClient.getStatus();
    }
}
```

---

## 🚀 Step 5: Config in `application.yml`

```yaml
feign:
  circuitbreaker:
    enabled: true   # Enables CircuitBreaker for Feign clients

resilience4j:
  circuitbreaker:
    instances:
      payment-service:   # Feign client name
        slidingWindowSize: 5
        failureRateThreshold: 50
        waitDurationInOpenState: 5s
```

---

## 🚀 Step 6: What happens when Payment Service is DOWN?

- Without CircuitBreaker → Booking service will throw error or timeout.
    
- With CircuitBreaker → Fallback is used, and you return a safe message:  
    `"Payment Service is DOWN - fallback response!"`.
    

---

✅ **In short:**

- API Gateway CircuitBreaker = protects **edge calls from clients**.
    
- Feign + CircuitBreaker = protects **service-to-service calls inside your system**.
    

---

Would you like me to now **draw a simple diagram (Obsidian Mermaid)** showing:

1. Booking → Payment (normal flow)
    
2. Booking → Fallback (when circuit breaker opens)?