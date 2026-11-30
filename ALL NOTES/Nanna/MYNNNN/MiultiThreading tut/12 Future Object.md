---
notion_page_id: 3f5db6aa-17a8-8110-8204-ce9364954f84
---
```java
  
public class MultithreadingFour {  
    public static void main ( String[] args ) {  
       System.out.println ("main thread is Running ");  
       ExecutorService executorService = Executors.newSingleThreadExecutor ();  
       Future < String > submit        = executorService.submit ( new NannaCallable () );  
       }  
          
}  
  
class NannaCallable implements Callable < String > {  
    @Override  
    public String call ( ) throws Exception {  
       System.out.println ("name of the thread is  "+ Thread.currentThread ().getName ());  
       return "hey Man Whats going";  
    }  
}

```

Exactly ✅ — calling

```java
executorService.submit(new NannaCallable());
```

**always returns a `Future<V>` object** (where `V` is the type your `Callable` returns).

👉 In your case, since `NannaCallable` returns a `String`, the method signature is:

```java
Future<String> submit(Callable<String> task)
```

---

### 🔍 **What does the `Future` do?**

- A `Future` acts like a **placeholder** for the result of your task.
    
- The task runs **asynchronously**, and when it’s done, you can call `future.get()` to retrieve the result.
    

---

### ⚠️ **Important**

- If you **don’t store** the `Future` or call `.get()`, you’ll **never see** the return value from your `Callable`.
    
- The task will **still run**, but the returned value will just be ignored.
    

---

### ✅ Example with `Future`:

```java
ExecutorService executorService = Executors.newSingleThreadExecutor();
Future<String> future = executorService.submit(new NannaCallable());

System.out.println(future.get()); // waits for task to finish, prints "hey Man Whats going"
executorService.shutdown();
```

---

### ✅ Example ignoring the `Future`:

```java
executorService.submit(new NannaCallable());
// ✅ Task still runs, but you can’t access the return value
executorService.shutdown();
```

---

### 📌 **Summary**

✔ `submit(Callable)` **always** returns a `Future`  
✔ The `Callable`’s return value is **stored in that `Future`**  
✔ If you don’t call `.get()`, you’ll **lose that return value**

---

👉 Do you want me to show you a version where you **submit multiple `Callable` tasks** and then **collect all results** at once?