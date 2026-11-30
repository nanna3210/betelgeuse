---
notion_page_id: 3f5db6aa-17a8-8143-a044-ffdea93849bc
---
Exactly ✅ — you’re on the right track.

### 🔥 **What is `CountDownLatch`?**

- `CountDownLatch` is a **synchronization aid** in Java’s `java.util.concurrent` package.
    
- It lets **one or more threads wait** until **a set of operations** being performed by **other threads** completes.
    

Think of it like a **gate**:

- The gate **stays closed** until the latch **counts down to 0**.
    
- Once the latch hits 0, **all waiting threads are released**.
    

---

### ✅ **Key Points**

- You create it with an **initial count**:
    
    ```java
    CountDownLatch latch = new CountDownLatch(3);
    ```
    
    👉 Means “wait until 3 signals are received”.
    
- **Threads that wait** call:
    
    ```java
    latch.await();   // blocks until count reaches 0
    ```
    
- **Threads that finish work** call:
    
    ```java
    latch.countDown();   // decreases count by 1
    ```
    
- When count reaches `0`, all `await()` calls **unblock immediately**.
    

---

### 📌 **Typical Use Cases**

✅ **Case 1 – One thread waits for multiple threads to finish**

- Example: Main thread waits for **3 worker threads** to complete loading before continuing.
    

✅ **Case 2 – Multiple threads wait for one setup**

- Example: Many threads wait for a “start signal” before running (by starting the latch at `1`).
    

---

### ✅ **Simple Example: Main waits for 3 workers**

```java
import java.util.concurrent.CountDownLatch;

public class CountDownLatchExample {
    public static void main(String[] args) throws InterruptedException {
        CountDownLatch latch = new CountDownLatch(3); // wait for 3 tasks

        for (int i = 1; i <= 3; i++) {
            int workerId = i;
            new Thread(() -> {
                System.out.println("Worker " + workerId + " is doing work...");
                try { Thread.sleep(1000 * workerId); } catch (InterruptedException e) {}
                System.out.println("Worker " + workerId + " finished!");
                latch.countDown();  // ✅ signal completion
            }).start();
        }

        System.out.println("Main thread waiting...");
        latch.await();   // ✅ blocks until count becomes 0
        System.out.println("All workers finished. Main thread continues.");
    }
}
```

---

### 🔍 **Output**

```
Worker 1 is doing work...
Worker 2 is doing work...
Worker 3 is doing work...
Main thread waiting...
Worker 1 finished!
Worker 2 finished!
Worker 3 finished!
All workers finished. Main thread continues.
```

---

### ✅ **Summary**

- ✔ `CountDownLatch` is used **to make one or more threads wait** until **other threads signal** that they’re done.
    
- ✔ `await()` → blocks until latch count reaches `0`.
    
- ✔ `countDown()` → decreases the latch count.
    
- ✔ Once the count hits `0`, **all waiting threads are released instantly**.
    

---

👉 Do you want me to show you the **other use case** too — where **multiple threads wait for one signal** (like a race starting when the gun fires)?