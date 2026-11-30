Nice—that means your **event flow is alive now** 🔥  
You’ve officially crossed the hardest part.

Now let’s extend the saga.

---

# 🚀 Next Step: **Payment Service**

---

# 🎯 Responsibility

```text
Consume → transfer.risk.approved
Process → debit money
Produce → transfer.payment.completed OR transfer.payment.failed
```

---

# 🧱 Step 1: Create Service

In IntelliJ:

```text
New → Module → Spring Initializr
```

### Dependencies:

- Spring Web
    
- Spring Kafka
    
- Lombok
    
- (Optional) Spring Data JPA
    

---

# ⚙️ Step 2: application.yml

```yaml
spring:
  kafka:
    bootstrap-servers: localhost:9093

    consumer:
      group-id: payment-service
      auto-offset-reset: earliest
      key-deserializer: org.apache.kafka.common.serialization.StringDeserializer
      value-deserializer: org.apache.kafka.common.serialization.StringDeserializer

    producer:
      key-serializer: org.apache.kafka.common.serialization.StringSerializer
      value-serializer: org.apache.kafka.common.serialization.StringSerializer
```

---

# 🧾 Step 3: Payment Logic

```java
package com.bank.payment.service;

import com.bank.common.event.TransferEvent;
import org.springframework.stereotype.Service;

@Service
public class PaymentService {

    public boolean debit(TransferEvent event) {

        // simulate failure
        if (event.amount().intValue() > 5000) {
            return false;
        }

        return true;
    }
}
```

---

# 🔥 Step 4: Consumer + Producer

```java
package com.bank.payment.consumer;

import com.bank.common.config.KafkaTopics;
import com.bank.common.event.EventType;
import com.bank.common.event.TransferEvent;
import com.bank.common.util.JsonUtil;
import com.bank.payment.service.PaymentService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.stereotype.Component;

@Slf4j
@Component
@RequiredArgsConstructor
public class PaymentConsumer {

    private final PaymentService paymentService;
    private final KafkaTemplate<String, String> kafkaTemplate;

    @KafkaListener(topics = "transfer.risk.approved", groupId = "payment-service")
    public void consume(String message) {

        TransferEvent event = JsonUtil.fromJson(message, TransferEvent.class);

        log.info("💳 Received for payment: {}", event);

        boolean success = paymentService.debit(event);

        TransferEvent nextEvent;

        if (success) {

            log.info("✅ Payment successful");

            nextEvent = new TransferEvent(
                    event.sagaId(),
                    event.customerId(),
                    event.sourceAccount(),
                    event.destinationAccount(),
                    event.amount(),
                    event.currency(),
                    EventType.TRANSFER_PAYMENT_COMPLETED,
                    null,
                    java.time.Instant.now(),
                    event.version(),
                    event.metadata()
            );

            kafkaTemplate.send(
                    KafkaTopics.TRANSFER_PAYMENT_COMPLETED,
                    JsonUtil.toJson(nextEvent)
            );

        } else {

            log.error("❌ Payment failed");

            nextEvent = new TransferEvent(
                    event.sagaId(),
                    event.customerId(),
                    event.sourceAccount(),
                    event.destinationAccount(),
                    event.amount(),
                    event.currency(),
                    EventType.TRANSFER_PAYMENT_FAILED,
                    "INSUFFICIENT_FUNDS",
                    java.time.Instant.now(),
                    event.version(),
                    event.metadata()
            );

            kafkaTemplate.send(
                    KafkaTopics.TRANSFER_PAYMENT_FAILED,
                    JsonUtil.toJson(nextEvent)
            );
        }
    }
}
```

---

# 🧪 Step 5: Run Flow

Start:

- Order Service ✅
    
- Risk Service ✅
    
- Payment Service ✅
    

---

# 🧪 Test

```bash
POST /transfers
```

---

# 🎯 Expected Logs

### Risk Service:

```text
Received event
Transaction approved
```

---

### Payment Service:

```text
💳 Received for payment
✅ Payment successful
```

OR

```text
❌ Payment failed
```

---

# 🔄 Flow Now

```text
transfer.initiated
        ↓
transfer.risk.approved
        ↓
transfer.payment.completed / failed
```

---

# 🧠 What You Built Now

|Stage|Status|
|---|---|
|Order → Kafka|✅|
|Risk → Kafka|✅|
|Payment → Kafka|✅|

👉 This is now a **multi-step saga flow**

---

# 🔥 Next Step

Now we complete it:

## 👉 Ledger Service (final state)

- Consume payment result
    
- Record transaction
    
- Emit final event
    

---

# ❓ Tell me

Do you see logs in Payment Service?

```text
💳 Received for payment
```

Reply:

```text
yes
```

Then we finish saga with:  
🔥 **Ledger Service + completion flow**
Here's a clean, production-ready design for your **PaymentService** and **PaymentConsumer** in a **choreography-based Saga** using Kafka.

### Key Principles Applied
- **Payment step** is the local transaction: debit the source account.
- On success → publish `transfer.payment.completed`
- On failure (e.g., insufficient funds) → publish `transfer.payment.failed`
- **Compensation** happens when a **later step** in the saga fails (e.g., destination account doesn't exist, fraud check after payment, etc.). In that case, the saga will send a **compensation event** like `transfer.payment.compensate` or `transfer.payment.refund`.
- Payment service must listen to its own compensation event and **credit back** the money (reverse the debit).

### 1. Recommended Event Types (Enum)

```java
public enum EventType {
    TRANSFER_RISK_APPROVED,
    TRANSFER_PAYMENT_COMPLETED,
    TRANSFER_PAYMENT_FAILED,
    TRANSFER_PAYMENT_COMPENSATE,   // ← Compensation trigger
    // ... other saga events
}
```

### 2. TransferEvent (add compensation support)

Add a field for compensation reason or just reuse the existing `failureReason`.

```java
public record TransferEvent(
    String sagaId,
    String customerId,
    String sourceAccount,
    String destinationAccount,
    BigDecimal amount,
    String currency,
    EventType eventType,
    String failureReason,        // null on success
    Instant timestamp,
    int version,
    Map<String, Object> metadata
) {}
```

### 3. PaymentConsumer (Improved)

```java
@Component
@RequiredArgsConstructor
@Slf4j
public class PaymentConsumer {

    private final PaymentService paymentService;
    private final KafkaTemplate<String, String> kafkaTemplate;

    // Main happy path from Risk service
    @KafkaListener(topics = "transfer.risk.approved", groupId = "payment-service")
    public void handleRiskApproved(String message) {
        TransferEvent event = JsonUtil.fromJson(message, TransferEvent.class);

        try {
            PaymentResult result = paymentService.processPayment(event);

            TransferEvent nextEvent = createNextEvent(event, result);

            kafkaTemplate.send(
                getTopicForEvent(nextEvent.eventType()),
                JsonUtil.toJson(nextEvent)
            );

        } catch (Exception ex) {
            log.error("❌ Unexpected error during payment processing for saga: {}", event.sagaId(), ex);
            // Publish failed event with generic reason
            publishFailedEvent(event, "PAYMENT_PROCESSING_ERROR");
        }
    }

    // Compensation listener - this is what you were missing
    @KafkaListener(topics = "transfer.payment.compensate", groupId = "payment-service")
    public void handleCompensation(String message) {
        TransferEvent event = JsonUtil.fromJson(message, TransferEvent.class);

        log.info("🔄 Received compensation request for saga: {}", event.sagaId());

        try {
            paymentService.compensatePayment(event);

            // Optionally publish a confirmation event if other services need to know
            TransferEvent compensatedEvent = new TransferEvent(
                event.sagaId(),
                event.customerId(),
                event.sourceAccount(),
                event.destinationAccount(),
                event.amount(),
                event.currency(),
                EventType.TRANSFER_PAYMENT_COMPENSATED,  // or just use the same compensate type with success flag
                null,
                Instant.now(),
                event.version() + 1,
                event.metadata()
            );

            kafkaTemplate.send(KafkaTopics.TRANSFER_PAYMENT_COMPENSATED, JsonUtil.toJson(compensatedEvent));

        } catch (Exception ex) {
            log.error("❌ Compensation failed for saga: {}", event.sagaId(), ex);
            // Critical: Send to DLQ or alert ops team - money is already debited!
            // You can publish a "compensation_failed" event for manual intervention
        }
    }

    private TransferEvent createNextEvent(TransferEvent original, PaymentResult result) {
        return new TransferEvent(
            original.sagaId(),
            original.customerId(),
            original.sourceAccount(),
            original.destinationAccount(),
            original.amount(),
            original.currency(),
            result.success() ? EventType.TRANSFER_PAYMENT_COMPLETED : EventType.TRANSFER_PAYMENT_FAILED,
            result.success() ? null : result.failureReason(),
            Instant.now(),
            original.version() + 1,
            original.metadata()
        );
    }

    private void publishFailedEvent(TransferEvent original, String reason) {
        TransferEvent failedEvent = new TransferEvent(
            original.sagaId(),
            original.customerId(),
            original.sourceAccount(),
            original.destinationAccount(),
            original.amount(),
            original.currency(),
            EventType.TRANSFER_PAYMENT_FAILED,
            reason,
            Instant.now(),
            original.version() + 1,
            original.metadata()
        );
        kafkaTemplate.send(KafkaTopics.TRANSFER_PAYMENT_FAILED, JsonUtil.toJson(failedEvent));
    }

    private String getTopicForEvent(EventType type) {
        return switch (type) {
            case TRANSFER_PAYMENT_COMPLETED -> KafkaTopics.TRANSFER_PAYMENT_COMPLETED;
            case TRANSFER_PAYMENT_FAILED -> KafkaTopics.TRANSFER_PAYMENT_FAILED;
            case TRANSFER_PAYMENT_COMPENSATED -> KafkaTopics.TRANSFER_PAYMENT_COMPENSATED;
            default -> throw new IllegalArgumentException("Unknown event type: " + type);
        };
    }
}
```

### 4. PaymentService

```java
@Service
@RequiredArgsConstructor
@Transactional
public class PaymentService {

    private final AccountRepository accountRepository; // or whatever your persistence is
    private final PaymentRepository paymentRepository; // audit log of payments

    public PaymentResult processPayment(TransferEvent event) {
        // 1. Check balance (optimistic or pessimistic lock recommended)
        Account source = accountRepository.findByAccountNumber(event.sourceAccount())
                .orElseThrow(() -> new AccountNotFoundException(event.sourceAccount()));

        if (source.getBalance().compareTo(event.amount()) < 0) {
            return PaymentResult.failed("INSUFFICIENT_FUNDS");
        }

        // 2. Debit
        source.debit(event.amount());
        accountRepository.save(source);

        // 3. Record the payment for audit + compensation
        PaymentTransaction tx = new PaymentTransaction(
            event.sagaId(),
            event.sourceAccount(),
            event.destinationAccount(),
            event.amount(),
            event.currency(),
            PaymentStatus.DEBITED,
            Instant.now()
        );
        paymentRepository.save(tx);

        return PaymentResult.success();
    }

    public void compensatePayment(TransferEvent event) {
        // Find the original transaction
        PaymentTransaction tx = paymentRepository.findBySagaId(event.sagaId())
                .orElseThrow(() -> new IllegalStateException("No payment found for saga: " + event.sagaId()));

        if (tx.getStatus() != PaymentStatus.DEBITED) {
            log.warn("Compensation skipped - already compensated or different status");
            return;
        }

        Account source = accountRepository.findByAccountNumber(event.sourceAccount())
                .orElseThrow(() -> new AccountNotFoundException(event.sourceAccount()));

        // Credit back
        source.credit(event.amount());
        accountRepository.save(source);

        // Mark as compensated
        tx.setStatus(PaymentStatus.COMPENSATED);
        tx.setCompensatedAt(Instant.now());
        paymentRepository.save(tx);

        log.info("✅ Compensation successful: refunded {} to account {} for saga {}",
                event.amount(), event.sourceAccount(), event.sagaId());
    }
}
```

### Additional Best Practices

1. **Idempotency** — Every listener should check if the sagaId + eventType was already processed (use a `ProcessedEvent` table or Redis set).
2. **Outbox Pattern** — Don't send Kafka events directly inside `@Transactional`. Use transactional outbox so that DB commit + event publish is atomic.
3. **Retries & DLQ** — Configure Spring Kafka with `SeekToCurrentErrorHandler` + Dead Letter Topic for compensation failures.
4. **Versioning** — You're already using `version` — good for optimistic locking on the saga state if needed.
5. **Compensation Event Naming** — Common patterns:
   - `transfer.payment.compensate`
   - `transfer.payment.refund-requested`
   - Or a generic `saga.compensate.{step}`

Would you like me to show the full **idempotency** implementation, the **Outbox** pattern version, or how the next service (e.g., Notification or Destination Account service) would trigger the compensation?
Here's the **complete and clean implementation** of the `PaymentService` with proper `debit()` and `credit()` methods, including the compensation logic you asked for.

### 1. Updated `Account` Entity (Domain Model)

```java
@Entity
@Table(name = "accounts")
@Getter
@Setter
@NoArgsConstructor
public class Account {

    @Id
    private String accountNumber;

    private String customerId;
    private BigDecimal balance;
    private String currency;

    // Optimistic locking
    @Version
    private Long version;

    public void debit(BigDecimal amount) {
        if (amount == null || amount.compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalArgumentException("Debit amount must be positive");
        }

        if (balance.compareTo(amount) < 0) {
            throw new InsufficientFundsException(
                String.format("Insufficient balance. Available: %s, Requested: %s", balance, amount)
            );
        }

        this.balance = this.balance.subtract(amount);
    }

    public void credit(BigDecimal amount) {
        if (amount == null || amount.compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalArgumentException("Credit amount must be positive");
        }

        this.balance = this.balance.add(amount);
    }
}
```

### 2. Custom Exception

```java
public class InsufficientFundsException extends RuntimeException {
    public InsufficientFundsException(String message) {
        super(message);
    }
}

public class AccountNotFoundException extends RuntimeException {
    public AccountNotFoundException(String accountNumber) {
        super("Account not found: " + accountNumber);
    }
}
```

### 3. Complete `PaymentService` Implementation

```java
@Service
@RequiredArgsConstructor
@Slf4j
public class PaymentService {

    private final AccountRepository accountRepository;
    private final PaymentTransactionRepository paymentTransactionRepository;

    @Transactional
    public PaymentResult processPayment(TransferEvent event) {
        log.info("Processing payment for sagaId: {}", event.sagaId());

        // Fetch account with pessimistic lock to prevent race conditions
        Account sourceAccount = accountRepository.findByAccountNumberForUpdate(event.sourceAccount())
                .orElseThrow(() -> new AccountNotFoundException(event.sourceAccount()));

        try {
            // Debit the money
            sourceAccount.debit(event.amount());

            // Save updated account balance
            accountRepository.save(sourceAccount);

            // Record the transaction for audit and future compensation
            PaymentTransaction transaction = PaymentTransaction.builder()
                    .sagaId(event.sagaId())
                    .sourceAccount(event.sourceAccount())
                    .destinationAccount(event.destinationAccount())
                    .amount(event.amount())
                    .currency(event.currency())
                    .status(PaymentStatus.DEBITED)
                    .createdAt(Instant.now())
                    .build();

            paymentTransactionRepository.save(transaction);

            log.info("✅ Payment debited successfully: {} {} from account {} (saga: {})",
                    event.amount(), event.currency(), event.sourceAccount(), event.sagaId());

            return PaymentResult.success();

        } catch (InsufficientFundsException ex) {
            log.warn("❌ Insufficient funds for sagaId: {}", event.sagaId());
            return PaymentResult.failed("INSUFFICIENT_FUNDS");
        } catch (Exception ex) {
            log.error("❌ Unexpected error while debiting payment for sagaId: {}", event.sagaId(), ex);
            throw ex; // Let transaction rollback
        }
    }

    /**
     * Compensation logic - Refund the previously debited amount
     */
    @Transactional
    public void compensatePayment(TransferEvent event) {
        log.info("🔄 Starting compensation (refund) for sagaId: {}", event.sagaId());

        // Find the original payment transaction
        PaymentTransaction transaction = paymentTransactionRepository.findBySagaId(event.sagaId())
                .orElseThrow(() -> new IllegalStateException("No payment transaction found for saga: " + event.sagaId()));

        // Skip if already compensated or reversed
        if (transaction.getStatus() == PaymentStatus.COMPENSATED) {
            log.warn("Compensation already done for saga: {}", event.sagaId());
            return;
        }

        if (transaction.getStatus() != PaymentStatus.DEBITED) {
            log.warn("Cannot compensate - current status is: {} for saga: {}", 
                     transaction.getStatus(), event.sagaId());
            return;
        }

        // Get source account with lock
        Account sourceAccount = accountRepository.findByAccountNumberForUpdate(event.sourceAccount())
                .orElseThrow(() -> new AccountNotFoundException(event.sourceAccount()));

        try {
            // Credit the money back (reverse the debit)
            sourceAccount.credit(event.amount());

            accountRepository.save(sourceAccount);

            // Update transaction status
            transaction.setStatus(PaymentStatus.COMPENSATED);
            transaction.setCompensatedAt(Instant.now());
            transaction.setFailureReason(event.failureReason()); // optional

            paymentTransactionRepository.save(transaction);

            log.info("✅ Compensation successful: Refunded {} {} back to account {} (saga: {})",
                    event.amount(), event.currency(), event.sourceAccount(), event.sagaId());

        } catch (Exception ex) {
            log.error("❌ Failed to compensate payment for sagaId: {}", event.sagaId(), ex);
            throw new CompensationFailedException("Compensation failed for saga: " + event.sagaId(), ex);
        }
    }
}
```

### 4. PaymentTransaction Entity (for audit & compensation)

```java
@Entity
@Table(name = "payment_transactions")
@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class PaymentTransaction {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String sagaId;
    private String sourceAccount;
    private String destinationAccount;
    private BigDecimal amount;
    private String currency;

    @Enumerated(EnumType.STRING)
    private PaymentStatus status;

    private Instant createdAt;
    private Instant compensatedAt;
    private String failureReason;
}
```

```java
public enum PaymentStatus {
    DEBITED,
    COMPENSATED,
    FAILED
}
```

### 5. Repository Method for Pessimistic Lock (Important!)

In `AccountRepository`:

```java
@Lock(LockModeType.PESSIMISTIC_WRITE)
@Query("SELECT a FROM Account a WHERE a.accountNumber = :accountNumber")
Optional<Account> findByAccountNumberForUpdate(@Param("accountNumber") String accountNumber);
```

### Bonus: Compensation Failed Exception

```java
public class CompensationFailedException extends RuntimeException {
    public CompensationFailedException(String message, Throwable cause) {
        super(message, cause);
    }
}
```

---

**Now your compensation is fully handled:**

- When any later step fails → another service publishes `transfer.payment.compensate`
- `PaymentConsumer` listens to it → calls `paymentService.compensatePayment(event)`
- Money is credited back safely with proper locking and audit trail.

Would you like me to also show:
- The `PaymentResult` class?
- Idempotency handling (very important in sagas)?
- How to trigger compensation from another service?

Just tell me what you need next!

Here's the **complete implementation** for handling the critical case when **compensation fails** (money already debited, but refund could not be processed).

### 1. Define a Dedicated Compensation Failed Event

Add this to your `EventType` enum:

```java
TRANSFER_PAYMENT_COMPENSATION_FAILED
```

Create a new topic constant (in your `KafkaTopics` class):

```java
public static final String TRANSFER_PAYMENT_COMPENSATION_FAILED = "transfer.payment.compensation.failed";
```

### 2. Enhanced `PaymentConsumer` – Handle Compensation Failure

Replace your previous `handleCompensation` method with this improved version:

```java
@Component
@RequiredArgsConstructor
@Slf4j
public class PaymentConsumer {

    private final PaymentService paymentService;
    private final KafkaTemplate<String, String> kafkaTemplate;

    // ... existing handleRiskApproved method remains the same ...

    /**
     * Compensation listener
     */
    @KafkaListener(topics = "transfer.payment.compensate", groupId = "payment-service")
    public void handleCompensation(String message) {
        TransferEvent event = JsonUtil.fromJson(message, TransferEvent.class);

        log.info("🔄 Starting compensation for saga: {}", event.sagaId());

        try {
            paymentService.compensatePayment(event);

            // Success - optionally publish confirmation
            TransferEvent compensatedEvent = createCompensatedEvent(event);
            kafkaTemplate.send(KafkaTopics.TRANSFER_PAYMENT_COMPENSATED, 
                               JsonUtil.toJson(compensatedEvent));

            log.info("✅ Compensation completed successfully for saga: {}", event.sagaId());

        } catch (CompensationFailedException ex) {
            log.error("❌ CRITICAL: Compensation failed for saga: {}. Money already debited! " +
                      "Sending to DLQ / manual intervention topic.", event.sagaId(), ex);

            publishCompensationFailedEvent(event, ex);

            // Optional: Alert ops team (e.g., via Slack, PagerDuty, email)
            alertOpsTeam(event, ex);

        } catch (Exception ex) {
            log.error("❌ Unexpected error during compensation for saga: {}", event.sagaId(), ex);
            publishCompensationFailedEvent(event, ex);
            alertOpsTeam(event, ex);
        }
    }

    private TransferEvent createCompensatedEvent(TransferEvent original) {
        return new TransferEvent(
                original.sagaId(),
                original.customerId(),
                original.sourceAccount(),
                original.destinationAccount(),
                original.amount(),
                original.currency(),
                EventType.TRANSFER_PAYMENT_COMPENSATED,
                null,
                Instant.now(),
                original.version() + 1,
                original.metadata()
        );
    }

    private void publishCompensationFailedEvent(TransferEvent original, Exception cause) {
        TransferEvent failedEvent = new TransferEvent(
                original.sagaId(),
                original.customerId(),
                original.sourceAccount(),
                original.destinationAccount(),
                original.amount(),
                original.currency(),
                EventType.TRANSFER_PAYMENT_COMPENSATION_FAILED,
                "COMPENSATION_FAILED: " + cause.getMessage(),
                Instant.now(),
                original.version() + 1,
                addErrorMetadata(original.metadata(), cause)
        );

        kafkaTemplate.send(KafkaTopics.TRANSFER_PAYMENT_COMPENSATION_FAILED, 
                           JsonUtil.toJson(failedEvent));
    }

    private Map<String, Object> addErrorMetadata(Map<String, Object> metadata, Exception cause) {
        Map<String, Object> enriched = new HashMap<>(metadata != null ? metadata : Map.of());
        enriched.put("compensationError", cause.getClass().getSimpleName());
        enriched.put("errorMessage", cause.getMessage());
        enriched.put("stackTrace", Arrays.toString(cause.getStackTrace())); // or limit it
        enriched.put("timestamp", Instant.now().toString());
        return enriched;
    }

    private void alertOpsTeam(TransferEvent event, Exception ex) {
        // TODO: Integrate with your alerting system
        // Example: Slack, PagerDuty, Email, or OpsGenie
        log.warn("🚨 ALERT: Critical compensation failure for saga {}. " +
                 "Amount: {} {}. Account: {}. Error: {}", 
                 event.sagaId(), event.amount(), event.currency(), 
                 event.sourceAccount(), ex.getMessage());
        
        // Example integration placeholder:
        // slackNotifier.sendCriticalAlert("Payment Compensation Failed", buildAlertMessage(event, ex));
    }
}
```

### 3. Update `PaymentService` – Throw Specific Exception on Failure

In the `compensatePayment` method, make sure to throw `CompensationFailedException` on real failures:

```java
@Transactional
public void compensatePayment(TransferEvent event) {
    log.info("🔄 Starting compensation (refund) for sagaId: {}", event.sagaId());

    PaymentTransaction transaction = paymentTransactionRepository.findBySagaId(event.sagaId())
            .orElseThrow(() -> new IllegalStateException("No payment transaction found for saga: " + event.sagaId()));

    if (transaction.getStatus() == PaymentStatus.COMPENSATED) {
        log.info("Compensation already processed for saga: {}", event.sagaId());
        return;
    }

    if (transaction.getStatus() != PaymentStatus.DEBITED) {
        log.warn("Skipping compensation - status is {}", transaction.getStatus());
        return;
    }

    Account sourceAccount = accountRepository.findByAccountNumberForUpdate(event.sourceAccount())
            .orElseThrow(() -> new AccountNotFoundException(event.sourceAccount()));

    try {
        sourceAccount.credit(event.amount());
        accountRepository.save(sourceAccount);

        transaction.setStatus(PaymentStatus.COMPENSATED);
        transaction.setCompensatedAt(Instant.now());
        transaction.setFailureReason(event.failureReason());

        paymentTransactionRepository.save(transaction);

        log.info("✅ Refund successful: {} {} credited back to {} (saga: {})",
                event.amount(), event.currency(), event.sourceAccount(), event.sagaId());

    } catch (Exception ex) {
        log.error("❌ Database or account update failed during compensation for saga: {}", event.sagaId(), ex);
        throw new CompensationFailedException(
            "Failed to credit back amount during compensation", ex);
    }
}
```

### 4. CompensationFailedException

```java
public class CompensationFailedException extends RuntimeException {
    public CompensationFailedException(String message, Throwable cause) {
        super(message, cause);
    }
}
```

### 5. Bonus: Global Kafka Configuration (Recommended)

For automatic DLQ on **all** listeners (including compensation), configure this in your Kafka config class:

```java
@Bean
public DefaultErrorHandler errorHandler(DeadLetterPublishingRecoverer recoverer) {
    return new DefaultErrorHandler(recoverer, new FixedBackOff(1000L, 3L)); // 3 retries
}

@Bean
public DeadLetterPublishingRecoverer deadLetterPublishingRecoverer(KafkaTemplate<String, String> template) {
    return new DeadLetterPublishingRecoverer(template, 
        (record, ex) -> new TopicPartition(record.topic() + ".dlq", record.partition()));
}
```

Then set it on your `ConcurrentKafkaListenerContainerFactory`.

---

**What happens now when compensation fails?**

- Money stays debited (critical situation).
- A clear `TRANSFER_PAYMENT_COMPENSATION_FAILED` event is published to a dedicated topic.
- Ops team gets alerted immediately.
- You have full metadata + original event for manual refund later.

Would you like me to also show:
- A separate `@DltHandler` for the compensation DLQ?
- Manual retry endpoint for compensation-failed events?
- How to enrich the DLQ message with full exception details?

Let me know what you want next!