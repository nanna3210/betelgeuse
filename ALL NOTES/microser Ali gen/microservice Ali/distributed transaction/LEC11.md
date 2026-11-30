---
notion_page_id: 3f5db6aa-17a8-81ec-974b-f69f71ee12a5
---

                 Order Service
                      │
                      ↓
                PostgreSQL
               /          \
              ↓            ↓
          orders       outbox_event
                           │
                           │
                       later...
                           ↓
                         CDC
                           ↓
                         Kafka
                           ↓
                    Payment Service


Excellent diagram, Nav — you’ve captured the **outbox + CDC → Kafka → consumer** flow perfectly. Let’s clarify when an order can be marked as _successful_ in this architecture.

## 🔎 Key Stages in Your Flow

1. **Order Service → PostgreSQL**
    
    - You insert into `orders` and simultaneously into `outbox_event` in the same DB transaction.
        
    - At this point, the order is **created** but not yet “successful,” because payment hasn’t happened.
        
2. **Outbox Event → CDC → Kafka**
    
    - The outbox event is picked up by CDC (Debezium or similar) and published to Kafka.
        
    - This guarantees that even if Kafka was down at order creation time, the event will eventually be delivered once Kafka is back.
        
    - Still, the order is only in `CREATED` state.
        
3. **Payment Service consumes event**
    
    - Payment Service receives `OrderCreatedEvent`.
        
    - It processes payment (e.g., debit card, wallet, etc.).
        
    - If payment succeeds → it publishes `PaymentCompletedEvent`.
        
    - If payment fails → it publishes `PaymentFailedEvent`.
        
4. **Order Service consumes payment events**
    
    - On `PaymentCompletedEvent`, the order status in DB is updated to `SUCCESSFUL` (or `PAID` depending on your domain).
        
    - On `PaymentFailedEvent`, the order status is updated to `CANCELED`.
        

## ✅ When to Mark Order as Successful

- **Not at creation time.** At creation, the order is only `CREATED` (pending payment).
    
- **Only after Payment Service confirms success.** The order becomes `SUCCESSFUL` when the `PaymentCompletedEvent` is consumed and the DB is updated.
    

## 🎯 Key Takeaway

- **Order creation** → status = `CREATED`.
    
- **Outbox ensures event delivery** → Kafka eventually gets the event.
    
- **Payment Service decides outcome** → publishes success/failure.
    
- **Order Service updates status** → only then the order is marked `SUCCESSFUL` or `CANCELED`.
    

So in your diagram, the **point of success is after the Payment Service publishes back to Kafka and the Order Service consumes that event to update the DB**.

Would you like me to sketch a **state transition diagram** (Order lifecycle states) showing `CREATED → SUCCESSFUL / CANCELED` so you can visualize the exact moment the order flips to successful?

Exactly — you’ve spotted the trade‑off. The **outbox + CDC (Debezium)** approach introduces extra layers, but those layers solve a very specific reliability problem.

## 🔎 What’s happening in your current “direct publish” design

- Order Service saves the order and immediately tries to publish to Kafka.
    
- If Kafka is down → the DB transaction rolls back → you lose the order.
    
- If you catch the exception → you risk having the order saved but no event published (inconsistent state).
    

## ✅ What the Outbox + CDC layers give you

- **Outbox table**: Orders and events are saved together in one DB transaction.
    
- **CDC (Debezium)**: Watches the outbox table for new rows and publishes them to Kafka asynchronously.
    
- **Guarantee**: Even if Kafka is down during order creation, the order is still saved. The event sits in the outbox until Kafka is available again.
    
- **Result**: No lost orders, no missing events.
    

## 🎯 When to mark an order “successful”

- At **order creation time** → status = `CREATED`.
    
- After **CDC publishes event → Payment Service processes payment → Payment Service emits** `PaymentCompletedEvent` **→ Order Service consumes it** → status = `SUCCESSFUL`.
    
- If payment fails → status = `FAILED` or `CANCELED`.
    

So the extra layers don’t change the business semantics — they change the **reliability** of event delivery. You still only mark the order as successful after payment confirmation, but now you’re guaranteed that the payment service will eventually see the event, even if Kafka was down when the order was created.

## ✅ Why it’s worth the extra layers

- **Direct publish** → simpler, but fragile (Kafka downtime = lost orders).
    
- **Outbox + CDC** → more moving parts, but robust (orders always saved, events eventually delivered).
    
- This is why most production microservice systems adopt the outbox pattern when combining DB + Kafka.
    

Would you like me to sketch a **state transition diagram** (Order lifecycle states) showing how the order moves from `CREATED → SUCCESSFUL / FAILED` with the outbox + CDC in place, so you can visualize exactly where each layer fits in?
