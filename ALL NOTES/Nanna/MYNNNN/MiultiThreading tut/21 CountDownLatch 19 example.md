---
notion_page_id: 3f5db6aa-17a8-8199-94c7-ddc33a8842f9
---
```java
  
public class CountDownLatcExample {  
    public static void main ( String[] args ) throws ExecutionException, InterruptedException {  
       int numberOfService = 3;  
       ExecutorService executorService = Executors.newFixedThreadPool ( numberOfService );  
       CountDownLatch countDownLatch = new CountDownLatch ( numberOfService );  
       executorService.submit ( new DependantService (countDownLatch) );  
       executorService.submit ( new DependantService (countDownLatch) );  
       executorService.submit ( new DependantService (countDownLatch) );  
       countDownLatch.await ();  
                
System.out.println ("all dependant service finished starting main service"  );  
       executorService.shutdown ();  
    }  
  
  
}  
  
class DependantService implements Callable < String > {  
    private final CountDownLatch countDownLatch;  
    public DependantService ( CountDownLatch countDownLatch ) {  
       this.countDownLatch = countDownLatch;  
    }  
    @Override  
    public String call ( ) throws Exception {  
       System.out.println ("started " + Thread.currentThread ().getName ());  
       Thread.sleep ( 10000 );  
       countDownLatch.countDown ();  
       return "ok nanna";  
    }  
}
```

exaplanation
Great — this is a **classic example** of using `CountDownLatch` to make the **main thread wait** until multiple background tasks finish.

Let’s walk through your code step by step 👇

---

### ✅ **Step 1: Setup**

```java
int numberOfService = 3;
ExecutorService executorService = Executors.newFixedThreadPool(numberOfService);
CountDownLatch countDownLatch = new CountDownLatch(numberOfService);
```

- You’re saying there are **3 dependent services** to run.
    
- `CountDownLatch(3)` means:  
    **“Only proceed when 3 tasks signal they are done.”**
    

---

### ✅ **Step 2: Submit 3 tasks**

```java
executorService.submit(new DependantService(countDownLatch));
executorService.submit(new DependantService(countDownLatch));
executorService.submit(new DependantService(countDownLatch));
```

- 3 `DependantService` tasks run **in parallel** (because you used a fixed thread pool of size 3).
    
- Each task gets a reference to the **same** `CountDownLatch`.
    

---

### ✅ **Step 3: Main thread waits**

```java
countDownLatch.await();
```

- Here, **main thread pauses** ⛔.
    
- It will **NOT print “all dependant service finished…”** until **latch count reaches 0**.
    

---

### ✅ **Step 4: Worker tasks run**

Inside `DependantService.call()`:

```java
System.out.println("started " + Thread.currentThread().getName());
Thread.sleep(10000);        // simulate 10 sec work
countDownLatch.countDown(); // ✅ signal “I’m done”
```

- Each task “works” for **10 seconds** (simulated by `Thread.sleep`).
    
- When done, each one calls `countDownLatch.countDown()`.
    
- Every call **reduces the latch count by 1**:
    
    - After 1st task → count = 2
        
    - After 2nd task → count = 1
        
    - After 3rd task → count = 0
        

---

### ✅ **Step 5: Latch unlocks**

- Once the **3rd task** calls `countDown()`, the latch count becomes **0**.
    
- `countDownLatch.await()` in **main thread** instantly unblocks.
    
- Now main thread prints:
    

```
all dependant service finished starting main service
```

- Finally, you shut down the executor.
    

---

### 🔍 **Output Timeline**

```
Main thread starts
started pool-1-thread-1
started pool-1-thread-2
started pool-1-thread-3
(wait ~10 sec…)
all dependant service finished starting main service
```

---

### 📌 **What exactly is the `CountDownLatch` doing here?**

✅ **Making the main thread WAIT** for **all 3 services** to finish.

- Without it, main thread would print  
    `"all dependant service finished starting main service"` **immediately** — before workers even finished.
    

✅ **Synchronizing completion**:

- `countDownLatch` acts like a **counter gate** — only when **all 3 workers** call `countDown()` does the “gate” open for main thread.
    

---

### ✅ **In one line:**

👉 **`CountDownLatch` is holding the main thread until all 3 dependent services finish their work.**

---

➡️ Would you like me to rewrite this same example **but**:

- 🏁 Make **main thread trigger a “start signal”** for workers (using latch with count = 1)?
    
- 📊 Or **show how to handle multiple waves** (using `CyclicBarrier` instead)?
