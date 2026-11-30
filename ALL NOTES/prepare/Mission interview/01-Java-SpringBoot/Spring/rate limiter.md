---
notion_page_id: 3f5db6aa-17a8-8178-91ff-ef0a76f1d424
---
✅ **Absolutely! If you want to configure throttling (rate limiting) directly via `application.properties` without manually writing filters, you can use **Resilience4j**’s **RateLimiter**.**

Resilience4j is perfect because it integrates with Spring Boot and lets you configure throttling just from properties.

---

# ✅ **1. Add Resilience4j Dependency**

### **`pom.xml`**

```xml
<dependency>
    <groupId>io.github.resilience4j</groupId>
    <artifactId>resilience4j-spring-boot3</artifactId>
    <version>2.2.0</version>
</dependency>
```

(Compatible with Spring Boot 3.x)

---

# ✅ **2. Configure Throttling in `application.properties`**

You can define the **throttle value here**:

```properties
# ✅ Throttle value: 5 calls per 10 seconds
resilience4j.ratelimiter.instances.paymentService.limit-for-period=5
resilience4j.ratelimiter.instances.paymentService.limit-refresh-period=10s
resilience4j.ratelimiter.instances.paymentService.timeout-duration=0
```

---

# ✅ **3. Use It in Your Service**

You just annotate the method with `@RateLimiter`, and Resilience4j will automatically handle throttling.

### **`PaymentService.java`**

```java
package com.example.demo.service;

import io.github.resilience4j.ratelimiter.annotation.RateLimiter;
import org.springframework.stereotype.Service;

@Service
public class PaymentService {

    @RateLimiter(name = "paymentService")
    public String processPayment() {
        return "✅ Payment processed successfully!";
    }
}
```

---

# ✅ **4. Controller**

### **`PaymentController.java`**

```java
package com.example.demo.controller;

import com.example.demo.service.PaymentService;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class PaymentController {

    private final PaymentService paymentService;

    public PaymentController(PaymentService paymentService) {
        this.paymentService = paymentService;
    }

    @PostMapping("/pay")
    public String doPayment() {
        return paymentService.processPayment();
    }
}
```

---

# ✅ **5. Run & Test**

Start the app:

```bash
mvn spring-boot:run
```

Hit API more than 5 times within 10 seconds:

```bash
curl -X POST http://localhost:8080/pay
```

✅ **First 5 requests →** `✅ Payment processed successfully!`  
❌ **6th request (within 10s) →**

Resilience4j throws:

```json
{
  "timestamp": "...",
  "status": 500,
  "error": "Internal Server Error",
  "message": "RateLimiter 'paymentService' does not permit further calls"
}
```

---

# ✅ **6. Handling Fallback Gracefully**

You can define a fallback method if throttled:

```java
@RateLimiter(name = "paymentService", fallbackMethod = "paymentFallback")
public String processPayment() {
    return "✅ Payment processed successfully!";
}

public String paymentFallback(Throwable t) {
    return "❌ Too many requests! Try again later.";
}
```

Now the response will be a friendly message instead of an exception.

---

# ✅ **7. Summary**

✔ **Throttle Value:** Fully configured in `application.properties`  
✔ **No manual filters or Bucket4j required**  
✔ **Perfect for method-level rate limiting**

---

🔥 **Do you want me to now:**

✅ **A)** Show how to define **different throttle values for multiple services (`orderService`, `paymentService`)** just from properties?  
✅ **B)** Give you a **real-time scenario (e.g., Payment API: 5 calls/10s, Reporting API: 2 calls/min)**?  
✅ **C)** Draw a **one-page diagram of Resilience4j RateLimiter flow** (for interview prep)?

Which one should I do for you?