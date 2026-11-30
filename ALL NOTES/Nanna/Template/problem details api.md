---
notion_page_id: 3f5db6aa-17a8-81a7-866d-e82297fd0004
---
# 🚨 What is Problem Details API?

It’s a **standard JSON structure for error responses** so that all APIs return errors in a consistent, machine-readable way.

---

# 📦 Standard Response Format

{  
  "type": "https://example.com/errors/not-found",  
  "title": "Resource not found",  
  "status": 404,  
  "detail": "User with id 10 not found",  
  "instance": "/users/10"  
}

---

# 🧠 Field Meaning

|Field|Meaning|
|---|---|
|`type`|URI identifying error type|
|`title`|Short summary|
|`status`|HTTP status code|
|`detail`|Detailed explanation|
|`instance`|API path where error occurred|

---

# 🔥 Why It’s Used

- Standardized error handling
- Better frontend-backend communication
- Easier debugging
- Used in **microservices + APIs + distributed systems**

---

# ⚙️ Spring Boot Implementation (Important for You)

Since you’re working with Spring Boot, here’s how to implement it.

---

## ✅ Using Built-in `ProblemDetail` (Spring Boot 3+)

Spring Boot 3 introduced native support:

@GetMapping("/users/{id}")  
public User getUser(@PathVariable int id) {  
    throw new UserNotFoundException("User not found");  
}

### Exception Handler:

@ExceptionHandler(UserNotFoundException.class)  
public ProblemDetail handleUserNotFound(UserNotFoundException ex) {  
  
    ProblemDetail problemDetail = ProblemDetail.forStatus(404);  
      
    problemDetail.setTitle("User Not Found");  
    problemDetail.setDetail(ex.getMessage());  
    problemDetail.setProperty("timestamp", LocalDateTime.now());  
  
    return problemDetail;  
}

---

## 🧱 Global Exception Handling (Best Practice)

@RestControllerAdvice  
public class GlobalExceptionHandler {  
  
    @ExceptionHandler(Exception.class)  
    public ProblemDetail handleGeneric(Exception ex) {  
  
        ProblemDetail pd = ProblemDetail.forStatus(500);  
        pd.setTitle("Internal Server Error");  
        pd.setDetail(ex.getMessage());  
  
        return pd;  
    }  
}

---

# 🏗️ Real-Time Example (Your Microservice Project)

### Scenario:

Booking Service calls Payment Service

👉 If payment fails:

{  
  "type": "/errors/payment-failed",  
  "title": "Payment Failed",  
  "status": 400,  
  "detail": "Card declined",  
  "instance": "/payments"  
}

👉 Orchestrator can:

- Retry
- Trigger Saga Compensation

---

# 🔁 With Feign Client (Important)

Handle downstream errors:

try {  
    paymentClient.processPayment(request);  
} catch (FeignException ex) {  
    throw new PaymentFailedException(ex.contentUTF8());  
}

---

# 🧪 Custom Fields (Very Useful)

You can extend:

pd.setProperty("errorCode", "PAYMENT_001");  
pd.setProperty("traceId", MDC.get("traceId"));

---

# 📊 Interview Ready Answer

**What is Problem Details API?**

> It is a standardized error response format defined in RFC 7807 that provides structured and consistent error details in REST APIs, improving interoperability and debugging.