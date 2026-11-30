---
notion_page_id: 3f5db6aa-17a8-817f-8982-f0de651ba6b4
---
Great question, Nav — let’s break down **why Dead Letter Topics (DLTs) exist, how they’re useful, and what teams typically do with them**.

## 🔎 Why DLTs are created

- In Kafka, if a consumer **cannot process a message successfully** (even after retries), you don’t want to lose that message.
    
- Instead of discarding it, Spring Kafka (via `@RetryableTopic` or `DefaultErrorHandler`) publishes the failed record into a **DLT**.
    
- This guarantees **no data loss** — every message is preserved somewhere, even if it’s “poisonous” (always failing).
    

## ✅ How DLTs are useful

- **Isolation of bad messages** → Keeps your main topic flowing smoothly without being blocked by one problematic record.
    
- **Debugging & observability** → You can inspect the failed payload and exception to understand why it failed.
    
- **Recovery workflows** → Teams can reprocess DLT messages later, after fixing bugs or data issues.
    
- **Alerting** → DLT consumption can trigger monitoring/alerts so engineers know something is wrong.
    
- **Compensation** → In business flows (payments, orders), DLT handling can trigger compensating actions (refund, manual review, etc.).
    

## ⚙️ What teams do with DLTs

- **Log & monitor**: Send DLT events to logging/monitoring systems (Grafana, ELK, Prometheus).
    
- **Manual replay**: Once the bug is fixed, replay DLT messages back into the original topic.
    
- **Quarantine**: Keep DLT messages in a separate store for audit or compliance.
    
- **Custom handling**: Use `@DltHandler` to trigger alerts, notify downstream services, or store failed events in a DB for manual resolution.
    

## 🎯 Key takeaway

DLTs are **safety nets**. They ensure that no message is silently lost when processing fails. Instead, failed messages are preserved in a dedicated topic, giving you visibility, control, and a path to recovery.

Would you like me to show you a **real‑world example of how companies use DLTs** (Kafka DLT use cases) — like in payments, logistics, or e‑commerce — so you can see how they turn these “failed messages” into actionable workflows?