---
notion_page_id: 3f5db6aa-17a8-81cb-9598-fbf78c63ce99
---
Here’s a **visual diagram** to help you clearly understand how the singleton object is created in **memory**, how each **thread's stack** works, and how the **heap and class-level lock** (`synchronized(DbConnection.class)`) prevent duplicate object creation.

---

### 🔁 Scenario: Thread-Safe Singleton Using `synchronized(DbConnection.class)`

#### 🧵 Two Threads: `T1` and `T2`

---

### **Step-by-Step Execution Visualization**

```
-------------------------------------------------------
            THREAD STACKS (Call Stack)
-------------------------------------------------------

[Thread-1 Stack]                        [Thread-2 Stack]
------------------                     ------------------
| getInstance()     |                 | getInstance()     |
| if db == null ✔️ |                 | if db == null ✔️ |
| synchronized 🔐  | --> Lock Acquired | synchronized ⏳ (WAIT)
| if db == null ✔️ |                 | -                 |
| new DbConnection()|                 | -                 |
| return obj        |                 | -                 |
------------------                     ------------------

                   🔽

-------------------------------------------------------
                  HEAP MEMORY
-------------------------------------------------------
|   Static Variable `dbConnection` (Shared)           |
| --------------------------------------------------  |
|   ➤ dbConnection → DbConnection@0xABC123           |
|     [ url = "localhost://3306" ]                   |
-------------------------------------------------------

                   🔽

-------------------------------------------------------
       CLASS-LEVEL LOCK (DbConnection.class monitor)
-------------------------------------------------------
|  🔐 LOCK is held by Thread-1                       |
|  ⏳ Thread-2 waits until Thread-1 releases it      |
-------------------------------------------------------

                   🔽

After Thread-1 completes:

-------------------------------------------------------
            THREAD STACKS (Continued)
-------------------------------------------------------

[Thread-2 Stack resumes]
-------------------------
| getInstance()         |
| if db != null ❌ Skip |
| return dbConnection   |
-------------------------

```

---

### 🔁 **What Prevents Two Objects from Being Created?**

- `Thread-1` checks `dbConnection == null` and enters the `synchronized` block.
    
- It locks on `DbConnection.class` and creates the object.
    
- Meanwhile, `Thread-2` is **blocked** at the `synchronized` block.
    
- Once Thread-1 exits and releases the lock, `Thread-2` checks again — and **sees `dbConnection != null`**, so it **skips object creation**.
    

---

### ✅ Final Outcome:

- Only **one object** created in heap.
    
- Both threads return the **same reference**.
    
- Singleton principle is upheld.
    

---

Would you like the same kind of diagram for the **broken (non-thread-safe)** version where both threads create separate objects?