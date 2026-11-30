## Template Method Design Pattern: Hindi mein Samjh

Template Method ek **behavioral design pattern** hai jo object-oriented programming mein use hota hai. Is pattern ka maqsad ek algorithm ka basic structure ya "skeleton" define karna hai base class mein, lekin kuch steps ko subclasses ke liye chhod dena hai. Yeh code reuse ko promote karta hai aur ensure karta hai ki algorithm ka overall flow consistent rahe, lekin specific steps ko customize kiya ja sake.

Is tutorial mein hum:
- Template Method pattern kya hai, hindi mein samjhenge.
- Kab aur kyun use karna chahiye.
- Yeh kaise kaam karta hai (simple explanation aur UML ke saath).
- Pros aur cons.
- Ek real-world example Spring Boot banking application ke saath.

Aakhir mein, aapke paas ek complete, runnable Spring Boot application hoga jo banking transactions (jaise deposit, withdrawal, transfer) ko Template Method pattern ke saath implement karega.

---

### Template Method Pattern Kya Hai?

Template Method pattern ek **Gang of Four (GoF)** behavioral pattern hai. Yeh ek aisa pattern hai jo ek algorithm ke steps ko define karta hai jisme kuch steps fixed hote hain aur kuch steps subclasses mein change ho sakte hain.

- **Core Idea**: Base class mein ek "template method" hota hai jo algorithm ke steps ko define karta hai. Kuch steps base class mein implement hote hain (jo fixed hote hain), aur kuch abstract ya hook methods hote hain jo subclasses implement karte hain.
- **Key Components**:
  - **Abstract Class (ya Interface)**: Template method aur abstract steps define karta hai.
  - **Concrete Subclasses**: Abstract steps ko implement karke specific behavior dete hain.
- **Hook Methods**: Optional methods jo base class mein default implementation ke saath hote hain, lekin subclasses override kar sakte hain.

Yeh pattern Spring Boot jaise frameworks mein common hai, jahan base classes reusable workflows dete hain (jaise JDBC templates ya REST controllers).

---

### Kab aur Kyun Use Karen?

#### Kab Use Karen:
- Jab ek algorithm ke steps fixed hon lekin kuch steps context ke hisaab se vary karen (jaise banking mein alag-alag transaction types).
- Code duplication se bachne ke liye jab common logic ko ek jagah rakhna ho.
- Frameworks mein jab aap extensible hooks dena chahte hain (jaise Spring ka `AbstractController` ya Java ka `HttpServlet`).
- Scenarios jaise data processing pipelines, game AI, ya report generation.

#### Kyun Use Karen?
- **Code Reuse**: Common logic ek hi jagah (base class) mein hota hai.
- **Extensibility**: Naye subclasses add karke naye variations asaan se bana sakte hain.
- **Control**: Base class algorithm ka flow control karta hai (Hollywood Principle: "Don't call us, we'll call you").
- **Maintainability**: Algorithm ke structure mein changes ek hi jagah karne padte hain.

**Avoid Karen**: Agar algorithm ke steps har implementation mein bohot alag hain, toh Strategy pattern better ho sakta hai.

---

### Yeh Kaise Kaam Karta Hai?

#### Step-by-Step Samjh:
1. Ek abstract class banayein jisme:
   - Ek **template method** ho (usually final, taaki override na ho) jo steps ko call kare.
   - **Abstract methods** jo subclasses implement karenge.
   - **Concrete methods** jo fixed logic ke liye hote hain.
   - **Hook methods** jo optional hote hain aur default empty hote hain.
2. Subclasses abstract class ko extend karke abstract methods implement karti hain.
3. Client template method ko subclass instance par call karta hai, jo pura algorithm execute karta hai.

#### UML Diagram (Text Representation):
```
+---------------------+
|  AbstractClass      |
+---------------------+
| - abstractStep1()   |
| - abstractStep2()   |
| + templateMethod()  |  // step1(), commonStep(), step2(), hook() ko call karta hai
| + commonStep()      |  // Fixed implementation
| + hook()            |  // Optional, default empty
+---------------------+
          ^
          |
          | (extends)
          |
+---------------------+
|  ConcreteClassA     |
+---------------------+
| - abstractStep1()   |  // Specific impl
| - abstractStep2()   |  // Specific impl
| - hook()            |  // Optional override
+---------------------+
```

Template method ka example:
```java
public final void templateMethod() {
    abstractStep1();
    commonStep();
    abstractStep2();
    hook();
}
```

---

### Pros aur Cons

#### Pros:
- Code reuse aur duplication ko kam karta hai.
- Algorithm ka structure consistent rakhta hai.
- Naye subclasses add karke asaan se extend kar sakte hain.
- Open-Closed Principle follow karta hai (extension ke liye open, modification ke liye closed).

#### Cons:
- Subclasses base class se tightly coupled hote hain.
- Agar steps zyada hain toh bohot saare chhote methods ban sakte hain.
- Agar algorithm ka order change karna ho toh base class modify karni padti hai.
- Base class mein changes se "fragile base class" problem ho sakta hai.

---

### Real-World Example: Spring Boot Banking Application

Ab hum ek banking application banayenge jo Template Method pattern ka use karega. Scenario: Hum alag-alag transactions (Deposit, Withdrawal, Transfer) process karenge. Har transaction ek common workflow follow karega:
1. Transaction validate karen (jaise balance ya accounts check karen).
2. Core action execute karen (har type ke liye alag).
3. Transaction log karen.
4. Notification bhejen (hook, optional override).

Hum banayenge:
- Ek abstract `TransactionProcessor` class jisme template method `process()` hoga.
- Concrete subclasses: `DepositProcessor`, `WithdrawalProcessor`, `TransferProcessor`.
- Ek REST controller transactions trigger karne ke liye.
- Ek simple in-memory account service demo ke liye.

---

### Code Implementation (English Code, Hindi Explanation)

#### 1. Main Application Class
```java
package com.example.banking;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class BankingApplication {
    public static void main(String[] args) {
        SpringApplication.run(BankingApplication.class, args);
    }
}
```
**Samjh**: Yeh main class hai jo Spring Boot application ko start karta hai. Isme koi logic nahi hai, bas app ko initialize karta hai.

#### 2. Model: TransactionRequest
```java
package com.example.banking.model;

import lombok.Data;

@Data
public class TransactionRequest {
    private String accountId;
    private double amount;
    private String toAccountId; // For transfers
    private String type; // "DEPOSIT", "WITHDRAWAL", "TRANSFER"
}
```
**Samjh**: Yeh model class hai jo transaction ka data hold karta hai, jaise account ID, amount, aur type (deposit, withdrawal, ya transfer). Lombok ka `@Data` getters-setters generate karta hai.

#### 3. Service: AccountService (Simple In-Memory)
```java
package com.example.banking.service;

import org.springframework.stereotype.Service;

import java.util.HashMap;
import java.util.Map;

@Service
public class AccountService {
    private final Map<String, Double> accounts = new HashMap<>();

    public AccountService() {
        // Sample data
        accounts.put("ACC001", 1000.0);
        accounts.put("ACC002", 500.0);
    }

    public double getBalance(String accountId) {
        return accounts.getOrDefault(accountId, 0.0);
    }

    public void updateBalance(String accountId, double delta) {
        accounts.put(accountId, getBalance(accountId) + delta);
    }
}
```
**Samjh**: Yeh ek simple service hai jo accounts ka balance manage karta hai. Humne in-memory HashMap use kiya hai testing ke liye, lekin real-world mein database hoga. Isme balance check aur update karne ke methods hain.

#### 4. Abstract Service: TransactionProcessor (Template Method)
```java
package com.example.banking.service;

import com.example.banking.model.TransactionRequest;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;

public abstract class TransactionProcessor {
    private static final Logger logger = LoggerFactory.getLogger(TransactionProcessor.class);

    @Autowired
    protected AccountService accountService; // Injected for balance operations

    // Template Method (final to prevent override)
    public final String process(TransactionRequest request) {
        try {
            validate(request);      // Step 1: Validation (abstract)
            execute(request);       // Step 2: Core execution (abstract)
            logTransaction(request); // Step 3: Logging (concrete)
            notifyUser(request);    // Step 4: Notification (hook, optional)
            return "Transaction processed successfully.";
        } catch (Exception e) {
            logger.error("Transaction failed: {}", e.getMessage());
            return "Transaction failed: " + e.getMessage();
        }
    }

    // Abstract methods (must be implemented by subclasses)
    protected abstract void validate(TransactionRequest request) throws Exception;
    protected abstract void execute(TransactionRequest request) throws Exception;

    // Concrete method (invariant)
    private void logTransaction(TransactionRequest request) {
        logger.info("Logged transaction for account {}: Type={}, Amount={}",
                request.getAccountId(), request.getType(), request.getAmount());
    }

    // Hook method (optional override)
    protected void notifyUser(TransactionRequest request) {
        // Default: Do nothing. Subclasses can override for email/SMS.
        logger.info("Default notification: Transaction completed for {}", request.getAccountId());
    }
}
```
**Samjh**: Yeh abstract class hai jisme template method `process()` define kiya gaya hai. Yeh method 4 steps follow karta hai:
1. `validate()`: Subclass mein implement hoga (jaise balance check).
2. `execute()`: Subclass mein core logic hoga (jaise deposit ya withdrawal).
3. `logTransaction()`: Fixed step jo har transaction ko log karta hai.
4. `notifyUser()`: Hook method jo optional hai, subclasses override kar sakte hain (jaise email/SMS bhejne ke liye).

`@Autowired` se `AccountService` inject hota hai taaki balance operations ho sakein.

#### 5. Concrete Subclass: DepositProcessor
```java
package com.example.banking.service;

import com.example.banking.model.TransactionRequest;
import org.springframework.stereotype.Service;

@Service("DEPOSIT")
public class DepositProcessor extends TransactionProcessor {

    @Override
    protected void validate(TransactionRequest request) throws Exception {
        if (request.getAmount() <= 0) {
            throw new Exception("Deposit amount must be positive.");
        }
    }

    @Override
    protected void execute(TransactionRequest request) {
        accountService.updateBalance(request.getAccountId(), request.getAmount());
    }

    // Override hook for custom notification
    @Override
    protected void notifyUser(TransactionRequest request) {
        // Simulate sending email
        System.out.println("Email sent: Deposit of " + request.getAmount() + " to " + request.getAccountId());
    }
}
```
**Samjh**: Yeh deposit transaction ke liye specific implementation hai. `validate()` check karta hai ki amount positive hai. `execute()` balance mein amount add karta hai. `notifyUser()` ek email notification simulate karta hai.

#### 6. Concrete Subclass: WithdrawalProcessor
```java
package com.example.banking.service;

import com.example.banking.model.TransactionRequest;
import org.springframework.stereotype.Service;

@Service("WITHDRAWAL")
public class WithdrawalProcessor extends TransactionProcessor {

    @Override
    protected void validate(TransactionRequest request) throws Exception {
        if (request.getAmount() <= 0) {
            throw new Exception("Withdrawal amount must be positive.");
        }
        if (accountService.getBalance(request.getAccountId()) < request.getAmount()) {
            throw new Exception("Insufficient balance.");
        }
    }

    @Override
    protected void execute(TransactionRequest request) {
        accountService.updateBalance(request.getAccountId(), -request.getAmount());
    }
}
```
**Samjh**: Yeh withdrawal ke liye hai. `validate()` check karta hai ki amount positive hai aur sufficient balance hai. `execute()` balance se amount subtract karta hai. Notification default rehne diya gaya hai.

#### 7. Concrete Subclass: TransferProcessor
```java
package com.example.banking.service;

import com.example.banking.model.TransactionRequest;
import org.springframework.stereotype.Service;

@Service("TRANSFER")
public class TransferProcessor extends TransactionProcessor {

    @Override
    protected void validate(TransactionRequest request) throws Exception {
        if (request.getAmount() <= 0) {
            throw new Exception("Transfer amount must be positive.");
        }
        if (accountService.getBalance(request.getAccountId()) < request.getAmount()) {
            throw new Exception("Insufficient balance for transfer.");
        }
        if (request.getToAccountId() == null || request.getToAccountId().isEmpty()) {
            throw new Exception("Target account required for transfer.");
        }
    }

    @Override
    protected void execute(TransactionRequest request) {
        accountService.updateBalance(request.getAccountId(), -request.getAmount());
        accountService.updateBalance(request.getToAccountId(), request.getAmount());
    }

    // Override hook
    @Override
    protected void notifyUser(TransactionRequest request) {
        System.out.println("SMS sent: Transfer of " + request.getAmount() + " from " + request.getAccountId() + " to " + request.getToAccountId());
    }
}
```
**Samjh**: Yeh transfer ke liye hai. `validate()` check karta hai ki amount positive hai, sufficient balance hai, aur target account diya gaya hai. `execute()` ek account se amount subtract karta hai aur doosre mein add karta hai. `notifyUser()` SMS notification simulate karta hai.

#### 8. Controller: TransactionController
```java
package com.example.banking.controller;

import com.example.banking.model.TransactionRequest;
import com.example.banking.service.TransactionProcessor;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
public class TransactionController {

    private final Map<String, TransactionProcessor> processors;

    @Autowired
    public TransactionController(@Qualifier("DEPOSIT") TransactionProcessor depositProcessor,
                                 @Qualifier("WITHDRAWAL") TransactionProcessor withdrawalProcessor,
                                 @Qualifier("TRANSFER") TransactionProcessor transferProcessor) {
        this.processors = Map.of(
                "DEPOSIT", depositProcessor,
                "WITHDRAWAL", withdrawalProcessor,
                "TRANSFER", transferProcessor
        );
    }

    @PostMapping("/transactions")
    public ResponseEntity<String> processTransaction(@RequestBody TransactionRequest request) {
        TransactionProcessor processor = processors.get(request.getType());
        if (processor == null) {
            return ResponseEntity.badRequest().body("Invalid transaction type.");
        }
        String result = processor.process(request);
        return ResponseEntity.ok(result);
    }
}
```
**Samjh**: Yeh REST controller hai jo client requests handle karta hai. Yeh `TransactionRequest` ke `type` field ke basis par correct processor (deposit, withdrawal, ya transfer) ko call karta hai. `@Qualifier` se specific beans inject kiye gaye hain.

---

### Application Chalana

1. **Dependencies** (`pom.xml`):
   ```xml
   <dependencies>
       <dependency>
           <groupId>org.springframework.boot</groupId>
           <artifactId>spring-boot-starter-web</artifactId>
       </dependency>
       <dependency>
           <groupId>org.projectlombok</groupId>
           <artifactId>lombok</artifactId>
           <optional>true</optional>
       </dependency>
   </dependencies>
   ```
   **Samjh**: Yeh dependencies Spring Boot Web aur Lombok ke liye hain. Lombok boilerplate code (getters/setters) kam karta hai.

2. `BankingApplication` ko run karen (`mvn spring-boot:run`).
3. POST request bhejen `http://localhost:8080/transactions` par, JSON ke saath:
   ```json
   {
       "accountId": "ACC001",
       "amount": 200.0,
       "type": "DEPOSIT"
   }
   ```
   Ya transfer ke liye:
   ```json
   {
       "accountId": "ACC001",
       "amount": 100.0,
       "toAccountId": "ACC002",
       "type": "TRANSFER"
   }
   ```
   **Samjh**: Yeh API calls transactions trigger karengi. Response mein success ya failure message milega.

---

### Pattern Kaise Apply Hua?

- `process()` template method hai jo flow control karta hai.
- `validate()` aur `execute()` abstract steps hain jo har transaction type ke liye alag hain.
- `logTransaction()` fixed step hai jo har transaction ke liye same hai.
- `notifyUser()` hook hai, jisko kuch subclasses override karte hain.
- Spring Boot integration: Processors beans hain aur qualifiers ke through inject hote hain, jo system ko extensible banata hai.

---

### Extensions
- Database integration (JPA) add kar sakte hain accounts/transactions ke liye.
- Real notifications (Spring Email ya SMS APIs) integrate kar sakte hain.
- Concurrency handle karne ke liye balance updates synchronize kar sakte hain.

Yeh tutorial Template Method pattern ko puri tarah samjha deta hai. Agar koi issue ho ya aur koi feature (jaise tests, security) chahiye, toh batayein!
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

