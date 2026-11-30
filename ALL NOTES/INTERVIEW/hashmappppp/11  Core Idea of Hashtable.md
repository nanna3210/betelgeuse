---
notion_page_id: 3f5db6aa-17a8-8169-b2e4-d5f7ce8e1b66
---
Good—this is where Java **first tried to fix HashMap’s thread problem**, but did it in a very blunt way.

---

# 🧠 PHASE 5 – Hashtable (Legacy Thread-Safe Map)

---

## 🎯 Why Hashtable Exists

From Phase 4, we saw:

> HashMap + multiple threads = 💣 corruption, race conditions

👉 Early Java solution:

## 👉 **java.util.Hashtable**

---

# 🔥 Core Idea of Hashtable

👉 **Make every operation thread-safe using synchronization**

---

## 💻 Internal Behavior

Every method is synchronized:

```java
public synchronized V put(K key, V value) { ... }
public synchronized V get(Object key) { ... }
```

---

## 🧠 What This Means

```text
Only ONE thread can access the map at a time
```

---

## 🔍 Visualization

```text
Thread T1 → lock map → execute → release  
Thread T2 → WAIT ⏳  
Thread T3 → WAIT ⏳  
```

---

# 💣 The Big Problem

## ❌ Over-Synchronization

👉 Entire map is locked even for simple operations

---

## 🧠 Example

```java
map.get("A");  // Thread 1
map.get("B");  // Thread 2
```

👉 These could run in parallel… but:

```text
Hashtable → blocks both ❌
```

---

# 📉 Performance Impact

|Operation|Behavior|
|---|---|
|Read|Blocked ❌|
|Write|Blocked ❌|
|Concurrent usage|Poor ❌|

---

# 🔥 Real Problem in Modern Systems

In microservices:

- 1000s of concurrent requests
    
- Heavy read operations
    

👉 Hashtable becomes a **bottleneck**

---

# 🧠 Additional Differences vs HashMap

---

## 🔹 Null Handling

```java
Hashtable:
map.put(null, "A"); // ❌ Exception
map.put("A", null); // ❌ Exception
```

```java
HashMap:
map.put(null, "A"); // ✅
map.put("A", null); // ✅
```

---

## 🔹 Legacy Design

- Introduced in Java 1.0
    
- Not part of modern concurrency design
    

---

# 🔥 Interview Questions

---

## ❓ Why is Hashtable thread-safe?

👉 Because all methods are synchronized

---

## ❓ Why is Hashtable slow?

👉 Because:

- Coarse-grained locking
    
- Entire map locked
    

---

## ❓ Difference: HashMap vs Hashtable

|Feature|HashMap|Hashtable|
|---|---|---|
|Thread-safe|❌|✅|
|Performance|Fast|Slow|
|Null keys|Allowed|Not allowed|
|Locking|None|Full map|

---

## ❓ Is Hashtable used today?

👉 Rarely ❌  
👉 Replaced by better alternatives

---

# 🎯 Real-World Lesson

Hashtable taught us:

> “Thread safety is important, but locking everything is NOT scalable”

---

# 🚀 What We Need Next

We want:

- Thread safety ✅
    
- High performance ✅
    
- Fine-grained locking ✅
    

---

# 🔥 This Leads To…

## 👉 PHASE 6 – ConcurrentHashMap (🔥🔥🔥 MOST IMPORTANT)

This is where Java **actually solved the problem properly**

---

# 🧪 Your Thinking Check

---

## Q1:

Why is synchronizing entire map inefficient?

---

## Q2:

Can two threads read from Hashtable at same time?

---

## Q3:

Why is Hashtable not suitable for microservices?

---

# 🚀 Next Step

Say:

👉 **“phase 6”** — this is the most important part of your journey 👇