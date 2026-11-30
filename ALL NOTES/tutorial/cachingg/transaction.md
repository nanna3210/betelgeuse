---
notion_page_id: 3f5db6aa-17a8-8159-bbb0-df80ff30e408
---
Great question, Nav — this is one of the trickiest parts of **Spring’s `@Transactional` propagation rules**. Let’s break it down clearly:

---

## 🔑 Default Behavior

- When **two methods are annotated with `@Transactional`** and one calls the other:
- The **default propagation type is `REQUIRED`**.
- That means:
    - If the caller already has a transaction, the callee **joins the same transaction**.
    - Both methods run inside **one single transaction**.
    - If either method throws a runtime exception and triggers rollback, the **entire transaction rolls back**.

---

## 📊 Other Behaviors (Propagation Types)

### 1. `REQUIRED` (default)

- Joins existing transaction or creates a new one if none exists.
- Caller + callee share the same transaction.
- **Rollback cascades** across both.

### 2. `REQUIRES_NEW`

- Always starts a **new transaction**, suspending the caller’s transaction.
- Caller and callee run in **separate transactions**.
- Rollback in callee does **not affect caller’s transaction**.

### 3. `SUPPORTS`

- If a transaction exists, join it.
- If none exists, run **non‑transactionally**.

### 4. `MANDATORY`

- Must run inside an existing transaction.
- If caller has no transaction → throws exception.

### 5. `NOT_SUPPORTED`

- Suspends caller’s transaction.
- Runs **non‑transactionally**.

### 6. `NEVER`

- Must run outside a transaction.
- If caller has a transaction → throws exception.

### 7. `NESTED`

- Runs inside caller’s transaction but creates a **savepoint**.
- If callee rolls back, only its part rolls back to savepoint, caller continues.
- Requires JDBC driver support for savepoints.

---

## 📊 Visual Example

```mermaid
sequenceDiagram
    participant Caller as Caller Method (@Transactional)
    participant Callee as Callee Method (@Transactional)

    Caller->>Callee: invoke()
    Note over Caller,Callee: Default = REQUIRED → same transaction
    Caller-->>DB: Commit/Rollback together
```

---

## ✅ Summary

- **Default (`REQUIRED`)** → both methods share one transaction.
- Other propagation types let you **isolate, suspend, or nest** transactions depending on business needs.
- Choosing the right one depends on whether you want **atomicity across both methods** or **independent commit/rollback behavior**.

---

Would you like me to show you a **Java code demo** where Method A calls Method B, and we switch between `REQUIRED`, `REQUIRES_NEW`, and `NESTED` to see how rollback behavior changes in practice? That makes the differences crystal clear.
Alright Nav, let’s make this crystal clear with **code examples** showing how `@Transactional` behaves when one transactional method calls another.

---

## ⚙️ Default Behavior (`REQUIRED`)

```java
@Service
public class OrderService {

    @Transactional // default propagation = REQUIRED
    public void placeOrder() {
        saveOrder();   // calls another transactional method
        chargePayment();
    }

    @Transactional // REQUIRED by default
    public void saveOrder() {
        // insert into orders table
        System.out.println("Saving order...");
        // if exception here → rollback entire transaction
    }

    @Transactional // REQUIRED by default
    public void chargePayment() {
        // insert into payments table
        System.out.println("Charging payment...");
        // if exception here → rollback entire transaction
    }
}
```

👉 Both `placeOrder()` and `saveOrder()` run in **one transaction**.  
If `chargePayment()` fails, the **whole transaction rolls back** (order + payment).

---

## ⚙️ `REQUIRES_NEW`

```java
@Service
public class OrderService {

    @Transactional // REQUIRED
    public void placeOrder() {
        saveOrder();   // runs in caller’s transaction
        chargePayment(); // runs in a new transaction
    }

    @Transactional // REQUIRED
    public void saveOrder() {
        System.out.println("Saving order...");
    }

    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void chargePayment() {
        System.out.println("Charging payment...");
        throw new RuntimeException("Payment failed!");
    }
}
```

👉 Here:

- `saveOrder()` commits successfully (caller’s transaction).
- `chargePayment()` runs in a **separate transaction**.
- If `chargePayment()` fails, only **payment rolls back**, order stays committed.

---

## ⚙️ `NESTED`

```java
@Service
public class OrderService {

    @Transactional // REQUIRED
    public void placeOrder() {
        saveOrder();   // part of parent transaction
        chargePayment(); // nested transaction
    }

    @Transactional
    public void saveOrder() {
        System.out.println("Saving order...");
    }

    @Transactional(propagation = Propagation.NESTED)
    public void chargePayment() {
        System.out.println("Charging payment...");
        throw new RuntimeException("Payment failed!");
    }
}
```

👉 With `NESTED`:

- `chargePayment()` creates a **savepoint** inside the parent transaction.
- If it fails, only the nested part rolls back to the savepoint.
- `saveOrder()` remains intact.
- Requires JDBC driver support for savepoints.

---

## 📊 Summary

- **Default (`REQUIRED`)** → one transaction, rollback cascades.
- **`REQUIRES_NEW`** → separate transactions, rollback isolated.
- **`NESTED`** → savepoint inside parent, partial rollback possible.

---

Would you like me to also show you a **Mermaid timeline diagram** of how the transaction boundaries look in each case (REQUIRED vs REQUIRES_NEW vs NESTED)? That way you’ll see visually how commits/rollbacks differ.
Excellent follow‑up, Nav — let’s layer **isolation levels** into the transactional picture we just discussed.

---

## 🔑 What Isolation Level Controls

- **Propagation** decides _whether methods share or start new transactions_.
- **Isolation level** decides _how concurrent transactions see and affect each other’s data_.
- It’s about **read/write visibility** in the database engine.

---

## ⚙️ Code Examples

### 1. Default (`READ_COMMITTED`)

```java
@Transactional(isolation = Isolation.READ_COMMITTED)
public void placeOrder() {
    saveOrder();
    chargePayment();
}
```

- Each query sees only **committed data** from other transactions.
- Prevents **dirty reads**.
- Default in most databases (including MySQL, PostgreSQL).

---

### 2. `REPEATABLE_READ`

```java
@Transactional(isolation = Isolation.REPEATABLE_READ)
public void saveOrder() {
    // Ensures that if you read the same row twice in one transaction,
    // you’ll get the same result, even if another transaction updates it.
}
```

- Prevents **non‑repeatable reads**.
- Still allows **phantom reads** (new rows appearing).

---

### 3. `SERIALIZABLE`

```java
@Transactional(isolation = Isolation.SERIALIZABLE)
public void chargePayment() {
    // Highest isolation: transactions run as if sequential.
}
```

- Prevents **phantom reads** too.
- Strongest consistency, but lowest concurrency (locks more aggressively).

---

### 4. `READ_UNCOMMITTED`

```java
@Transactional(isolation = Isolation.READ_UNCOMMITTED)
public void auditLogs() {
    // Can read uncommitted changes from other transactions (dirty reads).
}
```

- Rarely used; can lead to inconsistent data.

---

## 📊 Putting It Together

- **Propagation**: decides _transaction boundaries_ (same vs new vs nested).
- **Isolation**: decides _visibility rules_ inside those boundaries.

Example:

```java
@Transactional(propagation = Propagation.REQUIRES_NEW, isolation = Isolation.SERIALIZABLE)
public void chargePayment() {
    // Runs in its own transaction, fully isolated from others.
}
```

---

## ✅ Summary

- **Default**: `REQUIRED` propagation + `READ_COMMITTED` isolation.
- You can override isolation per method to tune consistency vs concurrency.
- Propagation = _transaction scope_.
- Isolation = _data visibility rules_.

---

Would you like me to sketch a **timeline diagram** showing two transactions running in parallel under different isolation levels (READ_COMMITTED vs REPEATABLE_READ vs SERIALIZABLE), so you can _see_ how the reads/writes differ?
Here’s a **Mermaid diagram** showing how different isolation levels affect two concurrent transactions reading and writing the same row:

```mermaid
sequenceDiagram
    participant T1 as Transaction 1
    participant T2 as Transaction 2
    participant DB as Database

    Note over T1,T2: Isolation = READ_UNCOMMITTED
    T1->>DB: Update row (not committed)
    T2->>DB: Read row (sees uncommitted change = dirty read)

    Note over T1,T2: Isolation = READ_COMMITTED
    T1->>DB: Update row (not committed)
    T2->>DB: Read row (sees old committed value)

    Note over T1,T2: Isolation = REPEATABLE_READ
    T1->>DB: Read row (value = 100)
    T2->>DB: Update row to 200 and commit
    T1->>DB: Read row again (still sees 100, repeatable)

    Note over T1,T2: Isolation = SERIALIZABLE
    T1->>DB: Read rows with condition
    T2->>DB: Insert new row (phantom)
    T1->>DB: Repeat query (phantom prevented, blocked until T2 finishes)
```

---

## ✅ What This Shows

- **READ_UNCOMMITTED** → dirty reads possible.
- **READ_COMMITTED** → only committed data visible.
- **REPEATABLE_READ** → same row read twice gives consistent result, but new rows (phantoms) can appear.
- **SERIALIZABLE** → strongest isolation, prevents phantoms by treating transactions as if sequential.

---

This diagram captures the **timeline of two transactions** under different isolation levels.

Would you like me to extend this into a **side‑by‑side comparison diagram** (flowchart style) showing how Spring Boot maps each isolation level to typical database defaults (MySQL vs PostgreSQL)? That would give you a clear cross‑DB perspective.