---
notion_page_id: 3f5db6aa-17a8-81e8-87b6-ec857b98102b
---
Ah, **this is the exact confusion**. You're mixing up a **`Connection`** with a **connection pool / `DataSource`**.

A database connection is **not a singleton**.

## 1. `DataSource` vs `Connection`

In a typical Spring Boot application:

```text
DataSource
    │
    ├── Connection 1
    ├── Connection 2
    ├── Connection 3
    ├── Connection 4
    └── Connection 5
```

The **`DataSource`** is the object that manages/provides database connections.

The individual **`Connection` objects are not singleton**.

---

## 2. Think about a connection pool

Spring Boot commonly uses a connection pool such as **HikariCP**.

Imagine your application has a pool containing:

```text
Connection Pool
┌─────────────────────────┐
│ Connection-1            │
│ Connection-2            │
│ Connection-3            │
│ Connection-4            │
│ Connection-5            │
└─────────────────────────┘
```

Multiple application threads can use different connections:

```text
Thread-1 → Connection-1
Thread-2 → Connection-2
Thread-3 → Connection-3
Thread-4 → Connection-4
```

So you **absolutely can have multiple database connections at the same time**.

---

# 3. Then what does Spring bind to the thread?

Suppose:

```java
@Transactional
public void createOrder() {
    orderRepository.save(order);
    paymentRepository.save(payment);
}
```

Spring starts a transaction and obtains a connection from the pool:

```text
Connection Pool

┌───────────────┐
│ Connection-1  │ ← borrowed by Thread-10
│ Connection-2  │
│ Connection-3  │
│ Connection-4  │
└───────────────┘
```

Spring associates that connection with the current transaction/thread:

```text
Thread-10
    │
    ▼
Transaction TX-100
    │
    ▼
Connection-1
```

Then:

```java
orderRepository.save(order);
```

uses:

```text
Connection-1
```

And:

```java
paymentRepository.save(payment);
```

also uses:

```text
Connection-1
```

because they're participating in the same transaction.

---

# 4. What happens with another request?

Imagine another HTTP request arrives at the same time.

```text
Request A
   ↓
Thread-10
   ↓
TX-100
   ↓
Connection-1


Request B
   ↓
Thread-11
   ↓
TX-200
   ↓
Connection-2
```

So you can have:

```text
              Connection Pool
             ┌───────────────┐
             │ Connection-1  │ ← Thread-10
             │ Connection-2  │ ← Thread-11
             │ Connection-3  │
             │ Connection-4  │
             └───────────────┘
```

That's why a connection cannot be a singleton.

If there were only **one connection**, every request would have to share it.

That would be disastrous for concurrent applications.

---

# 5. Where did the singleton idea come from?

You may be thinking about:

```java
DataSource dataSource;
```

Spring typically creates **one `DataSource` bean**:

```text
Spring Container
      │
      ▼
  DataSource
      │
      ▼
 Connection Pool
   /  |  |  \
  /   |  |   \
 C1  C2 C3   C4
```

So:

> **DataSource is commonly a singleton Spring bean.**

But:

> **Connections obtained from that DataSource are NOT singleton objects.**

This distinction is extremely important.

---

# 6. A real-world analogy

Think of a **hotel**.

### `DataSource`

The hotel itself:

```text
Hotel
```

Usually one hotel object manages its rooms.

### Connections

The rooms:

```text
Room 101
Room 102
Room 103
Room 104
```

Different guests can occupy different rooms.

```text
Guest A → Room 101
Guest B → Room 102
Guest C → Room 103
```

You wouldn't say:

> "The hotel has only one room because the hotel is a singleton."

Same idea:

```text
DataSource = hotel
Connection = room
```

---

# 7. What happens after the transaction?

This is another important detail.

Suppose:

```text
Thread-10
   ↓
TX-100
   ↓
Connection-1
```

Transaction completes:

```text
COMMIT
```

Spring releases the connection back to the pool:

```text
Thread-10
   ↓
TX-100 ❌

Connection-1
   ↓
Connection Pool
```

Then another request can borrow it:

```text
Thread-20
   ↓
TX-200
   ↓
Connection-1
```

Notice:

**The physical connection can be reused for different transactions at different times.**

---

# 8. One subtle but important correction

When I previously said:

> "Spring binds the connection to the thread"

that's a useful conceptual explanation, but technically Spring binds a **transaction-associated resource holder** to the thread.

For JDBC, this can involve a `ConnectionHolder`.

Conceptually:

```text
Thread
  ↓
TransactionSynchronizationManager
  ↓
ConnectionHolder
  ↓
JDBC Connection
```

You don't need to memorize the implementation details yet.

---

## ⭐ Remember these four things

```text
DataSource
   ↓
usually ONE Spring bean

Connection Pool
   ↓
contains MANY connections

Connection
   ↓
NOT singleton

Transaction
   ↓
typically associated with one connection/resource
   ↓
for the current transactional execution
```

So when you hear:

> **"Spring binds the connection to the current thread"**

don't interpret it as:

> ❌ "There is only one connection in the application."

Interpret it as:

> ✅ "For this transaction executing on this thread, Spring associates the appropriate database resource with that thread so participating data-access operations can reuse it."

That distinction is **very important when you move on to transaction propagation and connection pooling**.