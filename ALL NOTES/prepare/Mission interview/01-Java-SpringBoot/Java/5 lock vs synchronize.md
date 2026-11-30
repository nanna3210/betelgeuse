---
notion_page_id: 3f5db6aa-17a8-81bf-852d-c11bfca1d4b4
---
Great question — this is a **core concept in Java concurrency**.  
Both **`synchronized`** and **`Lock`** (from `java.util.concurrent.locks`) provide **mutual exclusion** — only **one thread** can access the critical section at a time.

But they have **important differences** 👇

---

## 🔍 **1️⃣ Location & Style**

- **`synchronized`** → **keyword** built into Java.
    
    ```java
    synchronized (object) {
        // critical section
    }
    ```
    
- **`Lock`** → **class** (e.g., `ReentrantLock`) in `java.util.concurrent.locks` package.
    
    ```java
    lock.lock();
    try {
        // critical section
    } finally {
        lock.unlock();
    }
    ```
    

---

## 🔍 **2️⃣ Lock Acquisition & Release**

- ✅ **`synchronized`**:
    
    - Lock is **automatically acquired** when entering the block/method.
        
    - Lock is **automatically released** when exiting the block (even if an exception is thrown).
        
- ✅ **`Lock`**:
    
    - Lock must be **manually acquired** (`lock.lock()`) and **manually released** (`lock.unlock()`).
        
    - If you forget `unlock()`, you get a **deadlock risk**.
        

---

## 🔍 **3️⃣ Advanced Features**

- **`synchronized`**:
    
    - Only basic **mutual exclusion**.
        
    - Uses **`wait()`/`notify()`/`notifyAll()`** on the same object for signaling.
        
- **`Lock`**:  
    ✅ Has **advanced capabilities**:
    
    - `tryLock()` → try to acquire lock **without blocking** (optional timeout).
        
    - `lockInterruptibly()` → allows thread to be **interrupted** while waiting for the lock.
        
    - Multiple **Condition** objects for fine-grained signaling (instead of just `wait()`/`notify()`).
        

---

## 🔍 **4️⃣ Fairness**

- **`synchronized`**:
    
    - No fairness option — the thread that gets the lock is **not guaranteed** to be the longest waiting one.
        
- **`ReentrantLock`**:
    
    - Can be created **fair**: `new ReentrantLock(true)` → ensures **longest-waiting thread** gets the lock first.
        

---

## 🔍 **5️⃣ Readability & Simplicity**

- ✅ **`synchronized`**:
    
    - Easier to read & maintain (less boilerplate).
        
    - Automatically handles lock release.
        
    - Good for **most use cases**.
        
- ✅ **`Lock`**:
    
    - More **verbose**.
        
    - More **flexible** (timeouts, interruptibility, multiple conditions).
        

---

## 📌 **Summary Table**

|Feature|`synchronized`|`Lock` (ReentrantLock)|
|---|---|---|
|Type|Keyword|Class|
|Auto release on exit|✅ Yes|❌ No (must call `unlock()`)|
|Try to get lock?|❌ No|✅ `tryLock()`|
|Interruptible lock|❌ No|✅ `lockInterruptibly()`|
|Fairness option|❌ No|✅ Yes (`new ReentrantLock(true)`)|
|Multiple conditions|❌ No (just one monitor)|✅ Yes (`Condition` objects)|
|Simplicity|✅ Easier, less code|❌ More verbose|

---

### 🚀 **When to use what?**

✅ **Use `synchronized`**:

- For **simple mutual exclusion**.
    
- When you don’t need timeout, interruptible locks, or fairness.
    

✅ **Use `Lock`**:

- When you need **advanced features**:
    
    - Multiple `Condition`s.
        
    - Try-lock behavior.
        
    - Fairness.
        
    - Better scalability under **high contention**.
        

---

👉 Would you like me to **rewrite the producer-consumer example** in a **side-by-side comparison**:

- one using `synchronized`
    
- one using `Lock` & `Condition`  
    so you can see **exactly how they differ in code**?