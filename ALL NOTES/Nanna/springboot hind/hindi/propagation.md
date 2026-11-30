`@Transactional` annotation mein **propagation** attribute transaction ke behavior ko define karta hai, yani yeh batata hai ki ek method call ke dauran transaction kaise manage hoga—naya transaction banega, existing transaction mein join karega, ya koi aur behavior hoga. Spring Framework mein 7 propagation types hote hain, aur main inhe ek-ek karke, Hindi mein, detailed scenarios ke saath explain karunga, jo aapke `PaymentController` aur `CardPaymentService` ke simplified context (rate limiter aur AOP ke bina) ke saath relate karenge. Har propagation type ke liye ek practical example aur uska behavior dikhaya jayega.

### **Spring Transaction Propagation Types**
Spring ke `org.springframework.transaction.annotation.Propagation` enum mein yeh 7 propagation types hote hain:
1. `REQUIRED` (Default)
2. `REQUIRES_NEW`
3. `NESTED`
4. `MANDATORY`
5. `NEVER`
6. `NOT_SUPPORTED`
7. `SUPPORTS`

Hum har ek ko detailed scenarios ke saath cover karenge, using aapka `PaymentController` aur `CardPaymentService` setup, jahan hum database operations (payment transactions) ko manage karte hain. Neeche har propagation type ke liye explanation aur code example hai, assuming ek database (`payment_db`) aur `PaymentTransaction` entity ke saath kaam kar rahe hain.

---

### **1. Propagation.REQUIRED (Default)**
- **Definition**: Agar koi transaction already chal raha hai, to usme join karta hai; agar nahi hai, to naya transaction start karta hai.
- **Behavior**:
  - Sabse common propagation type.
  - Agar parent method transactional hai, to child method usi transaction mein execute hota hai.
  - Agar koi exception hoti hai, to pura transaction (parent aur child dono) rollback hota hai.
- **Use Case**: Jab aapko ensure karna ho ki multiple operations ek hi transaction ke andar hon (atomicity).

**Scenario**:
- `CardPaymentService` ek payment transaction save karta hai aur ek balance update karta hai.
- `PaymentController` se `processPayment` call hota hai.
- Agar koi error hota hai, to dono operations rollback honi chahiye.

**Code Example**:
```java
@Service
public class CardPaymentService implements PaymentService {
    private static final Logger logger = LoggerFactory.getLogger(CardPaymentService.class);
    private final PaymentTransactionRepository paymentTransactionRepository;
    private final BalanceRepository balanceRepository;

    @Autowired
    public CardPaymentService(PaymentTransactionRepository paymentTransactionRepository, BalanceRepository balanceRepository) {
        this.paymentTransactionRepository = paymentTransactionRepository;
        this.balanceRepository = balanceRepository;
    }

    @Transactional(propagation = Propagation.REQUIRED)
    public String processPayment(double amount) {
        logger.info("Processing payment of {}", amount);

        // Save payment transaction
        PaymentTransaction transaction = new PaymentTransaction("card", amount, "SUCCESS");
        paymentTransactionRepository.save(transaction);

        // Update balance
        updateBalance(amount);

        return "Payment of " + amount + " processed";
    }

    @Transactional(propagation = Propagation.REQUIRED)
    public void updateBalance(double amount) {
        Balance balance = balanceRepository.findById(1L).orElse(new Balance(1L, 1000.0));
        balance.setAmount(balance.getAmount() - amount);
        balanceRepository.save(balance);

        // Simulate failure
        if (amount > 500) {
            throw new RuntimeException("Amount too large");
        }
    }
}
```

**Controller**:
```java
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
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body("Payment failed: " + ex.getMessage());
        }
    }
}
```

**Entities**:
```java
@Entity
public class PaymentTransaction {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    private String paymentType;
    private double amount;
    private String status;
    private LocalDateTime timestamp;

    public PaymentTransaction() {}
    public PaymentTransaction(String paymentType, double amount, String status) {
        this.paymentType = paymentType;
        this.amount = amount;
        this.status = status;
        this.timestamp = LocalDateTime.now();
    }
    // Getters and Setters
}

@Entity
public class Balance {
    @Id
    private Long id;
    private double amount;

    public Balance() {}
    public Balance(Long id, double amount) {
        this.id = id;
        this.amount = amount;
    }
    // Getters and Setters
}
```

**Repositories**:
```java
public interface PaymentTransactionRepository extends JpaRepository<PaymentTransaction, Long> {}
public interface BalanceRepository extends JpaRepository<Balance, Long> {}
```

**Test**:
- Request: `curl -X POST "http://localhost:8080/pay/card?amount=100.0"`
  - Response: `200 OK`, `Payment of 100.0 processed`
  - Database: Transaction saved (`amount=100.0`, `status=SUCCESS`), balance updated (`amount=900.0`).
- Request: `curl -X POST "http://localhost:8080/pay/card?amount=600.0"`
  - Response: `500 Internal Server Error`, `Payment failed: Amount too large`
  - Database: No transaction saved, no balance update (rollback).

**Explanation**:
- `processPayment` aur `updateBalance` dono `Propagation.REQUIRED` ke saath ek hi transaction mein execute hote hain.
- Agar `updateBalance` fail hota hai (amount > 500), to dono operations rollback ho jate hain.

---

### **2. Propagation.REQUIRES_NEW**
- **Definition**: Hamesha ek naya transaction start karta hai. Agar koi existing transaction hai, to usse suspend karta hai.
- **Behavior**:
  - Child method ka transaction parent transaction se independent hota hai.
  - Agar child method fail hota hai, to sirf child transaction rollback hota hai, parent unaffected rehta hai.
- **Use Case**: Jab aapko ek operation ko alag transaction mein rakhna ho, jaise audit logging jo hamesha commit hona chahiye.

**Scenario**:
- `CardPaymentService` payment transaction save karta hai, aur ek audit log bhi save karta hai.
- Audit log hamesha save hona chahiye, chahe payment fail ho.

**Code Example**:
```java
@Service
public class CardPaymentService implements PaymentService {
    private final PaymentTransactionRepository paymentTransactionRepository;
    private final AuditLogRepository auditLogRepository;

    @Autowired
    public CardPaymentService(PaymentTransactionRepository paymentTransactionRepository, AuditLogRepository auditLogRepository) {
        this.paymentTransactionRepository = paymentTransactionRepository;
        this.auditLogRepository = auditLogRepository;
    }

    @Transactional(propagation = Propagation.REQUIRED)
    public String processPayment(double amount) {
        logger.info("Processing payment of {}", amount);

        // Save payment transaction
        PaymentTransaction transaction = new PaymentTransaction("card", amount, "SUCCESS");
        paymentTransactionRepository.save(transaction);

        // Log audit
        logAudit("Payment attempted: " + amount);

        // Simulate failure
        if (amount > 500) {
            throw new RuntimeException("Amount too large");
        }

        return "Payment of " + amount + " processed";
    }

    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void logAudit(String message) {
        AuditLog auditLog = new AuditLog(message);
        auditLogRepository.save(auditLog);
    }
}
```

**AuditLog Entity**:
```java
@Entity
public class AuditLog {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    private String message;
    private LocalDateTime timestamp;

    public AuditLog() {}
    public AuditLog(String message) {
        this.message = message;
        this.timestamp = LocalDateTime.now();
    }
    // Getters and Setters
}
```

**Repository**:
```java
public interface AuditLogRepository extends JpaRepository<AuditLog, Long> {}
```

**Test**:
- Request: `curl -X POST "http://localhost:8080/pay/card?amount=600.0"`
  - Response: `500 Internal Server Error`, `Payment failed: Amount too large`
  - Database:
    - `payment_transaction` table: No entry (rollback due to failure in `processPayment`).
    - `audit_log` table: Entry present (`message="Payment attempted: 600.0"`).
- Request: `curl -X POST "http://localhost:8080/pay/card?amount=100.0"`
  - Response: `200 OK`, `Payment of 100.0 processed`
  - Database: Both transaction and audit log saved.

**Explanation**:
- `processPayment` ek transaction mein chalta hai (`REQUIRED`).
- `logAudit` ek naya transaction start karta hai (`REQUIRES_NEW`), jo `processPayment` ke transaction se independent hai.
- Agar `processPayment` fail hota hai, to payment transaction rollback hota hai, lekin audit log commit ho jata hai.

---

### **3. Propagation.NESTED**
- **Definition**: Ek nested transaction create karta hai within existing transaction. Agar koi transaction nahi hai, to naya transaction start karta hai.
- **Behavior**:
  - Nested transaction parent transaction ka part hota hai, lekin apna savepoint bana sakta hai.
  - Agar nested transaction fail hota hai, to sirf uska part rollback hota hai (savepoint tak), parent transaction continue kar sakta hai.
  - Database support zaroori hai (e.g., MySQL with InnoDB supports savepoints).
- **Use Case**: Jab aapko partial rollback chahiye, lekin parent transaction ko fail nahi karna.

**Scenario**:
- `CardPaymentService` payment transaction aur notification save karta hai.
- Notification failure parent transaction ko affect nahi karega.

**Code Example**:
```java
@Service
public class CardPaymentService implements PaymentService {
    private final PaymentTransactionRepository paymentTransactionRepository;
    private final NotificationRepository notificationRepository;

    @Autowired
    public CardPaymentService(PaymentTransactionRepository paymentTransactionRepository, NotificationRepository notificationRepository) {
        this.paymentTransactionRepository = paymentTransactionRepository;
        this.notificationRepository = notificationRepository;
    }

    @Transactional(propagation = Propagation.REQUIRED)
    public String processPayment(double amount) {
        logger.info("Processing payment of {}", amount);

        // Save payment transaction
        PaymentTransaction transaction = new PaymentTransaction("card", amount, "SUCCESS");
        paymentTransactionRepository.save(transaction);

        // Send notification
        try {
            sendNotification("Payment processed: " + amount);
        } catch (Exception ex) {
            logger.warn("Notification failed, but continuing: {}", ex.getMessage());
        }

        return "Payment of " + amount + " processed";
    }

    @Transactional(propagation = Propagation.NESTED)
    public void sendNotification(String message) {
        Notification notification = new Notification(message);
        notificationRepository.save(notification);

        // Simulate failure
        if (message.contains("600")) {
            throw new RuntimeException("Notification failed");
        }
    }
}
```

**Notification Entity**:
```java
@Entity
public class Notification {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    private String message;
    private LocalDateTime timestamp;

    public Notification() {}
    public Notification(String message) {
        this.message = message;
        this.timestamp = LocalDateTime.now();
    }
    // Getters and Setters
}
```

**Repository**:
```java
public interface NotificationRepository extends JpaRepository<Notification, Long> {}
```

**Test**:
- Request: `curl -X POST "http://localhost:8080/pay/card?amount=600.0"`
  - Response: `200 OK`, `Payment of 600.0 processed`
  - Database:
    - `payment_transaction` table: Entry present (`amount=600.0`, `status=SUCCESS`).
    - `notification` table: No entry (rollback due to failure in `sendNotification`).
- Request: `curl -X POST "http://localhost:8080/pay/card?amount=100.0"`
  - Response: `200 OK`, `Payment of 100.0 processed`
  - Database: Both transaction and notification saved.

**Explanation**:
- `processPayment` ek transaction mein chalta hai.
- `sendNotification` ek nested transaction mein chalta hai (savepoint ke saath).
- Agar `sendNotification` fail hota hai, to sirf notification rollback hota hai, payment transaction commit ho jata hai.

---

### **4. Propagation.MANDATORY**
- **Definition**: Method ke liye ek active transaction hona zaroori hai. Agar koi transaction nahi hai, to exception (`IllegalTransactionStateException`) throw hota hai.
- **Behavior**:
  - Naya transaction nahi banata.
  - Parent transaction ke bina method execute nahi hota.
- **Use Case**: Jab aapko ensure karna ho ki method sirf transactional context mein hi chale.

**Scenario**:
- `CardPaymentService` mein ek method balance update karta hai, jo sirf transactional context mein chalna chahiye.

**Code Example**:
```java
@Service
public class CardPaymentService implements PaymentService {
    private final PaymentTransactionRepository paymentTransactionRepository;
    private final BalanceRepository balanceRepository;

    @Autowired
    public CardPaymentService(PaymentTransactionRepository paymentTransactionRepository, BalanceRepository balanceRepository) {
        this.paymentTransactionRepository = paymentTransactionRepository;
        this.balanceRepository = balanceRepository;
    }

    @Transactional(propagation = Propagation.REQUIRED)
    public String processPayment(double amount) {
        logger.info("Processing payment of {}", amount);

        // Save payment transaction
        PaymentTransaction transaction = new PaymentTransaction("card", amount, "SUCCESS");
        paymentTransactionRepository.save(transaction);

        // Update balance
        updateBalance(amount);

        return "Payment of " + amount + " processed";
    }

    @Transactional(propagation = Propagation.MANDATORY)
    public void updateBalance(double amount) {
        Balance balance = balanceRepository.findById(1L).orElse(new Balance(1L, 1000.0));
        balance.setAmount(balance.getAmount() - amount);
        balanceRepository.save(balance);
    }
}
```

**Test**:
- Request: `curl -X POST "http://localhost:8080/pay/card?amount=100.0"`
  - Response: `200 OK`, `Payment of 100.0 processed`
  - Database: Transaction saved, balance updated.
- Direct call to `updateBalance` (non-transactional context):
  ```java
  @Test
  public void testMandatoryFailure() {
      assertThrows(IllegalTransactionStateException.class, () -> cardPaymentService.updateBalance(100.0));
  }
  ```
  - Result: `IllegalTransactionStateException` kyunki `updateBalance` ko transactional context chahiye.

**Explanation**:
- `processPayment` ek transaction start karta hai (`REQUIRED`).
- `updateBalance` usi transaction mein join karta hai (`MANDATORY`).
- Agar `updateBalance` direct call kiya jaye bina transaction ke, to exception throw hota hai.

---

### **5. Propagation.NEVER**
- **Definition**: Method ko non-transactional context mein execute karta hai. Agar koi active transaction hai, to exception (`IllegalTransactionStateException`) throw hota hai.
- **Behavior**:
  - Transaction ke bina hi chalta hai.
  - Transactional context mein call hone par fail karta hai.
- **Use Case**: Jab aapko ensure karna ho ki method kabhi bhi transaction ke andar na chale (e.g., performance-sensitive operations).

**Scenario**:
- `CardPaymentService` mein ek method payment summary generate karta hai jo non-transactional hona chahiye.

**Code Example**:
```java
@Service
public class CardPaymentService implements PaymentService {
    private final PaymentTransactionRepository paymentTransactionRepository;

    @Autowired
    public CardPaymentService(PaymentTransactionRepository paymentTransactionRepository) {
        this.paymentTransactionRepository = paymentTransactionRepository;
    }

    @Transactional(propagation = Propagation.REQUIRED)
    public String processPayment(double amount) {
        logger.info("Processing payment of {}", amount);

        // Save payment transaction
        PaymentTransaction transaction = new PaymentTransaction("card", amount, "SUCCESS");
        paymentTransactionRepository.save(transaction);

        // Try to generate summary
        try {
            generateSummary();
        } catch (IllegalTransactionStateException ex) {
            logger.warn("Summary generation failed: {}", ex.getMessage());
        }

        return "Payment of " + amount + " processed";
    }

    @Transactional(propagation = Propagation.NEVER)
    public String generateSummary() {
        long count = paymentTransactionRepository.count();
        return "Total transactions: " + count;
    }
}
```

**Test**:
- Request: `curl -X POST "http://localhost:8080/pay/card?amount=100.0"`
  - Response: `200 OK`, `Payment of 100.0 processed`
  - Database: Transaction saved.
  - Log: `Summary generation failed: Existing transaction found for NEVER propagation`.
- Direct call to `generateSummary`:
  ```java
  @Test
  public void testNever() {
      String summary = cardPaymentService.generateSummary();
      assertTrue(summary.startsWith("Total transactions:"));
  }
  ```
  - Result: Works fine kyunki `generateSummary` non-transactional context mein chalta hai.

**Explanation**:
- `processPayment` ek transaction mein chalta hai.
- `generateSummary` (`NEVER`) transaction ke andar call hone par exception throw karta hai.
- Non-transactional context mein `generateSummary` normally execute hota hai.

---

### **6. Propagation.NOT_SUPPORTED**
- **Definition**: Agar koi transaction chal raha hai, to usse suspend karta hai aur method non-transactionally execute hota hai. Agar koi transaction nahi hai, to normally execute hota hai.
- **Behavior**:
  - Transaction ko pause karta hai aur method ke execution ke baad resume karta hai.
- **Use Case**: Jab aapko koi operation non-transactional context mein run karna ho, lekin parent transaction ko preserve karna ho.

**Scenario**:
- `CardPaymentService` mein ek method external API call karta hai jo non-transactional hona chahiye.

**Code Example**:
```java
@Service
public class CardPaymentService implements PaymentService {
    private final PaymentTransactionRepository paymentTransactionRepository;
    private final RestTemplate restTemplate;
    private final String paymentApiUrl;

    @Autowired
    public CardPaymentService(PaymentTransactionRepository paymentTransactionRepository, RestTemplate restTemplate, @Qualifier("paymentApiUrl") String paymentApiUrl) {
        this.paymentTransactionRepository = paymentTransactionRepository;
        this.restTemplate = restTemplate;
        this.paymentApiUrl = paymentApiUrl;
    }

    @Transactional(propagation = Propagation.REQUIRED)
    public String processPayment(double amount) {
        logger.info("Processing payment of {}", amount);

        // Save payment transaction
        PaymentTransaction transaction = new PaymentTransaction("card", amount, "SUCCESS");
        paymentTransactionRepository.save(transaction);

        // Call external API non-transactionally
        String apiResponse = callExternalApi();

        return "Payment of " + amount + " processed, API response: " + apiResponse;
    }

    @Transactional(propagation = Propagation.NOT_SUPPORTED)
    public String callExternalApi() {
        return restTemplate.getForObject(paymentApiUrl, String.class);
    }
}
```

**Test**:
- Request: `curl -X POST "http://localhost:8080/pay/card?amount=100.0"`
  - Response: `200 OK`, `Payment of 100.0 processed, API response: [api_response]`
  - Database: Transaction saved.
- Direct call to `callExternalApi`:
  - Works fine kyunki no transaction required.

**Explanation**:
- `processPayment` ek transaction mein chalta hai.
- `callExternalApi` transaction ko suspend karta hai aur non-transactionally execute hota hai.
- Transaction resume hota hai `callExternalApi` ke complete hone ke baad.

---

### **7. Propagation.SUPPORTS**
- **Definition**: Agar koi transaction chal raha hai, to usme join karta hai; agar nahi hai, to non-transactionally execute hota hai.
- **Behavior**:
  - Flexible behavior—transaction ke saath ya bina transaction ke chal sakta hai.
- **Use Case**: Jab method transactional ya non-transactional context mein chal sakta ho, jaise read-only queries.

**Scenario**:
- `CardPaymentService` mein ek method payment history retrieve karta hai jo transactional ya non-transactional dono tarah se chal sakta hai.

**Code Example**:
```java
@Service
public class CardPaymentService implements PaymentService {
    private final PaymentTransactionRepository paymentTransactionRepository;

    @Autowired
    public CardPaymentService(PaymentTransactionRepository paymentTransactionRepository) {
        this.paymentTransactionRepository = paymentTransactionRepository;
    }

    @Transactional(propagation = Propagation.REQUIRED)
    public String processPayment(double amount) {
        logger.info("Processing payment of {}", amount);

        // Save payment transaction
        PaymentTransaction transaction = new PaymentTransaction("card", amount, "SUCCESS");
        paymentTransactionRepository.save(transaction);

        // Get history
        String history = getPaymentHistory();

        return "Payment of " + amount + " processed, History: " + history;
    }

    @Transactional(propagation = Propagation.SUPPORTS, readOnly = true)
    public String getPaymentHistory() {
        List<PaymentTransaction> transactions = paymentTransactionRepository.findAll();
        return "Total transactions: " + transactions.size();
    }
}
```

**Test**:
- Request: `curl -X POST "http://localhost:8080/pay/card?amount=100.0"`
  - Response: `200 OK`, `Payment of 100.0 processed, History: Total transactions: 1`
  - Database: Transaction saved.
- Direct call to `getPaymentHistory`:
  - Works non-transactionally, returns history.

**Explanation**:
- `processPayment` ek transaction mein chalta hai.
- `getPaymentHistory` (`SUPPORTS`) usi transaction mein join karta hai.
- Agar `getPaymentHistory` direct call kiya jaye, to non-transactionally execute hota hai.

---

### **Configuration for All Scenarios**
Ensure `application.properties`:
```properties
spring.datasource.url=jdbc:mysql://localhost:3306/payment_db
spring.datasource.username=root
spring.datasource.password=password
spring.jpa.hibernate.ddl-auto=update
paymentApiUrl=https://api.payment.com
logging.level.com.example=DEBUG
logging.level.org.springframework.transaction=DEBUG
```

### **Key Notes**
- **Atomicity**: `REQUIRED` aur `NESTED` atomicity ensure karte hain, lekin alag-alag tarike se.
- **Independence**: `REQUIRES_NEW` independent transactions ke liye useful hai.
- **Strictness**: `MANDATORY` aur `NEVER` strict rules enforce karte hain.
- **Flexibility**: `SUPPORTS` aur `NOT_SUPPORTED` flexible scenarios ke liye hain.
- **Testing**: Har propagation type ke liye test cases likhein to verify commit aur rollback behavior.

Agar aapko kisi specific propagation type ke liye aur detailed example ya test case chahiye, ya koi specific scenario ke saath clarification chahiye, to batayein! Main aapke `PaymentController` aur `CardPaymentService` ke context mein aur targeted code provide kar sakta hu.