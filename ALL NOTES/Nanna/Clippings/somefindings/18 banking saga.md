---
notion_page_id: 3f5db6aa-17a8-8164-bb10-fd34942ec3b1
---
In a **banking system**, the Saga pattern is especially relevant because transactions often span multiple independent services — and you can’t afford inconsistencies like “money deducted but loan not approved.” Let’s walk through a realistic example.

---

## 🏦 Scenario: Loan Application

Suppose a customer applies for a loan. The process touches multiple services:

1. **Customer Service** → validates customer details.
2. **Credit Service** → checks credit score.
3. **Payment Service** → reserves collateral or deducts processing fee.
4. **Loan Service** → creates the loan record.

If any step fails, earlier steps must be **compensated**.

---

## ⚙️ Saga Flow in Banking

- **Step 1:** Customer validated → event published.
- **Step 2:** Credit score checked → event published.
- **Step 3:** Payment reserved → event published.
- **Step 4:** Loan created → final confirmation.
- **Failure Case:** If Loan creation fails, Payment Service refunds money, Credit Service releases hold, Customer Service marks application as cancelled.

---

## 📄 Example Code Snippets

### Customer Service

```java
@Service
public class CustomerService {

    @Transactional
    public void validateCustomer(Long customerId) {
        Customer c = repo.findById(customerId).orElseThrow();
        if (!c.isActive()) throw new RuntimeException("Inactive customer");
        eventPublisher.publish(new CustomerValidatedEvent(customerId));
    }

    // Compensation
    public void markApplicationCancelled(Long customerId) {
        Application app = appRepo.findByCustomerId(customerId);
        app.setStatus("CANCELLED");
        appRepo.save(app);
    }
}
```

---

### Credit Service

```java
@Service
public class CreditService {

    @Transactional
    public void checkCredit(Long customerId) {
        int score = creditRepo.findScore(customerId);
        if (score < 600) throw new RuntimeException("Low credit score");
        eventPublisher.publish(new CreditApprovedEvent(customerId));
    }

    // Compensation
    public void releaseHold(Long customerId) {
        creditRepo.releaseHold(customerId);
    }
}
```

---

### Payment Service

```java
@Service
public class PaymentService {

    @Transactional
    public void reserveFunds(Long customerId, Double amount) {
        Account acc = accountRepo.findByCustomerId(customerId);
        acc.setBalance(acc.getBalance() - amount);
        accountRepo.save(acc);
        eventPublisher.publish(new FundsReservedEvent(customerId, amount));
    }

    // Compensation
    public void refundFunds(Long customerId, Double amount) {
        Account acc = accountRepo.findByCustomerId(customerId);
        acc.setBalance(acc.getBalance() + amount);
        accountRepo.save(acc);
    }
}
```

---

### Loan Service

```java
@Service
public class LoanService {

    @Transactional
    public void createLoan(Long customerId, Double amount) {
        Loan loan = new Loan(customerId, amount, "APPROVED");
        loanRepo.save(loan);
        eventPublisher.publish(new LoanCreatedEvent(loan.getId(), customerId));
    }

    // Compensation
    public void cancelLoan(Long loanId) {
        Loan loan = loanRepo.findById(loanId).orElseThrow();
        loan.setStatus("CANCELLED");
        loanRepo.save(loan);
    }
}
```

---

## 📊 Saga Sequence in Banking

```mermaid
sequenceDiagram
    participant CustomerService
    participant CreditService
    participant PaymentService
    participant LoanService

    CustomerService->>CreditService: CustomerValidatedEvent
    CreditService->>PaymentService: CreditApprovedEvent
    PaymentService->>LoanService: FundsReservedEvent
    LoanService-->>CustomerService: LoanCreatedEvent

    Note over LoanService,PaymentService: If Loan fails → Compensation triggered
    LoanService->>PaymentService: Refund funds
    PaymentService->>CreditService: Release hold
    CreditService->>CustomerService: Cancel application
```

---

## 🧠 Key Insight

- In banking, **atomicity across services** is critical.
- 2PC is too heavy and fragile for distributed microservices.
- **Saga pattern** ensures each service commits locally, and compensations handle failures.
- This keeps the system consistent without global locks.

---

👉 Would you like me to now show a **side‑by‑side comparison of 2PC vs Saga in banking** (with diagrams) so you can see why Saga is the preferred approach in modern financial systems?