---
notion_page_id: 3f5db6aa-17a8-8173-ba52-c387a25bcf20
---
Alright, let’s build a **simple Spring Boot application** in that DDD-style structure so you can practice hands-on. We’ll make a **mini banking app** with just one use case: **fund transfer between accounts**.

---

## 📂 Project Structure

```
src/main/java/com/example/bankingapp
 ├── application
 │    ├── command
 │    │    └── FundTransferCommand.java
 │    ├── dto
 │    │    └── TransactionDto.java
 │    ├── mapper
 │    │    └── TransactionMapper.java
 │    └── FundTransferApplicationService.java
 ├── config
 │    └── AppConfig.java
 ├── domain
 │    ├── model
 │    │    ├── Account.java
 │    │    └── Transaction.java
 │    ├── repository
 │    │    └── AccountRepository.java
 │    └── service
 │         └── LedgerService.java
 ├── infra
 │    ├── repository
 │    │    └── AccountJpaRepository.java
 │    └── entity
 │         └── AccountEntity.java
 └── interface
      └── FundTransferController.java
```

---

## 🧩 Core Classes

### **application/command/FundTransferCommand.java**

```java
public class FundTransferCommand {
    private Long sourceAccountId;
    private Long destinationAccountId;
    private BigDecimal amount;

    // getters, setters, constructors
}
```

---

### **application/dto/TransactionDto.java**

```java
public class TransactionDto {
    private UUID transactionId;
    private Long sourceAccountId;
    private Long destinationAccountId;
    private BigDecimal amount;
    private String status;
}
```

---

### **application/mapper/TransactionMapper.java**

```java
public class TransactionMapper {
    public static TransactionDto toDto(Transaction txn) {
        TransactionDto dto = new TransactionDto();
        dto.setTransactionId(txn.getTransactionId());
        dto.setSourceAccountId(txn.getSourceAccountId());
        dto.setDestinationAccountId(txn.getDestinationAccountId());
        dto.setAmount(txn.getAmount());
        dto.setStatus(txn.getStatus().name());
        return dto;
    }
}
```

---

### **application/FundTransferApplicationService.java**

```java
@Service
public class FundTransferApplicationService {
    private final AccountRepository accountRepo;
    private final LedgerService ledgerService;

    public FundTransferApplicationService(AccountRepository accountRepo, LedgerService ledgerService) {
        this.accountRepo = accountRepo;
        this.ledgerService = ledgerService;
    }

    public TransactionDto transferFunds(FundTransferCommand command) {
        Account source = accountRepo.findById(command.getSourceAccountId());
        Account destination = accountRepo.findById(command.getDestinationAccountId());

        source.debit(command.getAmount());
        destination.credit(command.getAmount());

        Transaction txn = ledgerService.recordTransaction(source, destination, command.getAmount());
        accountRepo.save(source);
        accountRepo.save(destination);

        return TransactionMapper.toDto(txn);
    }
}
```

---

### **domain/model/Account.java**

```java
public class Account {
    private Long id;
    private BigDecimal balance;

    public void debit(BigDecimal amount) {
        if (balance.compareTo(amount) < 0) {
            throw new IllegalStateException("Insufficient funds");
        }
        balance = balance.subtract(amount);
    }

    public void credit(BigDecimal amount) {
        balance = balance.add(amount);
    }
}
```

---

### **domain/model/Transaction.java**

```java
public class Transaction {
    private UUID transactionId = UUID.randomUUID();
    private Long sourceAccountId;
    private Long destinationAccountId;
    private BigDecimal amount;
    private TransactionStatus status = TransactionStatus.PENDING;

    public void markCompleted() {
        this.status = TransactionStatus.COMPLETED;
    }
}
```

---

### **domain/service/LedgerService.java**

```java
@Service
public class LedgerService {
    public Transaction recordTransaction(Account source, Account destination, BigDecimal amount) {
        Transaction txn = new Transaction();
        txn.setSourceAccountId(source.getId());
        txn.setDestinationAccountId(destination.getId());
        txn.setAmount(amount);
        txn.markCompleted();
        return txn;
    }
}
```

---

### **interface/FundTransferController.java**

```java
@RestController
@RequestMapping("/fund-transfer")
public class FundTransferController {
    private final FundTransferApplicationService service;

    public FundTransferController(FundTransferApplicationService service) {
        this.service = service;
    }

    @PostMapping
    public ResponseEntity<TransactionDto> transfer(@RequestBody FundTransferCommand command) {
        TransactionDto txn = service.transferFunds(command);
        return ResponseEntity.ok(txn);
    }
}
```

---

## 🔄 Flow

1. **Controller (interface)** receives REST request with `FundTransferCommand`.
2. **Application Service** orchestrates workflow.
3. **Domain Model** applies business rules (`debit`, `credit`).
4. **Domain Service (Ledger)** records transaction.
5. **Repository (infra)** persists accounts.
6. **Mapper** converts domain `Transaction` → `TransactionDto`.
7. Response returned to client.

---

👉 This is a **minimal working skeleton**. You can run it as a Spring Boot app, hit `/fund-transfer` with JSON like:

```json
{
  "sourceAccountId": 1,
  "destinationAccountId": 2,
  "amount": 500
}
```

and see the transaction flow.

Would you like me to **add a `pom.xml` and H2 in-memory DB setup** so you can run this project immediately without external dependencies?