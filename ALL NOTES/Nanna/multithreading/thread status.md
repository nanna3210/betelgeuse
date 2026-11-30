---
notion_page_id: 3f5db6aa-17a8-8130-b199-e0c278cc8cbf
---
Ah 👍 now you are talking about the **REAL internal thing** — not `Thread.State`, but the **hidden `threadStatus` field inside `java.lang.Thread`** that causes  
👉 **`IllegalThreadStateException`**

This is **JVM-internals level knowledge**. Let’s go deep, but keep it clear.

---

# 🔍 What is the `threadStatus` variable?

Inside `java.lang.Thread`, there is an **internal field** (not part of public API):

```java
// from OpenJDK (simplified)
private volatile int threadStatus;
```

⚠️ **You cannot access this variable directly**  
⚠️ It is **NOT the same** as `Thread.State`

---

## 1️⃣ Why does `threadStatus` exist?

It exists to enforce **thread lifecycle rules**, mainly:

> **A thread can be started only once**

The JVM uses `threadStatus` to track:

- NEW
    
- STARTED
    
- RUNNING
    
- TERMINATED  
    (at a **much lower level** than `Thread.State`)
    

---

## 2️⃣ Where does `IllegalThreadStateException` come from?

This exception is thrown **because of `threadStatus`**, not `Thread.State`.

### Source (simplified from OpenJDK)

```java
public synchronized void start() {
    if (threadStatus != 0)
        throw new IllegalThreadStateException();
    start0(); // native call
}
```

### Meaning

|`threadStatus`|Meaning|
|---|---|
|`0`|NEW (never started)|
|`!= 0`|Already started OR finished|

So:

```java
thread.start(); // OK
thread.start(); // ❌ IllegalThreadStateException
```

---

## 3️⃣ Important: `Thread.State` ≠ `threadStatus`

|Thread.State (public)|threadStatus (internal)|
|---|---|
|Enum|int bitmask|
|Readable|JVM-only|
|For monitoring|For lifecycle enforcement|
|Can go back & forth|Monotonic (only forward)|

---

## 4️⃣ Why can’t we see `threadStatus`?

Because:

- It is **JVM + OS dependent**
    
- It changes very fast
    
- Exposing it would break portability
    

Java deliberately exposes **only a safe abstraction** (`Thread.State`).

---

## 5️⃣ Why `threadStatus` is NOT reset after termination?

This answers a very common confusion 👇

```java
Thread t = new Thread(() -> {});
t.start();
t.join();
t.start(); // ❌ IllegalThreadStateException
```

Why?

Because internally:

```
threadStatus: 0  →  STARTED  →  TERMINATED
```

🚫 It **never goes back to 0**

This prevents:

- Reusing thread stacks
    
- Corrupting native resources
    
- OS-level thread reuse bugs
    

---

## 6️⃣ Can a thread ever go back to NEW?

❌ **NO — NEVER**

Threads are **one-shot objects**.

This is why **thread pools exist**:

- Threads are reused
    
- Thread _objects_ are not restarted
    
- Tasks are reused instead
    

---

## 7️⃣ Internal States vs Public States (Mapping)

Very roughly:

|Internal (`threadStatus`)|Public (`Thread.State`)|
|---|---|
|0|NEW|
|RUNNING|RUNNABLE|
|WAIT|WAITING|
|SLEEP|TIMED_WAITING|
|BLOCKED|BLOCKED|
|DEAD|TERMINATED|

But ⚠️ mapping is **not 1–1**.

---

## 8️⃣ Can reflection access `threadStatus`?

Technically? Maybe.  
Practically? **DON’T**.

```java
Field f = Thread.class.getDeclaredField("threadStatus");
f.setAccessible(true); // ❌ unsafe, JVM dependent
```

🚨 This can break across Java versions and is forbidden in modern JVMs.

---

## 9️⃣ Interview-Level Explanation (Perfect Answer)

> **`IllegalThreadStateException` occurs because the JVM tracks thread lifecycle using an internal `threadStatus` field. Once a thread is started, this status changes permanently, preventing the thread from being started again.**

This answer shows **deep JVM understanding**.

---

## 🔥 Key Takeaways (MEMORIZE)

- `threadStatus` is **internal**, not accessible
    
- It is an **int bitmask**, not an enum
    
- It enforces **start-once-only**
    
- It is the **real reason** for `IllegalThreadStateException`
    
- `Thread.State` is just a **safe view**
    

---

## 🧠 Mental Model

> **Thread objects are disposable.  
> Tasks are reusable.  
> Thread pools exist because of `threadStatus`.**

---

If you want next, I can:

- Show actual OpenJDK source code
    
- Explain native `start0()` call
    
- Show how OS threads map to JVM threads
    
- Explain why thread reuse is impossible but task reuse is safe
    

Just say 👍