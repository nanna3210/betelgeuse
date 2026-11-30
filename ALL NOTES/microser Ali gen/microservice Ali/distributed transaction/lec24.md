---
notion_page_id: 3f5db6aa-17a8-8169-9cb2-dff6343bce06
---
Alright, let’s break down **“Kafka offset is not committed”** in plain terms:

## 🔑 What is a Kafka offset?

- Every message in a Kafka partition has a sequential number → the **offset**.
    
- Example: Partition 0 has messages at offsets 0, 1, 2, 3…
    
- The offset tells Kafka _where the consumer is in the stream_.
    

## 📌 What does “commit offset” mean?

- When your consumer successfully processes a message, it **commits the offset**.
    
- Committing means: _“I’ve finished processing up to offset N, so next time start at N+1.”_
    
- Kafka stores this in the internal topic `__consumer_offsets`.
    

## 🚨 What happens if offset is not committed?

- If your listener throws an exception, Spring Kafka does **not commit the offset**.
    
- Kafka assumes the message wasn’t processed → it redelivers the same event.
    
- That’s why you saw multiple inserts:
    
    - DB commit succeeded, but offset commit failed.
        
    - Kafka keeps retrying the same event → duplicates.
        

## ✅ How to handle this

- **Idempotency**: Ensure `createPayment()` checks if a payment already exists for `orderId`.
    
- **Error handler + DLQ**: Configure Spring Kafka to stop retrying endlessly and send failed messages to a dead-letter topic.
    
- **Transactional consumption**: Use a **chained transaction manager** (Kafka + JPA). Then DB commit and offset commit happen atomically — if one fails, both roll back.
    

## 🎯 Key takeaway

“**Kafka offset is not committed**” means Kafka doesn’t advance the pointer for your consumer group. So the same message is replayed again and again. Unless you add **idempotency** or **transactional commit**, you’ll get duplicate DB rows.

Would you like me to illustrate this with a **timeline diagram** (Kafka offset commit vs rollback) so you can see visually how the offset pointer moves (or doesn’t) when your listener crashes?

Perfect, let’s make this crystal clear with an example.

## 🔑 Kafka Offset Commit Explained

- **Offset** = the position of a message in a partition (like a line number in a log).
    
- **Commit offset** = the consumer tells Kafka: _“I’ve successfully processed up to offset N, so next time start at N+1.”_
    
- Kafka stores this info in the internal topic `__consumer_offsets`.
    

## 📌 Example Walkthrough

### Scenario

Partition 0 has messages:

Code

```
offset 0 → OrderCreated(order-101)
offset 1 → OrderCreated(order-102)
offset 2 → OrderCreated(order-103)
```

### Consumer flow

1. Consumer reads offset 0 (`order-101`).
    
2. Processes it → inserts payment into DB.
    
3. **If successful**, consumer commits offset 1.
    
    - Kafka now knows: _“This group has processed up to offset 0, next time deliver from offset 1.”_
        
4. **If listener fails before commit**, offset 0 is not committed.
    
    - Kafka thinks offset 0 wasn’t processed.
        
    - On retry/rebalance, Kafka redelivers offset 0 again → duplicates unless you add idempotency.
        

## ⚙️ Settings that control offset commits

- **Auto commit** (default):
    
    yaml
    
    ```
    spring.kafka.consumer.enable-auto-commit: true
    spring.kafka.consumer.auto-commit-interval: 5000
    ```
    
    → Commits offsets every 5 seconds, regardless of whether you finished processing. Risk: data loss if crash happens after commit but before DB insert.
    
- **Manual commit**:
    
    yaml
    
    ```
    spring.kafka.consumer.enable-auto-commit: false
    ```
    
    Then you call:
    
    java
    
    ```
    acknowledgment.acknowledge();
    ```
    
    → Commits offset only after your code says “done.”
    
- **Transactional commit** (Kafka + DB): Use a `ChainedKafkaTransactionManager` so DB commit and offset commit happen atomically. If DB rolls back, offset isn’t committed either.
    


Code

```
Kafka
   ↓
OrderCreated(order-101)
   ↓
Payment Service AGAIN
```

## 🔎 Why the duplicate delivery happens

- **Kafka offset not committed**: When your consumer crashes or throws an exception, Spring Kafka does not commit the offset for that record.
    
- **Kafka’s perspective**: Kafka assumes _“this message wasn’t processed successfully”_.
    
- **On restart/retry**: Kafka delivers the same message again (offset 0 → `order-101`).
    
- **Result**: Your `PaymentService` sees the same event again and inserts another row → duplicate delivery.
    

## 📌 Example timeline

1. **Offset 0**: Kafka sends `OrderCreated(order-101)` to Payment Service.
    
2. Payment Service inserts into DB → commit happens.
    
3. Crash occurs before offset commit.
    
4. Kafka still thinks offset 0 is unprocessed.
    
5. Consumer restarts → Kafka redelivers offset 0.
    
6. Payment Service inserts again → duplicate.
    

## ⚙️ Settings that control this

- **Auto commit** (`spring.kafka.consumer.enable-auto-commit=true`): Commits offsets periodically (risk: commit before DB insert → possible data loss).
    
- **Manual commit** (`enable-auto-commit=false` + `acknowledgment.acknowledge()`): You decide when to commit offset (after DB insert).
    
- **Transactional commit** (Kafka + DB via `ChainedKafkaTransactionManager`): DB commit and offset commit happen atomically. If DB rolls back, offset isn’t committed either.
    

## 🎯 Key takeaway

Duplicate delivery is **expected** in Kafka’s _at-least-once_ model.

- If offset isn’t committed, Kafka redelivers the same event.
    
- That’s why you must design consumers to be **idempotent** (check `orderId` before insert).
    
- Or use **Kafka transactions** to tie DB commit and offset commit together.
    

Would you like me to show you a **side‑by‑side table** (Kafka at-least-once vs exactly-once) so you can see how offset commits change the delivery semantics?