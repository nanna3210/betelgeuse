---
notion_page_id: 3f5db6aa-17a8-8194-b161-dbc8356017ee
---
Yes — after the **last line of `run()` finishes**, the thread **enters the `TERMINATED` (dead) state**.  
And **no**, from that state **you can never start the same thread again**.

Let’s explain this clearly and formally.

---

## 1️⃣ What happens when `run()` ends?

```java
class MyThread extends Thread {
    public void run() {
        System.out.println("Running...");
    }
}
```

Execution flow:

```
NEW → RUNNABLE → (RUNNING / WAITING / BLOCKED) → TERMINATED
```

- As soon as the **last statement of `run()` executes**
    
- Or an **uncaught exception** occurs
    
- JVM marks the thread as **TERMINATED (dead)**
    

---

## 2️⃣ What does TERMINATED (dead) mean?

- Thread’s execution is **completely finished**
    
- Native OS thread is **destroyed**
    
- JVM releases thread resources
    
- Thread object remains, but **cannot be reused**
    

---

## 3️⃣ Can we restart a dead thread? ❌ NO

```java
MyThread t = new MyThread();
t.start();   // ✅ OK
t.start();   // ❌ IllegalThreadStateException
```

Same happens if you try after completion:

```java
t.start();   // ❌ IllegalThreadStateException
```

📌 **Once terminated, always terminated**

---

## 4️⃣ Why Java forbids restarting a thread?

### 🔴 Technical reasons

- OS thread cannot be restarted once destroyed
    
- Thread stack no longer exists
    
- JVM invariants would break
    

### 🟢 Design reasons

- Prevents unpredictable behavior
    
- Ensures simple, safe lifecycle model
    

---

## 5️⃣ Important distinction (common confusion)

|Action|Allowed?|
|---|---|
|Call `run()` again|✅ Yes (normal method call)|
|Call `start()` again|❌ No|
|Create new Thread object|✅ Yes|

Example:

```java
t.run();   // just a method call
```

But:

```java
new MyThread().start(); // correct way
```

---

## 6️⃣ Correct way to “run again”

Create a **new Thread instance**:

```java
Runnable task = () -> System.out.println("Hello");

new Thread(task).start();
new Thread(task).start(); // OK
```

---

## 7️⃣ Thread.State enum clarity

```java
TERMINATED
```

This state is:

- Final
    
- Irreversible
    

No transition out of it exists.

---

## 🔑 Interview-ready final answer

> **After the `run()` method completes, a thread enters the TERMINATED (dead) state. A thread in this state cannot be restarted; attempting to call `start()` again throws `IllegalThreadStateException`. To execute again, a new Thread object must be created.**

---

## 🧠 One-line intuition

> A thread is like a matchstick — **once burnt, it cannot be relit**.

---

If you want next:

- Difference between TERMINATED and WAITING
    
- What happens on uncaught exceptions
    
- Why thread pools reuse threads safely
    
- How `ExecutorService` avoids thread recreation cost
    

Just say 👍