---
notion_page_id: 3f5db6aa-17a8-818f-b9ff-e540c2404efe
---

Got it ✅ — you want **the main thread to keep looping**, **the worker to finish after 2 seconds**, and **print “Done ✅” exactly when it finishes** — **without waiting for `get()`**.

Right now, the `Future.get()` is holding back the “Done ✅” print, because that line is only called **after** the main thread finishes the loop.

---

### 🔥 **Solution**:

✅ **Don’t rely on `get()` to print the worker’s result.**  
✅ Instead, make the **worker itself print “Done ✅”** when it finishes.

---

### ✅ Final Code

```java
import java.util.concurrent.*;

public class MultithreadingFour {

    public static void main(String[] args) throws Exception {
        System.out.println("Main thread is Running ");

        ExecutorService executorService = Executors.newSingleThreadExecutor();

        // ✅ Submit the Callable (runs on a separate thread)
        executorService.submit(new NannaCallable());  // we don’t need Future here for printing

        // ✅ Main thread keeps doing work for 5 seconds
        for (int i = 0; i < 5; i++) {
            System.out.println("Main thread doing work: " + i);
            Thread.sleep(1000); // simulate 1 second of work
        }

        executorService.shutdown();
    }
}

class NannaCallable implements Callable<String> {
    @Override
    public String call() throws Exception {
        System.out.println("Worker thread started: " + Thread.currentThread().getName());
        Thread.sleep(2000); // simulate 2 seconds of work
        System.out.println("Done ✅");   // <-- 🚀 prints AS SOON as worker finishes
        return "Done ✅"; // still return if you want, but printing is immediate
    }
}
```

---

### 🔍 **What happens when you run this:**

1️⃣ Start:

```
Main thread is Running 
Worker thread started: pool-1-thread-1
```

2️⃣ Main thread loop:

```
Main thread doing work: 0
Main thread doing work: 1
```

3️⃣ After **2 seconds** → worker finishes:

```
Done ✅    ← ✅ printed right here WHILE main thread is still looping
```

4️⃣ Main thread continues for remaining iterations:

```
Main thread doing work: 2
Main thread doing work: 3
Main thread doing work: 4
```

✅ **Now “Done ✅” shows up after exactly 2 seconds — not at the end of the loop.**

---

👉 Would you like me to also make the **main thread print something like “(worker finished!)” when the worker is done**, **without the worker printing it directly** — meaning the worker only returns, and the main thread “reacts” to that asynchronously (using a listener or callback)?