---
notion_page_id: 3f5db6aa-17a8-81e5-a28e-d3a2bf14a183
---
Love this — perfect topic for an Obsidian knowledge vault 📚  
Here’s a clean **Obsidian note** you can paste directly.

---

# 🧊 Immutability in Multithreading (Java)

## 🔥 Core Idea

> **Immutable objects are thread-safe by design** because their state never changes after creation.

Instead of modifying shared objects, threads create **new versions** of objects.

---

## ❌ Problem: Mutable Shared State

When multiple threads modify the same object, **race conditions** occur.

Example of a **mutable** class:

```java
class BankAccount {
    private int balance;

    public BankAccount(int balance) {
        this.balance = balance;
    }

    public void deposit(int amount) {
        balance = balance + amount; // NOT thread-safe
    }

    public int getBalance() {
        return balance;
    }
}
```

Two threads updating `balance` at the same time can overwrite each other’s updates.

---

## ✅ Solution: Make the Object Immutable

```java
final class BankAccount {
    private final int balance;

    public BankAccount(int balance) {
        this.balance = balance;
    }

    public int getBalance() {
        return balance;
    }

    public BankAccount deposit(int amount) {
        return new BankAccount(this.balance + amount);
    }
}
```

### Key Points

- `final` class → cannot be subclassed
    
- `final` fields → cannot change after creation
    
- No setters
    
- Methods return **new objects** instead of modifying state
    

---

## 🧪 Multithreading Example

```java
BankAccount initial = new BankAccount(1000);

Runnable task = () -> {
    BankAccount localAccount = initial;

    for (int i = 0; i < 1000; i++) {
        localAccount = localAccount.deposit(1);
    }

    System.out.println(Thread.currentThread().getName()
            + " final balance: " + localAccount.getBalance());
};
```

---

## 🧠 Dry Run (Step-by-Step)

### Step 1

```
initial → BankAccount(balance = 1000)
```

### Step 2 — Thread starts

Each thread creates its own reference:

```
localAccount → initial (balance 1000)
```

### Step 3 — First deposit

```
localAccount.deposit(1)
→ new BankAccount(1001)
localAccount now points to new object
```

Original object is unchanged.

### Step 4 — Loop continues

Each iteration creates a **new object**:

```
1000 → 1001 → 1002 → ... → 2000
```

Each thread builds its **own chain of objects**.

### Step 5 — Final Output

```
Thread-1 final balance: 2000
Thread-2 final balance: 2000
```

No shared mutation → No race condition ✅

---

## 🧩 Memory Visualization

```mermaid
flowchart LR

subgraph Thread 1
A1[1000] --> B1[1001] --> C1[1002] --> D1[... ] --> E1[2000]
end

subgraph Thread 2
A2[1000] --> B2[1001] --> C2[1002] --> D2[... ] --> E2[2000]
end

A1 -. initial .-> A2
```

Both threads start from the same immutable object but create separate versions.

---

## ⚖️ Mutable vs Immutable in Multithreading

|Mutable Objects|Immutable Objects|
|---|---|
|Shared state|No shared mutation|
|Race conditions|Thread-safe by design|
|Needs synchronization|No locks required internally|
|Hard to debug|Predictable behavior|

---

## 🧠 Key Insight

> **Immutability removes the need for synchronization inside the object.**  
> State changes happen by replacing references, not modifying existing objects.

---

## 🏁 Interview One-Liner

> Immutable objects are inherently thread-safe because their state cannot change, preventing race conditions without requiring synchronization.

---

Want a second note on **how systems manage the “latest version” of immutable state** (event sourcing / CAS patterns)?