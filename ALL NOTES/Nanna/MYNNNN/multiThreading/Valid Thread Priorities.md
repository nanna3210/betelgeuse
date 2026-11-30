---
notion_page_id: 3f5db6aa-17a8-8130-b08a-ce5e5002e886
---
No, you **cannot set a thread priority as `34`** in Java.

---

## 🎯 Valid Thread Priorities in Java

Java thread priorities must be **between 1 and 10**, inclusive.

|Constant|Value|Meaning|
|---|---|---|
|`Thread.MIN_PRIORITY`|`1`|Lowest priority|
|`Thread.NORM_PRIORITY`|`5`|Default priority|
|`Thread.MAX_PRIORITY`|`10`|Highest priority|

---

## 🚫 What happens if you set `thread.setPriority(34)`?

```java
Thread t = new Thread();
t.setPriority(34);  // ❌ IllegalArgumentException
```

🔴 **Runtime exception:**

```
Exception in thread "main" java.lang.IllegalArgumentException: Priority: 34
```

The JVM throws an `IllegalArgumentException` if the priority is **outside the valid range (1–10)**.

---

## ✅ Correct usage example:

```java
Thread t = new Thread(() -> {
    System.out.println("Running...");
});

t.setPriority(Thread.MAX_PRIORITY);  // sets priority to 10
t.start();
```

---

## 🔍 Note:

- Thread priority is **a suggestion** to the OS thread scheduler.
    
- Many modern JVMs and OS schedulers **do not strictly honor Java thread priorities**, especially on platforms like Linux.
    

---

### ✅ Summary

- ✅ Valid: `1` to `10`
    
- ❌ Invalid: anything outside this range (e.g., `0`, `11`, `34`) → throws `IllegalArgumentException`
    

Let me know if you want a practical demo of threads with different priorities.