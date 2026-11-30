---
notion_page_id: 3f5db6aa-17a8-815a-88b6-dd69a7f257dc
---
```java 
public class MultithreadingFour {  
    public static void main ( String[] args ) {  
       System.out.println ("main thread is Running ");  
       NannaCallable nannaCallable = new NannaCallable ();  
       Thread thread = new Thread ( nannaCallable );  
                
}  
          
}  
  
class NannaCallable implements Callable < String > {  
    @Override  
    public String call ( ) throws Exception {  
       return "hey Man Whats going";  
    }  
}
```
why this will not run 
There are **two issues** with your code:

### 1️⃣ **`Callable` cannot be passed directly to a `Thread`**

- The `Thread` class **only accepts `Runnable`** (or a `Runnable` lambda) in its constructor.
    
- Your class `NannaCallable` implements **`Callable<String>`**, which is NOT a `Runnable`.
    

👉 That’s why this line is problematic:

```java
Thread thread = new Thread(nannaCallable);
```

It won’t compile because `Thread` expects a `Runnable`, not a `Callable`.

---

### 2️⃣ **You never start the thread**

Even if the code compiled, you forgot to call:

```java
thread.start();
```

Without this, the thread won’t actually run.

---

### ✅ How to Fix It

#### ✅ Option 1: Use `Runnable` instead of `Callable`

If you don’t need a return value, change your class to `Runnable`:

```java
class NannaRunnable implements Runnable {
    @Override
    public void run() {
        System.out.println("hey Man Whats going");
    }
}

public class MultithreadingFour {
    public static void main(String[] args) {
        System.out.println("main thread is Running ");
        NannaRunnable nannaRunnable = new NannaRunnable();
        Thread thread = new Thread(nannaRunnable);
        thread.start();
    }
}
```

---

#### ✅ Option 2: Use `Callable` properly with `ExecutorService`

If you **want a return value** (which is why you used `Callable`), you should use an `ExecutorService`:

```java
import java.util.concurrent.*;

public class MultithreadingFour {
    public static void main(String[] args) throws Exception {
        System.out.println("main thread is Running ");

        ExecutorService executor = Executors.newSingleThreadExecutor();
        NannaCallable nannaCallable = new NannaCallable();

        Future<String> future = executor.submit(nannaCallable);

        System.out.println(future.get()); // blocks until callable finishes
        executor.shutdown();
    }
}

class NannaCallable implements Callable<String> {
    @Override
    public String call() {
        return "hey Man Whats going";
    }
}
```

✅ This way, you get the **return value** from `call()`.

---

📌 **In short:**

- `Thread` → works with `Runnable`.
    
- `Callable` → works with `ExecutorService` (and returns a `Future`).
    

👉 Which approach do you want to go with:  
**(A)** Just print in a thread (Runnable) or  
**(B)** Return a value using Callable + ExecutorService?