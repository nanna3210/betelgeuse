---
notion_page_id: 3f5db6aa-17a8-81a0-b4ec-f266016bdc73
---
Perfect, Nav — let’s walk through **all the major Singleton implementation styles** you listed, and I’ll generate diagrams for each so you can see the differences visually.

---

## 1️⃣ Lazy Loading (Single‑Threaded)

```java
public class Singleton {
    private static Singleton instance;
    private Singleton() {}
    public static Singleton getInstance() {
        if (instance == null) {
            instance = new Singleton(); // created only when first called
        }
        return instance;
    }
}
```

```mermaid
classDiagram
    class Singleton {
        -static Singleton instance
        -Singleton()
        +static Singleton getInstance()
    }
    note for Singleton "Lazy init, but not thread-safe"
```

---

## 2️⃣ Eager Loading (Single‑Threaded)

```java
public class Singleton {
    private static final Singleton instance = new Singleton();
    private Singleton() {}
    public static Singleton getInstance() {
        return instance;
    }
}
```

```mermaid
classDiagram
    class Singleton {
        -static final Singleton instance
        -Singleton()
        +static Singleton getInstance()
    }
    note for Singleton "Instance created at class load time"
```

---

## 3️⃣ Lazy Loaded (Multi‑Threaded, `synchronized` on Method)

```java
public class Singleton {
    private static Singleton instance;
    private Singleton() {}
    public static synchronized Singleton getInstance() {
        if (instance == null) {
            instance = new Singleton();
        }
        return instance;
    }
}
```

```mermaid
classDiagram
    class Singleton {
        -static Singleton instance
        -Singleton()
        +static synchronized Singleton getInstance()
    }
    note for Singleton "Thread-safe, but slow due to lock on every call"
```

---

## 4️⃣ Lazy Loaded (Multi‑Threaded, `synchronized` Block)

```java
public class Singleton {
    private static Singleton instance;
    private Singleton() {}
    public static Singleton getInstance() {
        if (instance == null) {
            synchronized (Singleton.class) {
                instance = new Singleton();
            }
        }
        return instance;
    }
}
```

```mermaid
classDiagram
    class Singleton {
        -static Singleton instance
        -Singleton()
        +static Singleton getInstance()
    }
    note for Singleton "Lock only inside block, but still risk of multiple threads entering outer if"
```

---

## 5️⃣ Problem Without Double‑Checked Locking (Important)

- Multiple threads can pass the first `if (instance == null)` check simultaneously.
- Both enter the synchronized block and create **two different instances**.
- Breaks the Singleton guarantee.

```mermaid
sequenceDiagram
    participant Thread1
    participant Thread2
    participant Singleton

    Thread1->>Singleton: getInstance() (instance == null)
    Thread2->>Singleton: getInstance() (instance == null)
    Thread1->>Singleton: synchronized block → new Singleton()
    Thread2->>Singleton: synchronized block → new Singleton()
    note over Thread1,Thread2: Two instances created!
```

---

## 6️⃣ Double‑Checked Locking

```java
public class Singleton {
    private static volatile Singleton instance;
    private Singleton() {}
    public static Singleton getInstance() {
        if (instance == null) {
            synchronized (Singleton.class) {
                if (instance == null) {
                    instance = new Singleton();
                }
            }
        }
        return instance;
    }
}
```

```mermaid
classDiagram
    class Singleton {
        -static volatile Singleton instance
        -Singleton()
        +static Singleton getInstance()
    }
    note for Singleton "Efficient: lock only once during init"
```

---

## 7️⃣ Bill Pugh Singleton (Initialization‑on‑Demand Holder Idiom)

```java
public class Singleton {
    private Singleton() {}
    private static class Holder {
        private static final Singleton INSTANCE = new Singleton();
    }
    public static Singleton getInstance() {
        return Holder.INSTANCE;
    }
}
```

```mermaid
classDiagram
    class Singleton {
        -Singleton()
        +static Singleton getInstance()
    }
    class Holder {
        -static final Singleton INSTANCE
    }
    Singleton --> Holder : uses inner class
    note for Holder "Instance created only when Holder is loaded"
```

---

## 🧠 Key Takeaways

- **Lazy single‑threaded** → simple but unsafe in multi‑threaded environments.
- **Eager** → safe but may waste resources if instance is never used.
- **Synchronized method** → safe but slow.
- **Synchronized block** → better, but still flawed without double‑check.
- **Double‑checked locking** → efficient and safe (with `volatile`).
- **Bill Pugh** → the cleanest modern approach in Java, thread‑safe and lazy without explicit synchronization.

---

Would you like me to also create a **side‑by‑side comparison table** summarizing pros/cons of all 7 approaches so you can quickly see which one is best in which scenario?

Here’s a **side‑by‑side comparison table** of all the major Singleton implementations we discussed — so you can quickly see their pros, cons, and best use cases:

---

## 📊 Singleton Implementation Comparison

|#|Approach|Thread Safety|Performance|Pros|Cons|
|---|---|---|---|---|---|
|1|**Lazy Loading (Single‑Threaded)**|❌ Not safe|✅ Fast|Simple, creates instance only when needed|Breaks in multi‑threaded environments|
|2|**Eager Loading (Single‑Threaded)**|✅ Safe|✅ Fast|Simple, thread‑safe by default|Instance created even if never used (wastes resources)|
|3|**Lazy Loaded (Synchronized Method)**|✅ Safe|❌ Slow (lock on every call)|Easy to implement, ensures only one instance|Performance bottleneck under heavy load|
|4|**Lazy Loaded (Synchronized Block)**|⚠️ Partially safe|⚠️ Better than method|Reduces lock scope|Still risk of multiple threads entering outer `if` simultaneously|
|5|**Without Double‑Checked Locking**|❌ Unsafe|⚠️ Moderate|Cleaner than full method sync|Multiple threads can create multiple instances|
|6|**Double‑Checked Locking (with `volatile`)**|✅ Safe|✅ Efficient|Locks only once during initialization, good balance|Slightly more complex, requires `volatile` keyword|
|7|**Bill Pugh (Initialization‑on‑Demand Holder)**|✅ Safe|✅ Fast|Best modern approach, lazy, thread‑safe, no explicit sync|Slightly less intuitive for beginners|

---

## 🧠 Key Insights

- **Best for learning/demo** → Lazy single‑threaded (simple, but unsafe).
- **Best for guaranteed safety** → Eager loading (safe, but may waste resources).
- **Best balance in practice** → Double‑checked locking (efficient and safe).
- **Best modern Java approach** → Bill Pugh (clean, lazy, thread‑safe, no overhead).

---

Would you like me to now **generate a unified diagram** that shows all these approaches in one visual flow (like a “Singleton evolution chart”) so you can see how each improves over the previous?

 why is double Lock 
 Excellent observation, Nav — let’s unpack why that **outer null check** is usually kept even when the actual instantiation happens inside the synchronized block.

---

## 🔑 Case: Null Check Only Inside `synchronized`

```java
public static Singleton getInstance() {
    synchronized (Singleton.class) {
        if (instance == null) {
            instance = new Singleton();
        }
    }
    return instance;
}
```

### What happens here:

- Every single call to `getInstance()` acquires the lock, even if the instance is already created.
- That means **no performance gain** after initialization — you’re paying synchronization overhead forever.

---

## 🔑 Case: Null Check Outside + Inside

```java
public static Singleton getInstance() {
    if (instance == null) {                // outer check
        synchronized (Singleton.class) {
            if (instance == null) {        // inner check
                instance = new Singleton();
            }
        }
    }
    return instance;
}
```

### Why this is better:

- **Outer check**: If the instance is already created, you skip synchronization entirely → very fast after initialization.
- **Inner check**: Ensures thread safety during the first initialization (only one thread creates the instance).
- This is the essence of **Double‑Checked Locking**.

---

## 🧠 Key Insight

- **Without outer check** → safe, but slow (lock every time).
- **With outer + inner check** → safe and efficient (lock only once during initialization).
- That’s why the “extra” outer check is not redundant — it’s a performance optimization.

---

✅ In short:  
The outer null check avoids unnecessary synchronization after the instance is initialized. The inner null check ensures correctness during initialization. Together, they balance **thread safety** and **performance**.

Would you like me to generate a **sequence diagram comparing “only inside synchronized” vs “double‑checked locking”** so you can see the runtime difference step by step?