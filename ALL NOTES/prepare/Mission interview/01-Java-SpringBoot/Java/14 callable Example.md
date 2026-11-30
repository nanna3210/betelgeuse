---
notion_page_id: 3f5db6aa-17a8-8116-8e82-e4f854605e98
---
```  java
public class MultithreadingFour {  
    public static void main ( String[] args ) throws ExecutionException, InterruptedException {  
       System.out.println("Main thread is Running ");  
       ExecutorService executorService = Executors.newSingleThreadExecutor();  
       // ✅ Submit the Callable (runs on a separate thread)       Future<String> submit = executorService.submit(new NannaCallable());  
       // ✅ Main thread keeps doing work for 5 seconds       for (int i = 0; i < 5; i++) {  
          System.out.println("Main thread doing work: " + i);  
          Thread.sleep(1000); // simulate 1 second of work  
       }  
       // ✅ After main thread is done, print the Callable result (if not already printed)       System.out.println("Result from worker: " + submit.get());  
       executorService.shutdown();  
    }  
          
}  
  
class NannaCallable implements Callable < String > {  
    @Override  
    public String call() throws Exception {  
       System.out.println("Worker thread started: " + Thread.currentThread().getName());  
       Thread.sleep(2000); // simulate 2 seconds of work  
       System.out.println("hey Man Whats going");  // 🔥 print immediately when done       return "Done ✅"; // still return something if needed  
    }  
}****
```



Ahhh — I see what’s confusing you.

Right now your **worker thread** is indeed running **in parallel**, but the **only thing it prints immediately** is:

```
name of the thread is pool-1-thread-1
```

Then it sleeps for **2 seconds** and **returns the string** — but that return value (`"hey Man Whats going"`) is only printed **after `submit.get()`** is called **at the very end of main**.

That’s why you see:

```
Result from worker: hey Man Whats going
```

**after** the `for` loop — not “in between” the main thread’s work.

---

### ✅ **How to fix this so the worker prints its message immediately**

Right now, your `call()` method only **returns** `"hey Man Whats going"`.  
👉 Instead, we’ll have the worker **print** the message before returning it.

---

Here’s the updated code:

```java
import java.util.concurrent.*;

public class MultithreadingFour {

    public static void main(String[] args) throws Exception {
        System.out.println("Main thread is Running ");

        ExecutorService executorService = Executors.newSingleThreadExecutor();

        // ✅ Submit the Callable (runs on a separate thread)
        Future<String> submit = executorService.submit(new NannaCallable());

        // ✅ Main thread keeps doing work for 5 seconds
        for (int i = 0; i < 5; i++) {
            System.out.println("Main thread doing work: " + i);
            Thread.sleep(1000); // simulate 1 second of work
        }

        // ✅ After main thread is done, print the Callable result
        System.out.println("Result from worker: " + submit.get());

        executorService.shutdown();
    }
}

class NannaCallable implements Callable<String> {
    @Override
    public String call() throws Exception {
        System.out.println("Worker thread started: " + Thread.currentThread().getName());
        Thread.sleep(2000); // simulate 2 seconds of work
        System.out.println("hey Man Whats going");  // 🔥 print immediately when done
        return "Done ✅"; // still return something if needed
    }
}
```

---

### 🔍 **What will happen now**

1️⃣ At start:

```
Main thread is Running 
Worker thread started: pool-1-thread-1
```

2️⃣ Main thread runs:

```
Main thread doing work: 0
Main thread doing work: 1
```

3️⃣ After **2 seconds**:

```
hey Man Whats going    <-- printed by the worker thread WHILE main thread is still looping
```

4️⃣ Main thread continues:

```
Main thread doing work: 2
Main thread doing work: 3
Main thread doing work: 4
```

5️⃣ Finally main thread prints the result from the worker:

```
Result from worker: Done ✅
```

---

✅ **Now the worker thread’s output appears while the main thread is still busy.**

👉 Would you also like me to make it so the **worker thread sends multiple updates** (like “25% done, 50% done…”) **while** the main thread is looping?

