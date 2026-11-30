---
notion_page_id: 3f5db6aa-17a8-8164-bab3-f51477de15d3
---
```java
  
public class JustTtrial {  
  
          
public static void main ( String[] args ) throws InterruptedException {  
       ThreadPoolExecutor threadPoolExecutor = new ThreadPoolExecutor ( 2 ,  3 , 15 , TimeUnit.MINUTES ,  
             new ArrayBlockingQueue <> ( 2 ) ,new customThreadFacrtory (), new CustomeRejectHandler ());  
       for ( int i = 0 ; i <4  ; i++ ) {  
          threadPoolExecutor.submit ( () -> {  
             try {  
                Thread.sleep ( 5000 );  
             }  
             catch ( InterruptedException x ) {  
                x.printStackTrace ();  
                }  
             System.out.println ("task processed by " + Thread.currentThread ().getName ());  
          } );  
                 }  
          threadPoolExecutor.shutdown ();  
                
}  
          
}  
class customThreadFacrtory implements ThreadFactory{  
    @Override  
    public Thread newThread ( Runnable r ) {  
       Thread thread = new Thread ( r );  
       thread.setPriority (Thread.NORM_PRIORITY);  
       thread.setDaemon ( false );  
       return thread;  
    }  
}  
class  CustomeRejectHandler implements RejectedExecutionHandler {  
    @Override  
    public void rejectedExecution ( Runnable r , ThreadPoolExecutor executor ) {  
       System.out.println ( "task rejected " + r.toString () );  
    }  
}
```
explanation 
Great! Now that you've **corrected your code**, let's go through it **step-by-step** and understand the **execution flow**, the **thread pool behavior**, and the **output**.

---

## ✅ **Your Code at a Glance**

```java
ThreadPoolExecutor executor = new ThreadPoolExecutor(
    2,                          // corePoolSize
    3,                          // maximumPoolSize
    15, TimeUnit.MINUTES,       // keep-alive time
    new ArrayBlockingQueue<>(2), // task queue of size 2
    new customThreadFactory(), 
    new CustomeRejectHandler()
);
```

You're submitting **4 tasks**, then calling `shutdown()` after the loop.

Each task:

```java
() -> {
    Thread.sleep(5000);
    System.out.println("task processed by " + Thread.currentThread().getName());
}
```

---

## 🧠 Let’s Understand ThreadPoolExecutor:

### 🧩 Definitions:

|Parameter|Meaning|
|---|---|
|`corePoolSize = 2`|2 threads are always active and try to take tasks immediately|
|`maximumPoolSize = 3`|if queue is full, 1 extra thread can be created|
|`ArrayBlockingQueue<>(2)`|Queue can hold 2 tasks|
|Total tasks accepted = 2 (core) + 2 (queue) + 1 (max extra) = 5 (in theory)||
|You're submitting only 4 tasks, so all will be accepted||

---

## 🔄 Execution Flow: Step by Step

1. **Executor starts empty**
    
2. **First Task**:
    
    - No threads active yet → a new thread from core pool (Thread-0) is created
        
    - Thread-0 starts task 1
        
    - Task 1 sleeps for 5 seconds
        
3. **Second Task**:
    
    - Only 1 core thread running → second core thread (Thread-1) is created
        
    - Thread-1 starts task 2
        
    - Task 2 sleeps for 5 seconds
        
4. **Third Task**:
    
    - Both core threads busy
        
    - Goes into queue (Queue size = 1 now)
        
5. **Fourth Task**:
    
    - Core threads still busy
        
    - Queue has space → task is queued (Queue size = 2 now)
        
6. **All 4 tasks submitted successfully**, `shutdown()` is called → executor stops accepting new tasks, but waits for current + queued ones to complete.
    
7. After ~5 seconds:
    
    - Thread-0 and Thread-1 finish task 1 & 2
        
    - They pick up queued tasks 3 & 4
        
8. After another ~5 seconds:
    
    - Remaining tasks complete
        

---

## ✅ Output (Approximate, thread names may vary):

```plaintext
task processed by Thread-0
task processed by Thread-1
task processed by Thread-0
task processed by Thread-1
```

(Note: Thread reuse happens — Java reuses the same threads if available.)

---

## 🧪 Summary Table

|Task|Submitted|Who executes|Starts at (sec)|Ends at (sec)|
|---|---|---|---|---|
|1|Yes|Thread-0|0|~5|
|2|Yes|Thread-1|0|~5|
|3|Yes|Thread-0|~5|~10|
|4|Yes|Thread-1|~5|~10|

---

## 🧯 Bonus: What if you submit 6 tasks?

Let’s say you changed the loop to `i < 6`:

- First 2 go to core threads
    
- Next 2 go to queue
    
- 5th task → max pool size allows 1 extra thread (Thread-2)
    
- 6th task → no space → **rejected**, and your custom handler prints:
    
    ```
    task rejected java.util.concurrent.FutureTask@...
    ```
    

---

## ✅ Conclusion:

- All 4 tasks will be accepted and executed in **batches of 2**, using **core threads**
    
- `shutdown()` ensures that no more tasks are accepted but existing ones complete
    
- Your custom `ThreadFactory` and `RejectedExecutionHandler` will kick in only if needed (e.g., extra tasks)
    

---

Let me know if you'd like to try this with more than 5 tasks or want me to diagram the flow!