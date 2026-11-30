Theek hai, hum `@Transactional` annotation par focus karenge aur **rate limiter** aur **AOP** (Aspect-Oriented Programming) ke concepts ko exclude karenge, sirf aapke **PaymentController** aur **CardPaymentService** ke context mein. Main `@Transactional` ke use ko simple aur clear tareeke se explain karunga, ek practical example ke saath jo database transactions ko handle karta hai. Yeh tutorial Hindi mein hoga aur aapke existing code ke context mein rahega, lekin sirf `PaymentController` aur `CardPaymentService` par focus karega. Hum rate limiter aur AOP-related code (jaise `@RateLimiter` ya custom aspects) ko hata denge.

### **@Transactional Kya Hai?**
`@Transactional` Spring Framework ka ek annotation hai jo database transactions ko manage karne ke liye use hota hai. Yeh ensure karta hai ki ek method ke andar ke database operations (jaise insert, update, delete) ek atomic unit ke roop mein execute hon:
- Ya to sab operations succeed hote hain aur commit ho jate hain.
- Ya agar koi error hota hai, to sab operations rollback ho jate hain, aur database mein koi change nahi hota.
- Yeh annotation service layer mein commonly use hota hai, jahan database operations hote hain.

### **@Transactional ke Key Attributes**
`@Transactional` ke kuch important attributes hain jo iske behavior ko control karte hain:
1. **`propagation`**:
   - Define karta hai ki transaction kaise behave karega.
   - Default: `Propagation.REQUIRED` (agar transaction nahi hai, to naya banaye; agar hai, to usme join kare).
   - Example: `Propagation.REQUIRES_NEW` (hamesha naya transaction banaye).
2. **`isolation`**:
   - Transaction ka isolation level set karta hai (concurrency issues jaise dirty reads ko control karta hai).
   - Default: `Isolation.DEFAULT` (database ka default isolation level).
   - Example: `Isolation.READ_COMMITTED` (prevents dirty reads).
3. **`rollbackOn`**:
   - Specify karta hai ki kaunse exceptions par rollback hona chahiye.
   - Default: Rollback hota hai on unchecked exceptions (`RuntimeException` ya `Error`).
   - Example: `@Transactional(rollbackOn = Exception.class)` (sabhi exceptions par rollback).
4. **`noRollbackFor`**:
   - Exceptions jinke liye rollback nahi hona chahiye.
   - Example: `@Transactional(noRollbackFor = IllegalArgumentException.class)`.
5. **`timeout`**:
   - Transaction ka maximum time (seconds mein); agar exceed hota hai, to rollback.
   - Example: `@Transactional(timeout = 30)`.
6. **`readOnly`**:
   - Agar `true`, to transaction sirf read operations ke liye optimize hota hai.
   - Example: `@Transactional(readOnly = true)`.

### **Setup Requirements**
Spring Boot mein `@Transactional` use karne ke liye:
1. **Dependencies**:
   - `spring-boot-starter-data-jpa` for JPA-based database operations.
   ```xml
   <dependency>
       <groupId>org.springframework.boot</groupId>
       <artifactId>spring-boot-starter-data-jpa</artifactId>
   </dependency>
   ```
2. **Database Configuration**:
   - `application.properties` mein DataSource configure karein:
   ```properties
   spring.datasource.url=jdbc:mysql://localhost:3306/payment_db
   spring.datasource.username=root
   spring.datasource.password=password
   spring.jpa.hibernate.ddl-auto=update
   paymentApiUrl=https://api.payment.com
   logging.level.com.example=DEBUG
   logging.level.org.springframework.transaction=DEBUG
   ```
3. **Transaction Management**:
   - Spring Boot automatically transaction management enable karta hai jab JPA dependency hoti hai, to `@EnableTransactionManagement` ki zarurat nahi.

### **Practical Example in Your Context**
Hum aapke code ko simplify karenge, sirf `PaymentController` aur `CardPaymentService` ko rakhte huye, aur `@Transactional` ka use dikhayenge database operations ke liye. Hum ek `PaymentTransaction` entity banayenge jo payment details ko database mein save karega, aur `@Transactional` ensure karega ki operations atomic hain.

#### **Step 1: Entity Class for Payment**
```java
package com.example.entity;

import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import java.time.LocalDateTime;

@Entity
public class PaymentTransaction {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    private String paymentType;
    private double amount;
    private String status;
    private LocalDateTime timestamp;

    // Constructors
    public PaymentTransaction() {}

    public PaymentTransaction(String paymentType, double amount, String status) {
        this.paymentType = paymentType;
        this.amount = amount;
        this.status = status;
        this.timestamp = LocalDateTime.now();
    }

    // Getters and Setters
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getPaymentType() { return paymentType; }
    public void setPaymentType(String paymentType) { this.paymentType = paymentType; }
    public double getAmount() { return amount; }
    public void setAmount(double amount) { this.amount = amount; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public LocalDateTime getTimestamp() { return timestamp; }
    public void setTimestamp(LocalDateTime timestamp) { this.timestamp = timestamp; }
}
```

#### **Step 2: Repository for Database Operations**
```java
package com.example.repository;

import com.example.entity.PaymentTransaction;
import org.springframework.data.jpa.repository.JpaRepository;

public interface PaymentTransactionRepository extends JpaRepository<PaymentTransaction, Long> {
}
```

#### **Step 3: CardPaymentService with @Transactional**
Hum `CardPaymentService` ko modify karenge, `@RateLimiter` aur `PaymentServiceFactory` ko hata kar, aur sirf `PaymentService` interface ke saath kaam karenge. Yeh service database mein payment transaction save karega aur external API call karega.

```java
package com.example.service;

import com.example.entity.PaymentTransaction;
import com.example.repository.PaymentTransactionRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.client.RestTemplate;

@Service
public class CardPaymentService implements PaymentService {
    private static final Logger logger = LoggerFactory.getLogger(CardPaymentService.class);
    private final RestTemplate restTemplate;
    private final String paymentApiUrl;
    private final PaymentTransactionRepository paymentTransactionRepository;

    @Autowired
    public CardPaymentService(
            RestTemplate restTemplate,
            @Qualifier("paymentApiUrl") String paymentApiUrl,
            PaymentTransactionRepository paymentTransactionRepository) {
        this.restTemplate = restTemplate;
        this.paymentApiUrl = paymentApiUrl;
        this.paymentTransactionRepository = paymentTransactionRepository;
    }

    @Override
    @Transactional(rollbackOn = Exception.class)
    public String processPayment(double amount) {
        logger.info("Processing card payment of {} via {}", amount, paymentApiUrl);

        // Save transaction to database
        PaymentTransaction transaction = new PaymentTransaction("card", amount, "PENDING");
        paymentTransactionRepository.save(transaction);

        // Simulate external API call
        String apiResponse = restTemplate.getForObject(paymentApiUrl, String.class);

        // Update transaction status
        transaction.setStatus("SUCCESS");
        paymentTransactionRepository.save(transaction);

        // Simulate a failure to test rollback
        if (apiResponse == null) {
            throw new RuntimeException("Payment API failed");
        }

        return "Card Payment of " + amount + " processed via " + paymentApiUrl;
    }
}
```

**Explanation**:
- **`PaymentService` Interface**:
  ```java
  package com.example.service;

  public interface PaymentService {
      String processPayment(double amount);
  }
  ```
  - Interface ko modify kiya gaya hai to include `amount` parameter, taki payment amount dynamically pass kiya ja sake.
- **`@Transactional(rollbackOn = Exception.class)`**:
  - Yeh ensure karta hai ki `processPayment` method ke andar ke database operations (`save`) aur API call ek transaction ke andar hote hain.
  - Agar koi exception (including checked exceptions) throw hoti hai, to transaction rollback ho jata hai, aur database mein koi change nahi hota.
- **Flow**:
  - Transaction start hota hai.
  - `PENDING` status ke saath transaction save hota hai.
  - External API call hota hai.
  - Transaction status `SUCCESS` mein update hota hai.
  - Agar API call fail hota hai (`apiResponse == null`), to exception throw hoti hai, aur transaction rollback ho jata hai (dono `save` operations revert ho jate hain).

#### **Step 4: PaymentController**
`PaymentController` ko simplify karte hain, `PaymentServiceFactory` aur rate limiter ke references hata kar, aur sirf `CardPaymentService` ka use karte hain. Hum ek `amount` parameter bhi add karenge.

```java
package com.example.controller;

import com.example.service.CardPaymentService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
public class PaymentController {
    private final CardPaymentService cardPaymentService;

    @Autowired
    public PaymentController(CardPaymentService cardPaymentService) {
        this.cardPaymentService = cardPaymentService;
    }

    @PostMapping("/pay/card")
    public ResponseEntity<String> doPayment(@RequestParam double amount) {
        try {
            String result = cardPaymentService.processPayment(amount);
            return ResponseEntity.ok(result);
        } catch (Exception ex) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body("Payment processing failed: " + ex.getMessage());
        }
    }
}
```

**Explanation**:
- **`@PostMapping("/pay/card")`**: Sirf card payments ke liye endpoint, aur `amount` ko `@RequestParam` se lete hain.
- **Exception Handling**: Generic exception handling to capture any failures (including transaction rollbacks).
- **No Rate Limiter**: Rate limiter logic hata diya gaya hai as per your request.

#### **Step 5: Test the Application**
1. **Start Application**:
   - Run: `mvn spring-boot:run` ya IDE se.
   - Ensure MySQL database (`payment_db`) running hai aur configured hai.

2. **Test Successful Payment**:
   - Send POST request:
     ```bash
     curl -X POST "http://localhost:8080/pay/card?amount=100.0"
     ```
   - **Expected Response**: `200 OK` with body: `Card Payment of 100.0 processed via https://api.payment.com`
   - **Database Check**: `payment_db.payment_transaction` table mein ek entry honi chahiye:
     - `paymentType=card`, `amount=100.0`, `status=SUCCESS`, `timestamp=<current_time>`.
   - **Logs**:
     ```
     DEBUG com.example.service.CardPaymentService - Processing card payment of 100.0 via https://api.payment.com
     DEBUG org.springframework.transaction - Creating new transaction with name [com.example.service.CardPaymentService.processPayment]: PROPAGATION_REQUIRED,ISOLATION_DEFAULT; ''
     DEBUG org.springframework.transaction - Completing transaction for [com.example.service.CardPaymentService.processPayment]
     ```

3. **Test Transaction Rollback**:
   - Modify `paymentApiUrl` to an invalid URL (e.g., `paymentApiUrl=https://invalid-api.com` in `application.properties`) or temporarily change `CardPaymentService` to force a failure:
     ```java
     String apiResponse = null; // Simulate API failure
     ```
   - Send request:
     ```bash
     curl -X POST "http://localhost:8080/pay/card?amount=100.0"
     ```
   - **Expected Response**: `500 Internal Server Error` with body: `Payment processing failed: Payment API failed`
   - **Database Check**: `payment_transaction` table mein koi new entry nahi honi chahiye (rollback ke wajah se).
   - **Logs**:
     ```
     DEBUG com.example.service.CardPaymentService - Processing card payment of 100.0 via https://invalid-api.com
     DEBUG org.springframework.transaction - Creating new transaction with name [com.example.service.CardPaymentService.processPayment]: PROPAGATION_REQUIRED,ISOLATION_DEFAULT; ''
     DEBUG org.springframework.transaction - Rolling back transaction on [com.example.service.CardPaymentService.processPayment] due to [java.lang.RuntimeException: Payment API failed]
     ```

4. **Test Multiple Requests**:
   - Send multiple requests to verify transactional behavior:
     ```bash
     for i in {1..3}; do
       curl -X POST "http://localhost:8080/pay/card?amount=100.0"
       echo "Request $i completed"
       sleep 1
     done
     ```
   - **Expected Output**: Har request ke liye ek new transaction banega, aur database mein har successful request ke liye ek entry hogi.

#### **Step 6: Configuration**
Ensure `application.properties` correct hai:
```properties
spring.datasource.url=jdbc:mysql://localhost:3306/payment_db
spring.datasource.username=root
spring.datasource.password=password
spring.jpa.hibernate.ddl-auto=update
paymentApiUrl=https://api.payment.com
logging.level.com.example=DEBUG
logging.level.org.springframework.transaction=DEBUG
```

### **How @Transactional Works Here**
- **Transaction Scope**: `processPayment` method ke start se end tak ek transaction create hota hai.
- **Atomicity**: Dono database operations (`save` for `PENDING` aur `save` for `SUCCESS`) ek hi transaction ke andar hote hain.
- **Rollback**: Agar API call fail hota hai ya koi exception throw hoti hai, to dono `save` operations rollback ho jate hain.
- **Logging**: Transaction logs (`org.springframework.transaction`) dikhayenge ki transaction kab start, commit, ya rollback hua.

### **Best Practices for @Transactional**
1. **Service Layer mein Use Karein**: `@Transactional` ko `CardPaymentService` jaise service classes par lagayein, na ki `PaymentController` par, kyunki controllers UI logic ke liye hote hain.
2. **Specific Rollback Rules**: `rollbackOn` ya `noRollbackFor` ka use karke exceptions ko carefully handle karein.
3. **Small Transaction Scope**: Sirf wahi code `@Transactional` ke andar rakhein jo database operations involve karta hai.
4. **Read-Only for Queries**: Agar method sirf read karta hai, to `@Transactional(readOnly = true)` use karein for performance optimization.
5. **Test Rollback**: Hamesha test cases likhein jo rollback behavior verify karein, jaise failure scenarios.
6. **Avoid Self-Invocation**: Agar `processPayment` ko same class ke doosre method se call karte hain, to `@Transactional` bypass ho sakta hai (Spring proxy ke wajah se). Iske liye service ko inject karein ya separate method banayein.

### **Testing Rollback with Unit Test**
Ek simple unit test jo `@Transactional` behavior verify karta hai:
```java
package com.example.service;

import com.example.entity.PaymentTransaction;
import com.example.repository.PaymentTransactionRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.TestPropertySource;

import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest
@TestPropertySource(properties = {"paymentApiUrl=https://api.payment.com"})
public class CardPaymentServiceTest {
    @Autowired
    private CardPaymentService cardPaymentService;
    @Autowired
    private PaymentTransactionRepository paymentTransactionRepository;

    @Test
    public void testSuccessfulPayment() {
        String result = cardPaymentService.processPayment(100.0);
        assertEquals("Card Payment of 100.0 processed via https://api.payment.com", result);

        PaymentTransaction transaction = paymentTransactionRepository.findAll().get(0);
        assertEquals("card", transaction.getPaymentType());
        assertEquals("SUCCESS", transaction.getStatus());
        assertEquals(100.0, transaction.getAmount());
    }

    @Test
    public void testPaymentRollback() {
        // Simulate failure by modifying paymentApiUrl or mocking RestTemplate
        // For simplicity, assume invalid URL causes null response
        assertThrows(RuntimeException.class, () -> cardPaymentService.processPayment(100.0));
        assertTrue(paymentTransactionRepository.findAll().isEmpty());
    }
}
```

### **Key Points**
- `@Transactional` ensure karta hai ki `CardPaymentService.processPayment` ke database operations atomic hain.
- Agar external API call fail hota hai, to database mein koi change nahi hota.
- Controller mein rate limiter aur factory hata diya gaya hai, aur sirf `CardPaymentService` ka use kiya gaya hai.
- Transaction logs debugging ke liye helpful hain.

### **Further Learning**
- **Spring Transaction Management**: [Spring Docs](https://docs.spring.io/spring-framework/docs/current/reference/html/data-access.html#transaction)
- **Baeldung Tutorials**: `@Transactional` ke practical examples ke liye.
- **Spring Boot JPA**: [JPA Docs](https://docs.spring.io/spring-data/jpa/docs/current/reference/html/)

Agar aapko `@Transactional` ke saath aur specific examples chahiye (e.g., nested transactions, custom isolation levels), ya koi specific test case banane mein madad chahiye, to batayein! Main aapke simplified context (sirf `PaymentController` aur `CardPaymentService`) mein aur targeted code provide kar sakta hu.