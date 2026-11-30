---
notion_page_id: 3f5db6aa-17a8-8181-8eaa-e2f77d89d12f
---
Using **`unlock()` inside a `finally` block** is a **must-follow rule** when working with Java locks. Here’s **why**, **how**, and **what goes wrong if you don’t**—with clear, real examples.

---

## 🔑 Golden Rule

> **If you `lock()`, you must `unlock()` in `finally`. Always.**

---

## 1️⃣ Why `unlock()` MUST be in `finally`

Because **anything can go wrong** between `lock()` and `unlock()`:

- Runtime exception
    
- Checked exception
    
- `return` statement
    
- Business validation failure
    

If `unlock()` is skipped → **deadlock** → other threads wait forever.

---

## 2️⃣ ❌ Wrong Way (Very Dangerous)

```java
lock.lock();
doBusinessLogic();   // may throw exception
lock.unlock();       // may NEVER execute
```

### What goes wrong?

If `doBusinessLogic()` throws an exception:

- `unlock()` is skipped
    
- Lock remains held
    
- Other threads are **blocked forever**
    

---

## 3️⃣ ✅ Correct Way (ALWAYS DO THIS)

```java
lock.lock();
try {
    doBusinessLogic();
} finally {
    lock.unlock();
}
```

### Why this works

- `finally` **always executes**
    
- Even if:
    
    - exception occurs
        
    - return happens
        
    - method exits early
        

---

## 4️⃣ Real Spring Boot Example (In-Memory Cache)

```java
@Service
public class CacheService {

    private final ReadWriteLock lock = new ReentrantReadWriteLock();
    private final Map<String, String> cache = new HashMap<>();

    public String read(String key) {
        lock.readLock().lock();
        try {
            return cache.get(key);
        } finally {
            lock.readLock().unlock();
        }
    }

    public void write(String key, String value) {
        lock.writeLock().lock();
        try {
            cache.put(key, value);
        } finally {
            lock.writeLock().unlock();
        }
    }
}
```

✔ Safe  
✔ No deadlocks  
✔ Production-ready

---

## 5️⃣ What About `return` Inside `try`?

Still safe 👇

```java
lock.lock();
try {
    return calculateResult();
} finally {
    lock.unlock();   // STILL EXECUTES
}
```

Java guarantees `finally` runs **before** method exits.

---

## 6️⃣ `tryLock()` Case (Important Edge Case)

When using `tryLock()`, unlock **only if lock was acquired**.

```java
if (lock.tryLock()) {
    try {
        doWork();
    } finally {
        lock.unlock();
    }
}
```

❌ Don’t do this:

```java
lock.tryLock();
try {
    doWork();
} finally {
    lock.unlock(); // may throw IllegalMonitorStateException
}
```

---

## 7️⃣ `synchronized` vs `Lock`

|Feature|`synchronized`|`Lock`|
|---|---|---|
|Auto release|✅ Yes|❌ No|
|Needs finally|❌ No|✅ Yes|
|tryLock|❌ No|✅ Yes|
|Fairness|❌ No|✅ Yes|

👉 Because `Lock` is **manual**, `finally` is mandatory.

---

## 8️⃣ Common Mistakes ❌

- Unlocking inside `try`
    
- Multiple `unlock()` calls
    
- Forgetting unlock on exception
    
- Unlocking without owning the lock
    

---

## 9️⃣ Mental Model (Remember This)

> **Lock = manual resource**  
> **finally = safety belt**

Just like:

```java
try (Connection c = ds.getConnection()) { }
```

Locks need **explicit release**.

---

## ✅ Final One-Line Answer

**`unlock()` must always be placed in a `finally` block to guarantee lock release even when exceptions, returns, or failures occur—preventing deadlocks and thread starvation.**

If you want, I can also show:

- Deadlock demo without `finally`
    
- `ReadWriteLock` pitfalls
    
- `StampedLock` best practices
    
- How to debug lock issues
    

Just say 👍