---
notion_page_id: 3f5db6aa-17a8-81e3-91be-de0ca1274654
---
Exactly, Nav — you’ve got it.

Once a message has **failed all retry attempts** (2s → 4s → 8s backoff) and is finally published into the `PaymentCompleted.DLT` topic, Spring Kafka routes it to your `@DltHandler` method. That’s when:

java

```
@DltHandler
public void processDlt(String message, Exception exception) {
    log.error("PaymentCompleted permanently failed and reached DLT. message={}", message, exception);
}
```

is triggered.

## 🔎 How it works

- **Retries happen first**: The consumer keeps retrying according to your backoff policy.
    
- **Retries exhausted**: The message is sent to the `.DLT` topic.
    
- **DLT consumer picks it up**: Spring Kafka detects that the message is from the DLT topic.
    
- `@DltHandler` **executes**: Your method is invoked with the failed message and the exception that caused it.
    

## ✅ What you can do inside `@DltHandler`

- **Log** the failure (as you’re doing).
    
- **Alert** monitoring systems (e.g., send to Prometheus, Grafana, or email).
    
- **Store** the failed message for manual reprocessing.
    
- **Trigger compensating actions** (e.g., refund, rollback, notify user).
    

## 🎯 Key takeaway

The `@DltHandler` is **only triggered after the message has reached the DLT topic** — meaning it’s the “last stop” in the retry chain. It gives you a safe place to handle messages that couldn’t be processed successfully despite all retries.

Would you like me to sketch a **visual retry → DLT → handler flow** (Kafka DLT handler flow) so you can see how a message travels from the main topic through retries into the DLT and finally into your `@DltHandler`?