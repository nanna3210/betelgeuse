---
notion_page_id: 3f5db6aa-17a8-812c-beb1-da141ea3f9b7
---
```java
  
public class CountDownLatcExample {  
    public static void main ( String[] args ) throws ExecutionException, InterruptedException {  
       ExecutorService executorService = Executors.newFixedThreadPool ( 3 );  
       Future < String > submit        = executorService.submit ( new DependantService () );  
       Future < String > submitTwo        = executorService.submit ( new DependantService () );  
       Future < String > submitThree        = executorService.submit ( new DependantService () );  
       submit.get ();  
       submitTwo.get ();  
       submitThree.get ();  
       System.out.println ("all dependant service finished starting main service"  );  
       executorService.shutdown ();  
    }  
  
  
}  
  
class DependantService implements Callable < String > {  
    @Override  
    public String call ( ) throws Exception {  
       System.out.println ("started " + Thread.currentThread ().getName ());  
       Thread.sleep ( 10000 );  
       return "ok nanna";  
    }  
} 
```

`CountDownLatch` is a **synchronization aid** in Java’s `java.util.concurrent` package. It lets one or more threads **wait until a set of operations being performed in other threads completes**.

---

## 🔑 What Problem It Solves

Imagine you have:

- A **main thread** that must wait until several **worker threads** finish their tasks.
- Without coordination, the main thread might continue too early.
- `CountDownLatch` solves this by acting like a **gate**:
    - Workers **count down** when they finish.
    - The main thread **awaits** until the count reaches zero.

---

## ⚙️ Example Code

```java
import java.util.concurrent.CountDownLatch;

public class CountDownLatchExample {
    public static void main(String[] args) throws InterruptedException {
        int workers = 3;
        CountDownLatch latch = new CountDownLatch(workers);

        for (int i = 1; i <= workers; i++) {
            new Thread(() -> {
                try {
                    System.out.println(Thread.currentThread().getName() + " working...");
                    Thread.sleep(1000); // simulate work
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                } finally {
                    latch.countDown(); // signal completion
                    System.out.println(Thread.currentThread().getName() + " finished.");
                }
            }, "Worker-" + i).start();
        }

        System.out.println("Main thread waiting for workers...");
        latch.await(); // blocks until count reaches 0
        System.out.println("All workers finished. Main thread continues.");
    }
}
```

---

## 📊 Output Flow

```
Main thread waiting for workers...
Worker-1 working...
Worker-2 working...
Worker-3 working...
Worker-1 finished.
Worker-2 finished.
Worker-3 finished.
All workers finished. Main thread continues.
```
