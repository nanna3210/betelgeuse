---
notion_page_id: 3f5db6aa-17a8-8180-a66b-c6def46f1f7a
---
```java 
  
public class MultithreadingFour {  
    public static void main ( String[] args ) throws ExecutionException, InterruptedException {  
       System.out.println ("main thread is Running ");  
       ExecutorService executorService = Executors.newSingleThreadExecutor ();  
       Future < String > submit        = executorService.submit ( new NannaCallable () );  
       System.out.println("Main thread keeps running...");  
       String s                        = submit.get ();  
       System.out.println("Main thread keeps running...");  
       System.out.println (s);  
       System.out.println ("main Thread is running ");  
    }  
          
}  
  
class NannaCallable implements Callable < String > {  
    @Override  
    public String call ( ) throws Exception {  
       System.out.println ("name of the thread is  "+ Thread.currentThread ().getName ());  
       Thread.sleep ( 20000 );  
       return "hey Man Whats going";  
    }  
}
```

explanation 

Great question — and you’ve hit on a **key concept** about how `Future.get()` works.

Let’s break it down step by step:

---

### 🔄 **What your code is doing**

1️⃣ **Main thread starts** → prints:

```
main thread is Running
```

2️⃣ **ExecutorService starts** and runs `NannaCallable.call()` on a **worker thread** (not the main thread).

3️⃣ You call:

```java
String s = submit.get();
```

➡ This **blocks the main thread** until the `Callable` finishes (because `.get()` waits for the result).

4️⃣ `NannaCallable.call()` prints:

```
name of the thread is pool-1-thread-1
```

Then it sleeps for 2 seconds.

5️⃣ After 2 seconds, it returns `"hey Man Whats going"`.

6️⃣ `.get()` finally unblocks, and `main` continues:

```
hey Man Whats going
main Thread is running
```

---

### ⚠️ **So is it running synchronously?**

✅ **The `Callable` still runs asynchronously** in a **separate thread**.  
❌ **BUT** since you call `.get()` immediately, the **main thread waits** for that result.

👉 This makes the **overall behavior look synchronous** because the main thread **pauses** until the worker thread finishes.

---

### ✅ **If you want truly asynchronous behavior**

You should **not** call `.get()` immediately.

Example:

```java
Future<String> submit = executorService.submit(new NannaCallable());
System.out.println("Main thread keeps running..."); 
// do some other work here, THEN later call submit.get()
```

Here, the main thread would **not block** right away.

---

### 📌 **Summary**

- ✅ The task **is** executed on a separate thread (asynchronous execution).
    
- ✅ Calling `.get()` **forces the main thread to wait** (blocking call).
    
- ⚠️ That’s why your `main` thread “pauses” for 2 seconds → giving the **illusion** of synchronous execution.
    

---

👉 Do you want me to rewrite your code so the **main thread keeps working** while waiting for the result (non-blocking), and then prints the result **later** when it’s ready?