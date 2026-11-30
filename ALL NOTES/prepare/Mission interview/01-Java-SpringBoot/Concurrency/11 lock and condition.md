---
notion_page_id: 3f5db6aa-17a8-8125-a3b6-f59b366e926d
---
# Lock and Condition in Java — The Real Purpose

Most developers learn:

```java
synchronized
wait()
notify()
```

But Java provides a more flexible way:

```java
Lock
Condition
```

from:

```java
java.util.concurrent.locks
```

---

# What Problem Does Condition Solve?

Imagine a restaurant.

### Actors

- Customer → wants food
    
- Chef → prepares food
    

If food is not ready:

```java
customer.wait()
```

When food becomes ready:

```java
chef.notify()
```

This is the old way.

With `Lock` and `Condition`:

```java
customer.await()
chef.signal()
```

Much cleaner and more powerful.

---

# Real Life Diagram

```mermaid
flowchart LR

A[Customer Thread] --> B{Food Ready?}

B -- No --> C[Condition.await]
C --> D[Waiting Queue]

E[Chef Thread] --> F[Cook Food]
F --> G[Condition.signal]

G --> D

D --> H[Customer Wakes Up]
H --> I[Eat Food]
```

---

# Basic Components

## Lock

Controls access to shared resource.

```java
Lock lock = new ReentrantLock();
```

Think:

> Only one thread can enter the room.

---

## Condition

Waiting room attached to a Lock.

```java
Condition condition = lock.newCondition();
```

Think:

> Thread waits here until someone wakes it up.

---

# Example 1: Producer Consumer

---

## Shared Box

```java
class FoodBox {

    private String food;
    private boolean available = false;

    private Lock lock = new ReentrantLock();

    private Condition foodAvailable =
            lock.newCondition();

    public void produce(String item)
            throws InterruptedException {

        lock.lock();

        try {

            while (available) {
                foodAvailable.await();
            }

            food = item;
            available = true;

            System.out.println(
                    "Produced : " + item);

            foodAvailable.signal();

        } finally {
            lock.unlock();
        }
    }

    public void consume()
            throws InterruptedException {

        lock.lock();

        try {

            while (!available) {
                foodAvailable.await();
            }

            System.out.println(
                    "Consumed : " + food);

            available = false;

            foodAvailable.signal();

        } finally {
            lock.unlock();
        }
    }
}
```

---

## Producer Thread

```java
class Producer extends Thread {

    private FoodBox box;

    Producer(FoodBox box) {
        this.box = box;
    }

    public void run() {

        try {

            box.produce("Pizza");

        } catch (Exception e) {
        }
    }
}
```

---

## Consumer Thread

```java
class Consumer extends Thread {

    private FoodBox box;

    Consumer(FoodBox box) {
        this.box = box;
    }

    public void run() {

        try {

            box.consume();

        } catch (Exception e) {
        }
    }
}
```

---

## Main

```java
public class Demo {

    public static void main(String[] args) {

        FoodBox box = new FoodBox();

        new Consumer(box).start();

        Thread.sleep(2000);

        new Producer(box).start();
    }
}
```

---

# Execution Flow

### Step 1

Consumer starts

```java
consume()
```

Food not available:

```java
while(!available)
```

TRUE

So:

```java
await()
```

Consumer sleeps.

---

### Step 2

Producer starts

```java
produce("Pizza")
```

Sets:

```java
available=true
```

Then:

```java
signal()
```

---

### Step 3

Consumer wakes up.

Consumes pizza.

Program ends.

---

# Internal Working

```mermaid
sequenceDiagram

participant Consumer
participant Lock
participant Condition
participant Producer

Consumer->>Lock: lock()

Consumer->>Condition: await()

Condition-->>Consumer: Sleep

Producer->>Lock: lock()

Producer->>Producer: Create Food

Producer->>Condition: signal()

Condition-->>Consumer: Wake Up

Consumer->>Consumer: Consume Food

Consumer->>Lock: unlock()
```

---

# Why Not Just Use synchronized?

### synchronized

```java
synchronized(obj){
}
```

Only one waiting queue.

```java
wait()
notify()
```

---

### Lock + Condition

Can have multiple waiting queues.

```java
Lock lock = new ReentrantLock();

Condition notFull =
        lock.newCondition();

Condition notEmpty =
        lock.newCondition();
```

This is impossible with plain `wait()/notify()`.

---

# Real Producer Consumer Design

```java
Condition notFull;
Condition notEmpty;
```

### Producer

If queue full:

```java
notFull.await();
```

---

### Consumer

If queue empty:

```java
notEmpty.await();
```

---

### Producer after adding item

```java
notEmpty.signal();
```

---

### Consumer after removing item

```java
notFull.signal();
```

Diagram:

```mermaid
flowchart LR

P[Producer]

NF[notFull Queue]

NE[notEmpty Queue]

C[Consumer]

P --> NF

NF --> P

C --> NE

NE --> C
```

---

# Interview Answer

### What is Lock?

A `Lock` is an explicit synchronization mechanism that provides more control than `synchronized`. It allows features like:

- tryLock()
    
- interruptible locking
    
- fairness policy
    
- multiple conditions
    

---

### What is Condition?

A `Condition` is similar to `Object.wait()`, `notify()`, and `notifyAll()`, but works with a `Lock`. It allows threads to wait (`await()`) and be notified (`signal()`) using multiple independent waiting queues.

---

# Common & Tricky Interview Questions

### Q1. Can await() be called without acquiring lock?

❌ No.

```java
condition.await();
```

without:

```java
lock.lock();
```

throws:

```java
IllegalMonitorStateException
```

---

### Q2. Does await() release the lock?

✅ Yes.

```java
condition.await();
```

1. Releases lock
    
2. Goes to waiting queue
    
3. Sleeps
    

When signaled:

1. Reacquires lock
    
2. Continues execution
    

---

### Q3. Difference between await() and sleep()?

|await()|sleep()|
|---|---|
|Releases lock|Does not release lock|
|Needs Condition|No Condition needed|
|Wakes using signal()|Wakes after timeout|

---

### Q4. Difference between signal() and signalAll()?

```java
signal()
```

Wakes one waiting thread.

```java
signalAll()
```

Wakes all waiting threads.

---

# Easy Memory Trick

Think of:

```text
Lock
  ↓
Door Key

Condition
  ↓
Waiting Room

await()
  ↓
Go sit in waiting room

signal()
  ↓
Call next person from waiting room
```

So the relationship is:

```text
ReentrantLock
      |
      +---- Condition
                |
                +---- await()
                +---- signal()
                +---- signalAll()
```

This pattern is heavily used inside Java concurrent utilities such as ArrayBlockingQueue, LinkedBlockingQueue, and thread-pool implementations.

## `ReentrantLock` + `Condition` — Full Example

This example shows a **bank account** where a withdrawer waits until enough money is deposited. It uses `ReentrantLock` for mutual exclusion and `Condition` for waiting/signaling.

### The Complete Code

```java
import java.util.concurrent.locks.Condition;
import java.util.concurrent.locks.ReentrantLock;

public class BankAccount {
    private final ReentrantLock lock = new ReentrantLock();
    private final Condition sufficientFunds = lock.newCondition();
    private double balance;

    public BankAccount(double initialBalance) {
        this.balance = initialBalance;
    }

    // ─────────────────────────────────────────────
    // WITHDRAW: waits until balance is sufficient
    // ─────────────────────────────────────────────
    public void withdraw(double amount) throws InterruptedException {
        lock.lock();
        try {
            while (balance < amount) {
                System.out.printf("[%s] Insufficient funds (balance=%.2f, need=%.2f), waiting...%n",
                        Thread.currentThread().getName(), balance, amount);
                sufficientFunds.await();   // releases lock + sleeps
            }
            balance -= amount;
            System.out.printf("[%s] Withdrew %.2f → balance=%.2f%n",
                    Thread.currentThread().getName(), amount, balance);
        } finally {
            lock.unlock();
        }
    }

    // ─────────────────────────────────────────────
    // DEPOSIT: adds money and wakes waiting withdrawers
    // ─────────────────────────────────────────────
    public void deposit(double amount) {
        lock.lock();
        try {
            balance += amount;
            System.out.printf("[%s] Deposited %.2f → balance=%.2f%n",
                    Thread.currentThread().getName(), amount, balance);
            sufficientFunds.signalAll();   // wake all waiting withdrawers
        } finally {
            lock.unlock();
        }
    }

    public double getBalance() {
        lock.lock();
        try {
            return balance;
        } finally {
            lock.unlock();
        }
    }
}
```

### The Demo

```java
public class BankDemo {
    public static void main(String[] args) throws InterruptedException {
        BankAccount account = new BankAccount(50);   // start with 50

        // Withdrawer wants 80 — not enough, so it waits
        Thread w1 = new Thread(() -> {
            try {
                account.withdraw(80);
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
            }
        }, "Withdrawer-1");

        w1.start();
        Thread.sleep(500);   // let withdrawer block on insufficient funds

        // Depositor adds 100 — wakes the withdrawer
        Thread d1 = new Thread(() -> account.deposit(100), "Depositor-1");
        d1.start();

        w1.join();
        d1.join();
        System.out.println("Final balance: " + account.getBalance());
    }
}
```

### Expected Output

```
[Withdrawer-1] Insufficient funds (balance=50.00, need=80.00), waiting...
[Depositor-1] Deposited 100.00 → balance=150.00
[Withdrawer-1] Withdrew 80.00 → balance=70.00
Final balance: 70.0
```

### How It Works — Step by Step

**Step 1 — Withdrawer acquires the lock and checks the condition**

```java
lock.lock();                          // Withdrawer holds the lock
while (balance < amount) {            // 50 < 80 → true
    sufficientFunds.await();          // releases lock + sleeps
}
```

`await()` does three things **atomically**:
1. **Releases the lock** (so the depositor can acquire it)
2. **Puts the thread to sleep** in the condition's wait set
3. When signaled, **re-acquires the lock** before returning

**Step 2 — Depositor acquires the lock and deposits**

```java
lock.lock();                          // Depositor now holds the lock
balance += amount;                    // 50 + 100 = 150
sufficientFunds.signalAll();          // wake all withdrawers
lock.unlock();
```

**Step 3 — Withdrawer wakes up and re-checks**

```java
// await() returns — lock re-acquired
while (balance < amount) {            // 150 < 80 → false → exit loop
    ...
}
balance -= amount;                    // 150 - 80 = 70
```

The **`while` loop is critical** — after waking, the condition is **re-checked**. If another withdrawer had taken the money first, the condition might be false again, and the thread would go back to sleep.

### The Sequence Diagram

```mermaid
sequenceDiagram
    participant W as Withdrawer-1
    participant L as Lock
    participant C as sufficientFunds Condition
    participant D as Depositor-1

    W->>L: lock.lock() ✅
    W->>W: while (50 < 80) → true
    W->>C: sufficientFunds.await()
    Note over W: releases lock + sleeps
    Note over C: Withdrawer in wait set

    D->>L: lock.lock() ✅ (lock was released)
    D->>D: balance = 150
    D->>C: sufficientFunds.signalAll()
    Note over C: move waiter to lock queue
    D->>L: lock.unlock()

    L-->>W: re-acquire lock, await() returns
    W->>W: while (150 < 80) → false
    W->>W: balance = 70
    W->>L: lock.unlock()
```

### The Three Rules

| Rule | Why |
|---|---|
| **`await()` in a `while` loop, not `if`** | After waking, the condition may be false again — must re-check |
| **`lock()` / `unlock()` in `try/finally`** | Prevents lock leak if an exception is thrown |
| **`signalAll()` not `signal()`** | Waking one thread may wake one whose condition still fails — `signalAll()` gives everyone a chance to re-check |

### `Condition` vs `wait/notify`

| | `wait/notify` | `Condition` |
|---|---|---|
| Bound to | `synchronized` | `ReentrantLock` |
| Multiple wait sets | ❌ One per object | ✅ Many per lock |
| Wake precision | `notifyAll()` wakes everyone | `signal()` wakes one specific condition |
| Timeout | `wait(timeout)` | `await(timeout, unit)` |

`Condition` is more powerful because you can have **separate conditions** for different wait reasons (e.g., `notEmpty` for consumers, `notFull` for producers) — so a signal wakes **only the threads that care**.

### One-Sentence Summary

**This example shows a bank account where a withdrawer calls `await()` on a `sufficientFunds` condition when the balance is too low, and a depositor calls `signalAll()` after adding money — `await()` releases the lock so the depositor can run, the `while` loop re-checks the balance after waking, and `try/finally` guarantees the lock is always released.**