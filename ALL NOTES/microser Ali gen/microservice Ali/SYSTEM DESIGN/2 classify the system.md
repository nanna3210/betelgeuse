---
notion_page_id: 3f5db6aa-17a8-8173-871f-c05a2dff5ce2
---
Perfect — let’s classify all the **common LLD interview systems** into two buckets: those that benefit from **DDD (Domain‑Driven Design)** and those that are best solved with **OOP + Design Patterns**.

## 🧩 Systems Best Modeled with DDD

These are **business‑heavy, complex domains** with evolving rules, multiple contexts, and rich aggregates.

- **E‑Commerce System** → Orders, carts, inventory, payments, shipping.
    
- **Food Delivery App** → Restaurants, delivery agents, order lifecycle.
    
- **BookMyShow System** → Movies, seats, payments, cancellations.
    
- **Payment Gateway** → Transactions, retries, callbacks, fraud checks.
    
- **Splitwise System** → Expense groups, balances, settlements.
    
- **Hotel Management System** → Rooms, reservations, billing, check‑in/out.
    
- **Library Management System** → Catalog, borrowing, reservations.
    
- **Messaging App** → Chats, groups, delivery status, notifications.
    
- **File Storage System** → Upload/download, metadata, permissions.
    
- **Notification Service** → Multi‑channel delivery, retries, async queues.
    

👉 These systems have **aggregates, entities, value objects, domain events, and bounded contexts** — perfect for DDD modeling.

## 🧩 Systems Best Modeled with OOP + Design Patterns

These are **algorithmic or simulation problems** where clean class design and patterns matter more than domain modeling.

- **Parking Lot** → Vehicles, slots, tickets.
    
- **Elevator System** → Scheduling, requests, concurrency.
    
- **ATM System** → Accounts, transactions, cards.
    
- **Chess Game** → Board, pieces, moves.
    
- **Tic‑Tac‑Toe** → Simple grid, win conditions.
    
- **Cache System** → LRU/LFU eviction policies.
    
- **Rate Limiter** → Token bucket, sliding window.
    
- **Logging Framework** → Log levels, appenders, observers.
    
- **URL Shortener** → Hashing, persistence, redirection.
    

👉 These problems test **OOP fundamentals, design patterns (Strategy, Observer, Factory, Singleton), and data structures** rather than DDD.

## 📊 Summary Table

|Approach|Systems|
|---|---|
|**DDD**|E‑Commerce, Food Delivery, BookMyShow, Payment Gateway, Splitwise, Hotel Mgmt, Library Mgmt, Messaging App, File Storage, Notification Service|
|**OOP + Patterns**|Parking Lot, Elevator, ATM, Chess, Tic‑Tac‑Toe, Cache, Rate Limiter, Logging Framework, URL Shortener|

## ✅ Takeaway

- Use **DDD** when the system has **rich business rules, aggregates, and evolving complexity**.
    
- Use **OOP + Design Patterns** when the system is more about **simulation, algorithms, or straightforward modeling**.
    

Would you like me to prepare a **visual cheat sheet diagram** (LLD classification diagram) that shows these two buckets side‑by‑side for quick recall in interviews?