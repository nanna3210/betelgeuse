---
notion_page_id: 3f5db6aa-17a8-8176-8c73-f7fb046d3bd9
---
A **race condition** is a bug in a **multithreaded program** that occurs when **two or more threads access shared data at the same time**, and the **final outcome depends on the order of execution** — which is **not predictable**.

---

## 🏃‍♂️💨 Why it's called a _race_?

Because **multiple threads "race"** to access or modify a shared variable, and:

- Whoever **gets there first wins**
    
- But the result may be **inconsistent, unexpected, or wrong**
    

---

## 🧠 Real-World Analogy

Imagine **two people withdrawing money** from the same bank account at the **same time**:

1. Both see ₹10,000
    
2. Both decide to withdraw ₹8,000
    
3. Both succeed (they don't see each other's transaction)
    
4. Final balance becomes ₹-6,000 (which shouldn't happen!)
    

Why? Because:

- They both **read the same initial state**
    
- Then **wrote conflicting results** without coordination
    

That’s a **race condition**.

---

## 👨‍💻 Code Example (in Java)

```java
public class Counter {
    private int count = 0;

    public void increment() {
        count++;
    }

    public int getCount() {
        return count;
    }
}
```

Now run this with 10 threads incrementing it 1000 times each:

```java
Counter counter = new Counter();

Runnable task = () -> {
    for (int i = 0; i < 1000; i++) {
        counter.increment();
    }
};

Thread[] threads = new Thread[10];
for (int i = 0; i < 10; i++) {
    threads[i] = new Thread(task);
    threads[i].start();
}
```

### ❌ Expected output: `10000`

### ⚠️ Actual output: something **less than 10000**

Because `count++` is **not atomic**. Multiple threads interfere.

---

## ✅ Fixing Race Conditions

|Approach|Example|
|---|---|
|**Synchronized block**|`synchronized` keyword in Java|
|**Atomic variables**|`AtomicInteger.incrementAndGet()`|
|**Locks**|`ReentrantLock`, `Semaphore`, etc.|
|**Thread-safe data structures**|`ConcurrentHashMap`, `CopyOnWriteArrayList`|
|**Immutable objects**|Prevent shared mutable state|

---

## 🧩 Summary

|Concept|Meaning|
|---|---|
|Race condition|Two threads access shared data concurrently without proper synchronization|
|Cause|Non-atomic read-modify-write operations|
|Result|Unpredictable or corrupted output|
|Fix|Use locks, synchronization, atomic types|

---

Would you like a step-by-step visual of how threads cause race conditions?