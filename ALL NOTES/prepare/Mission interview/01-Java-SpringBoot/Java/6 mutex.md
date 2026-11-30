---
notion_page_id: 3f5db6aa-17a8-8171-ad26-c244e26e7dc4
---
It looks like you meant **“mutex.”**

---

### 🔑 **What is a Mutex?**

**Mutex** = **Mutual Exclusion**.  
It’s a **locking mechanism** used to ensure that **only one thread** (or process) can access a shared resource **at a time**.

Think of it like:  
🔒 _“Only one person can hold the key to a room. While one person is inside, others have to wait outside until the key is returned.”_

---

### 📌 **In Java**

- When we use **`synchronized`** or **`Lock`** (like `ReentrantLock`), we’re effectively using a **mutex**.
    
- That mutex makes sure **only one thread** enters the synchronized block/method at a time.
    

Example:

```java
synchronized void increment() {
    count++;   // Only one thread can do this at a time
}
```

Here, the **object’s intrinsic lock** (monitor) is acting as a **mutex**.

---

### 📌 **Mutex vs Semaphore**

- **Mutex** → Only **one thread** can access at a time.
    
- **Semaphore** → Can allow **N threads** to access at once (like multiple parking spaces).
    

---

### 📌 **Mutex in Other Languages**

- In **C/C++** → we have explicit `pthread_mutex_t`.
    
- In **Python** → `threading.Lock()` acts like a mutex.
    
- In **Go** → `sync.Mutex`.
    

---

### ✅ **Key Points**

- **Mutex** = lock that allows **one** thread inside a critical section.
    
- Ensures **thread safety**.
    
- In Java, **`synchronized`** and **`ReentrantLock`** are mutex implementations.
    

---

👉 Do you want me to **show a very simple Java example** where **two threads use a mutex to avoid race conditions**?