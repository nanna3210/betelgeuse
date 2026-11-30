---
notion_page_id: 3f5db6aa-17a8-81d2-a225-d618659e1f08
---
✅ **Got It! You want to design a Spring Boot class that dynamically picks throttle values (like limit, refresh period, etc.) from the `application.yml` and applies them to the Resilience4j RateLimiter.**

I'll build you a **clean, reusable design**.

---

# ✅ **1. application.yml – Multiple Services Throttle Config**

```yaml
resilience4j:
  ratelimiter:
    instances:
      paymentService:
        limit-for-period: 5
        limit-refresh-period: 10s
        timeout-duration: 0
      orderService:
        limit-for-period: 2
        limit-refresh-period: 30s
        timeout-duration: 0
      reportService:
        limit-for-period: 1
        limit-refresh-period: 60s
        timeout-duration: 0
```

---

# ✅ **2. Service Classes**

We will have different services (`PaymentService`, `OrderService`, `ReportService`), all rate-limited based on `application.yml`.

---

### **`PaymentService.java`**

```java
package com.example.demo.service;

import io.github.resilience4j.ratelimiter.annotation.RateLimiter;
import org.springframework.stereotype.Service;

@Service
public class PaymentService {

    @RateLimiter(name = "paymentService", fallbackMethod = "fallback")
    public String processPayment() {
        return "✅ Payment processed successfully!";
    }

    public String fallback(Throwable t) {
        return "❌ Too many payment requests! Try again later.";
    }
}
```

---

### **`OrderService.java`**

```java
package com.example.demo.service;

import io.github.resilience4j.ratelimiter.annotation.RateLimiter;
import org.springframework.stereotype.Service;

@Service
public class OrderService {

    @RateLimiter(name = "orderService", fallbackMethod = "fallback")
    public String placeOrder() {
        return "✅ Order placed successfully!";
    }

    public String fallback(Throwable t) {
        return "❌ Too many order requests! Try again later.";
    }
}
```

---

### **`ReportService.java`**

```java
package com.example.demo.service;

import io.github.resilience4j.ratelimiter.annotation.RateLimiter;
import org.springframework.stereotype.Service;

@Service
public class ReportService {

    @RateLimiter(name = "reportService", fallbackMethod = "fallback")
    public String generateReport() {
        return "✅ Report generated successfully!";
    }

    public String fallback(Throwable t) {
        return "❌ Too many report generation requests! Try again later.";
    }
}
```

---

# ✅ **3. Controller to Expose APIs**

### **`ApiController.java`**

```java
package com.example.demo.controller;

import com.example.demo.service.OrderService;
import com.example.demo.service.PaymentService;
import com.example.demo.service.ReportService;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.ResponseEntity;

@RestController
@RequestMapping("/api")
public class ApiController {

    private final PaymentService paymentService;
    private final OrderService orderService;
    private final ReportService reportService;

    public ApiController(PaymentService paymentService, OrderService orderService, ReportService reportService) {
        this.paymentService = paymentService;
        this.orderService = orderService;
        this.reportService = reportService;
    }

    @PostMapping("/pay")
    public ResponseEntity<String> pay() {
        return ResponseEntity.ok(paymentService.processPayment());
    }

    @PostMapping("/order")
    public ResponseEntity<String> order() {
        return ResponseEntity.ok(orderService.placeOrder());
    }

    @GetMapping("/report")
    public ResponseEntity<String> report() {
        return ResponseEntity.ok(reportService.generateReport());
    }
}
```

---

# ✅ **4. Run and Test**

Start the app:

```bash
mvn spring-boot:run
```

### **Testing with Curl**

**1. Payment API:**

```bash
for i in {1..7}; do curl -X POST http://localhost:8080/api/pay; echo; done
```

✅ **First 5 requests (within 10s):** ✅ Payment processed successfully  
❌ **6th & 7th (within 10s):** ❌ Too many payment requests

**2. Order API:**

```bash
for i in {1..4}; do curl -X POST http://localhost:8080/api/order; echo; done
```

✅ First 2 allowed, then throttled for 30s.

---

# ✅ **5. How It Works?**

✔ **Values picked from `application.yml` automatically by Resilience4j.**  
✔ No manual configuration; only `@RateLimiter(name="...")` is required.  
✔ You can **add new services** just by adding in `application.yml`.

---

# ✅ **6. If You Want to Programmatically Read Throttle Values**

If you want a single class to **read and log all throttle values** from `application.yml`, you can use:

### **`ThrottleConfigReader.java`**

```java
package com.example.demo.config;

import io.github.resilience4j.ratelimiter.RateLimiterRegistry;
import io.github.resilience4j.ratelimiter.RateLimiterConfig;
import org.springframework.stereotype.Component;

@Component
public class ThrottleConfigReader {

    public ThrottleConfigReader(RateLimiterRegistry registry) {
        registry.getAllRateLimiters().forEach(rateLimiter -> {
            RateLimiterConfig config = rateLimiter.getRateLimiterConfig();
            System.out.println("Service: " + rateLimiter.getName());
            System.out.println("Limit per period: " + config.getLimitForPeriod());
            System.out.println("Refresh period: " + config.getLimitRefreshPeriod());
            System.out.println("Timeout duration: " + config.getTimeoutDuration());
        });
    }
}
```

When the app starts, it prints all configured throttle values.

---

✅ **Done!** Now you have:  
✔ Throttling based on values in `application.yml`.  
✔ Separate throttle per service.  
✔ Easy to extend.

---

🔥 **Do you want me to now:**

✅ **(A)** Show a **single dynamic generic method** that takes the service name (`paymentService`, `orderService`) as input and applies the correct throttle dynamically?  
✅ **(B)** Draw a **diagram explaining this flow for interviews**?  
✅ **(C)** Show how to make it **user-specific throttling (per logged-in user or API key)?**

Which one should I do?