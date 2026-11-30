---
notion_page_id: 3f5db6aa-17a8-811d-8d7f-efe1793ae3ff
---
```java 
  
public class MultithreadingFour {  
    public static void main ( String[] args ) {  
       System.out.println ("main thread is Running ");  
       ExecutorService executorService = Executors.newSingleThreadExecutor ();  
       executorService.execute (  new NannaCallable ());  
    }  
          
}  
  
class NannaCallable implements Callable < String > {  
    @Override  
    public String call ( ) throws Exception {  
       return "hey Man Whats going";  
    }  
}
```

why wrong ?
You're **very close**, but that code still won’t work the way you expect — here’s why:

### 🚨 **Problem**

- `executorService.execute()` only accepts a **`Runnable`**, **NOT** a `Callable`.
    
- `Callable` is meant to **return a value** and must be submitted using `submit()`, which gives you back a `Future`.
    

---

### ✅ **Correct Fix**

Use `submit()` instead of `execute()`:

```java
import java.util.concurrent.*;

public class MultithreadingFour {
    public static void main(String[] args) throws Exception {
        System.out.println("main thread is Running ");

        ExecutorService executorService = Executors.newSingleThreadExecutor();

        // ✅ Use submit for Callable
        Future<String> future = executorService.submit(new NannaCallable());

        // ✅ Get the result from Callable
        System.out.println(future.get());  // This will print: "hey Man Whats going"

        executorService.shutdown();
    }
}

class NannaCallable implements Callable<String> {
    @Override
    public String call() throws Exception {
        return "hey Man Whats going";
    }
}
```

---

### 📌 **Why `submit()` works, not `execute()`**

- `execute()` → takes a `Runnable` (no return value).
    
- `submit()` → takes either a `Runnable` **or** a `Callable` (and returns a `Future`).
    

👉 Since `Callable` **must return something**, you **must use `submit()`**.

---

Would you like me to:  
✅ **Rewrite it so it just prints without using `Future`** (convert to `Runnable`)  
OR  
✅ **Keep it as `Callable`** but show how to handle multiple tasks and get results from all of them?