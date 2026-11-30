# Full Tutorial on the Template Method Design Pattern

The Template Method design pattern is a fundamental behavioral pattern in object-oriented programming. It allows you to define the outline or "skeleton" of an algorithm in a base class (often abstract) while deferring some steps to subclasses. This promotes code reuse by ensuring the overall structure remains consistent, but specific behaviors can be customized without altering the algorithm's flow.

In this tutorial, I'll cover:
- What the Template Method pattern is.
- When and why to use it.
- How it works (with a simple explanation and UML).
- Pros and cons.
- A real-world example implemented in a Spring Boot banking application.

By the end, you'll have a complete, runnable Spring Boot example demonstrating the pattern in a banking context, such as processing different types of transactions (e.g., deposit, withdrawal, transfer).

## What is the Template Method Pattern?

The Template Method pattern falls under the **Gang of Four (GoF)** behavioral design patterns. It solves the problem of having a common algorithm with varying steps across different implementations.

- **Core Idea**: A "template method" in the superclass defines the sequence of steps for an operation. Some steps are implemented in the superclass (invariant parts), while others are abstract or hook methods that subclasses must or can override (variant parts).
- **Key Components**:
  - **Abstract Class (or Interface with default methods)**: Defines the template method and abstract primitive operations (steps).
  - **Concrete Subclasses**: Implement the abstract steps to provide specific behavior.
- **Hook Methods**: Optional methods in the superclass that subclasses can override for additional customization (e.g., pre- or post-processing).

This pattern is commonly used in frameworks like Spring Boot, where base classes provide reusable workflows (e.g., in JDBC templates or REST controllers).

## When and Why to Use It?

### When to Use:
- When you have an algorithm with fixed steps but some steps vary based on context (e.g., different transaction types in a banking system).
- To avoid code duplication in subclasses while enforcing a consistent process.
- In frameworks or libraries where you want to provide extensible hooks for users (e.g., Spring's `AbstractController` or Java's `HttpServlet` with `doGet()`/`doPost()` as hooks).
- For scenarios like data processing pipelines, game AI behaviors, or report generation.

### Why Use It?
- **Code Reuse**: Common logic is centralized in the superclass.
- **Extensibility**: Easy to add new variations by subclassing without touching the core algorithm.
- **Control Inversion**: The superclass controls the flow, adhering to the Hollywood Principle ("Don't call us, we'll call you").
- **Maintainability**: Changes to the algorithm's structure only need to happen in one place.

Avoid it if the algorithm varies too much between implementations, as it might lead to a bloated superclass (consider Strategy pattern instead).

## How It Works

### Step-by-Step Explanation:
1. Define an abstract class with:
   - A **template method** (usually final to prevent overriding) that calls the steps in order.
   - **Abstract methods** for steps that must be implemented by subclasses.
   - **Concrete methods** for invariant steps.
   - **Hook methods** (optional, with default empty implementations) for optional overrides.
2. Subclasses extend the abstract class and implement the abstract methods.
3. Clients call the template method on a subclass instance, which executes the full algorithm.

### UML Diagram (Text Representation):
```
+---------------------+
|  AbstractClass      |
+---------------------+
| - abstractStep1()   |
| - abstractStep2()   |
| + templateMethod()  |  // Calls step1(), commonStep(), step2(), hook()
| + commonStep()      |  // Concrete implementation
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

In the diagram:
- `templateMethod()` might look like:
  ```java
  public final void templateMethod() {
      abstractStep1();
      commonStep();
      abstractStep2();
      hook();
  }
  ```

## Pros and Cons

### Pros:
- Promotes reuse and reduces duplication.
- Enforces a consistent algorithm structure.
- Easy to extend with new subclasses.
- Supports the Open-Closed Principle (open for extension, closed for modification).

### Cons:
- Subclasses are tightly coupled to the superclass.
- Can lead to many small methods if the algorithm has too many steps.
- Limited flexibility if the algorithm's order needs to change (requires modifying the superclass).
- Potential for the "fragile base class" problem if the superclass changes.

## Real-World Example: Spring Boot Banking Application

Let's apply the Template Method pattern to a simple Spring Boot banking application. The scenario: We need to process different types of bank transactions (Deposit, Withdrawal, Transfer). Each transaction follows a common workflow:
1. Validate the transaction (e.g., check balance or accounts).
2. Execute the core action (varies by type).
3. Log the transaction.
4. Send a notification (hook, optional override).

We'll create:
- An abstract `TransactionProcessor` class with the template method `process()`.
- Concrete subclasses: `DepositProcessor`, `WithdrawalProcessor`, `TransferProcessor`.
- A Spring Boot REST controller to trigger transactions.
- A simple in-memory account service for demonstration.

This example is production-like: uses dependency injection, logging, and error handling.

### Project Setup
1. Create a new Spring Boot project (e.g., via Spring Initializer) with dependencies: Web, Lombok (optional for boilerplate reduction).
2. Use Java 17+ and Spring Boot 3.x.
3. Directory structure:
   ```
   src/main/java/com/example/banking/
   ├── BankingApplication.java
   ├── controller/TransactionController.java
   ├── service/AccountService.java
   ├── service/TransactionProcessor.java (abstract)
   ├── service/DepositProcessor.java
   ├── service/WithdrawalProcessor.java
   ├── service/TransferProcessor.java
   └── model/TransactionRequest.java
   ```

### Code Implementation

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

### Running the Application
1. Add dependencies to `pom.xml` (if not using Initializer):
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
2. Run `BankingApplication`.
3. Test with POST to `http://localhost:8080/transactions` using JSON:
   ```json
   {
       "accountId": "ACC001",
       "amount": 200.0,
       "type": "DEPOSIT"
   }
   ```
   Or for transfer:
   ```json
   {
       "accountId": "ACC001",
       "amount": 100.0,
       "toAccountId": "ACC002",
       "type": "TRANSFER"
   }
   ```

### How the Pattern is Applied
- `process()` is the template method controlling the flow.
- `validate()` and `execute()` are abstract steps customized per transaction type.
- `logTransaction()` is a concrete invariant step.
- `notifyUser()` is a hook, overridden in some subclasses.
- Spring Boot integration: Processors are beans, injected via qualifiers. This makes it extensible—add new processors without changing the controller.

### Extensions
- Add database persistence (e.g., JPA for accounts/transactions).
- Integrate real notifications (e.g., Spring Email).
- Handle concurrency (e.g., synchronize balance updates).

This tutorial provides a complete, hands-on understanding. If you run into issues or need expansions (e.g., tests, security), let me know!
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

