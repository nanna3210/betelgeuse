---
notion_page_id: 3f5db6aa-17a8-81f4-b826-f94de3375907
---
Excellent question 👍  
This is **the exact point** where multithreading _clicks_.

Let’s answer **very clearly**, **step-by-step**, and **contrast `wait()` vs `sleep()`** so you never forget it.

---

## 1️⃣ Why `wait()` MUST be called inside a `synchronized` block

### Rule (JVM enforced)

```text
Calling wait() without owning the object's monitor
→ IllegalMonitorStateException
```

### Why does this rule exist?

Because **`wait()` works on an OBJECT’S LOCK (monitor)**.

---

### 🔍 What `wait()` actually does (internally)

When a thread calls:

```java
obj.wait();
```

The JVM must do **two atomic operations**:

1️⃣ **Release the lock of `obj`**  
2️⃣ **Put the thread into WAITING state**

👉 Releasing a lock you do not own is illegal.

That’s why:

```java
synchronized(obj) {
    obj.wait(); // ✅ legal
}
```

But:

```java
obj.wait(); // ❌ IllegalMonitorStateException
```

---

### 🧠 Key idea

> **You can only release a lock that you already own.**

---

## 2️⃣ What happens if wait() was allowed outside synchronized?

Imagine this (hypothetical):

```java
obj.wait(); // no synchronized
```

Questions JVM cannot answer safely:

- Which thread owns the lock?
    
- Should the lock be released?
    
- What if another thread modifies obj simultaneously?
    

💥 Chaos and race conditions.

So Java **forces correctness** at runtime.

---

## 3️⃣ Why `sleep()` does NOT need synchronized

### What `sleep()` does:

```java
Thread.sleep(1000);
```

- Pauses **current thread**
    
- Does **NOT touch any object**
    
- Does **NOT release any lock**
    
- Just tells OS scheduler:
    
    > “Don’t schedule me for 1 second”
    

So:

```java
Thread.sleep()
```

✔ No object  
✔ No monitor  
✔ No lock ownership required

---

## 4️⃣ Side-by-side comparison (very important)

|Feature|`wait()`|`sleep()`|
|---|---|---|
|Belongs to|`Object`|`Thread`|
|Needs synchronized|✅ Yes|❌ No|
|Releases lock|✅ Yes|❌ No|
|Used for|Coordination|Delay|
|Who wakes it|`notify/notifyAll`|Time|
|Exception|IllegalMonitorStateException|InterruptedException|

---

## 5️⃣ Example showing WHY synchronized is needed for wait()

### ❌ Wrong code (runtime error)

```java
public void withdraw(int amount) {
    if (amount > balance) {
        wait(); // ❌ IllegalMonitorStateException
    }
}
```

Because:

- Thread does NOT own `this` lock
    

---

### ✅ Correct code

```java
public synchronized void withdraw(int amount) {
    while (amount > balance) {
        wait(); // ✅ releases lock & waits
    }
}
```

---

## 6️⃣ sleep() inside synchronized (danger example)

```java
synchronized (account) {
    Thread.sleep(5000);
}
```

🔴 Lock is still held for 5 seconds  
🔴 Other threads are BLOCKED  
🔴 Bad for concurrency

---

## 7️⃣ wait() inside synchronized (correct coordination)

```java
synchronized (account) {
    account.wait();
}
```

🟢 Lock is released  
🟢 Other threads can enter  
🟢 Proper cooperation

---

## 8️⃣ JVM thread states (important)

### wait()

```
RUNNING → WAITING → BLOCKED → RUNNING
```

### sleep()

```
RUNNING → TIMED_WAITING → RUNNING
```

No BLOCKED phase in sleep unless lock contention exists.

---

## 🔑 Interview-ready answer (perfect)

> **`wait()` must be called inside a synchronized block because it releases the object's monitor, and only a thread that owns the monitor can release it. `sleep()` does not interact with object monitors or locks, so it does not require synchronization.**

---

## 🧠 Memory trick (never forget)

> **WAIT = With Lock → release it**  
> **SLEEP = Pause only → keep locks**

---

If you want next:

- Why `notify()` also needs synchronized
    
- Difference between `WAITING` and `BLOCKED`
    
- What happens on `InterruptedException`
    
- Rewrite with `Condition.await()`
    

Just say 👍