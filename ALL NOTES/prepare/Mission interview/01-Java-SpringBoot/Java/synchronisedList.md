---
notion_page_id: 3f5db6aa-17a8-81be-8acb-d055cc0eb910
---
Excellent and **very important** question, Nanna! 🧠

You're absolutely right:

> In a `Collections.synchronizedList(...)`, **all operations are synchronized** — **except iteration**.

Let’s break it down and understand **why iteration isn't synchronized by default**, and what you should do about it.

---

## 🧩 Why Iteration on `synchronizedList` Is Not Automatically Thread-Safe?

### ✅ 1. What `Collections.synchronizedList()` Does

```java
List<String> list = Collections.synchronizedList(new ArrayList<>());
```

- This wraps your list in a **synchronized wrapper**.
    
- So all method calls like `add()`, `remove()`, `get()` etc. are **internally synchronized** using a lock.
    

✅ Example:

```java
public E get(int index) {
    synchronized (mutex) {
        return list.get(index);
    }
}
```

---

### ❗ But `iterator()` is not synchronized:

```java
public Iterator<E> iterator() {
    return list.iterator();  // No synchronization here!
}
```

That means: **you're getting a raw iterator** to a list that might be modified concurrently.

---

## 💥 Why This Is a Problem

Iterators are **fail-fast** — if they detect the list has changed during iteration, they throw:

> ❌ `ConcurrentModificationException`

Even if the list is a synchronized one, the **iterator itself isn’t protected**.

---

## 🔒 Solution: **Manual Synchronization During Iteration**

To safely iterate:

```java
List<String> list = Collections.synchronizedList(new ArrayList<>());

// Add items somewhere else in threads

synchronized (list) {  // 🔐 lock the list while iterating
    Iterator<String> it = list.iterator();
    while (it.hasNext()) {
        System.out.println(it.next());
    }
}
```

---

## 🧠 Why Not Auto-Sync Iterator?

Java designers **did not auto-synchronize** iterator to give **flexibility and performance**:

- You might want to **batch-lock** across multiple operations (not lock on every `next()`).
    
- Avoid **deadlocks** or **contention** for read-heavy use cases.
    

So they give **you control** to decide when to lock.

---

## ✅ TL;DR Summary

|Aspect|SynchronizedList|
|---|---|
|`add()`, `remove()`, `get()`|✅ Thread-safe (synchronized)|
|`iterator()`|❌ Not thread-safe|
|Fix for iteration|`synchronized(list) { ... }`|
|Reason|Performance + explicit locking|

---

Let me know if you'd like to test it with a multithreaded example that **throws `ConcurrentModificationException`** vs a version that’s safe!