---
notion_page_id: 3f5db6aa-17a8-81e9-99e7-dec5c45fd4c3
---
This code is from **`java.lang.Thread` internals** and its purpose is **auto-numbering threads** when no name is explicitly provided.

Let’s break it down **cleanly and precisely**, and then answer **why it is `static`**.

---

## 📌 Code (for reference)

```java
/* For autonumbering anonymous threads. */
private static int threadInitNumber;

private static synchronized int nextThreadNum() {
    return threadInitNumber++;
}
```

---

## 1️⃣ Purpose of this code

👉 **To generate unique default thread names**

When you create a thread **without giving a name**:

```java
new Thread().start();
new Thread().start();
```

Java automatically assigns names like:

```
Thread-0
Thread-1
Thread-2
```

That **numbering** comes from this code.

---

## 2️⃣ Where it is used internally

Inside the `Thread` constructor (simplified):

```java
this.name = "Thread-" + nextThreadNum();
```

So:

- First unnamed thread → `Thread-0`
    
- Next → `Thread-1`
    
- And so on…
    

---

## 3️⃣ Why is `threadInitNumber` **static**?

### 🔑 Because thread numbering must be **global**, not per object

If it were **non-static**:

```java
private int threadInitNumber; // ❌ wrong
```

Every `Thread` object would start counting from `0`:

```
Thread-0
Thread-0
Thread-0   ❌ duplicates
```

That would be confusing and useless.

### ✅ With `static`

- Shared across **all Thread instances**
    
- Ensures **unique numbering JVM-wide**
    

✔ One counter  
✔ Many threads

---

## 4️⃣ Why is `nextThreadNum()` synchronized?

Multiple threads can create threads **at the same time**:

```java
new Thread(() -> new Thread().start()).start();
```

Without synchronization:

```
Thread A reads counter = 5
Thread B reads counter = 5
Both create "Thread-5"  ❌
```

`synchronized` ensures:

- Atomic increment
    
- No duplicate names
    

---

## 5️⃣ Why the method is static (not instance)

```java
private static synchronized int nextThreadNum()
```

Because:

- It operates on a **static variable**
    
- It has nothing to do with a specific thread instance
    
- Lock is on **Thread.class**, not on `this`
    

✔ Correct design  
✔ Class-level responsibility

---

## 6️⃣ What lock is used here?

Since method is `static synchronized`:

```java
synchronized (Thread.class)
```

This guarantees:

- Only one thread can generate a new thread number at a time
    
- JVM-wide uniqueness
    

---

## 7️⃣ Design summary

|Aspect|Reason|
|---|---|
|`static int`|Global thread numbering|
|`synchronized`|Prevent duplicates|
|`static method`|Class-level behavior|
|Auto-generated names|Debugging & monitoring|

---

## 🔑 Interview-ready explanation

> **This code maintains a global, thread-safe counter used to auto-generate unique names for unnamed threads. It is static because the numbering must be shared across all Thread instances, and synchronized to prevent duplicate numbers in concurrent environments.**

---

## 🧠 Extra insight (advanced)

- Thread pools use **different naming strategies**
    
- Executors use `ThreadFactory`
    
- This counter is **only for anonymous threads**
    

If you want, I can next explain:

- Why thread pools don’t use this counter
    
- How `ThreadFactory` overrides naming
    
- Why thread names matter in debugging
    
- Why `AtomicInteger` is not used here
    

Just say 👍