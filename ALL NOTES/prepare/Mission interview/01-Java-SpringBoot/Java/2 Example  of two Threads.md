---
notion_page_id: 3f5db6aa-17a8-8114-a636-e2f99a932665
---
```java 
  
public class ThreDExampeTwo {  
    public static void main ( String[] args ) {  
       new Thread ( ThreDExampeTwo::test ).start ();  
       IntStream.range ( 1 , 10 ).forEach ( (n) -> {  
          try {  
             Thread.sleep ( 1000 );  
             System.out.println (n + " - "+  Thread.currentThread ().getName () + " started");  
             }  
          catch ( InterruptedException e ) {  
             throw new RuntimeException ( e );  
          }  
          } );  
       }  
    static void  test ( ) {  
       IntStream.range ( 11, 20 ).forEach ( (x) -> {  
          try {  
             Thread.sleep ( 1000 );  
             System.out.println (x + " - "+  Thread.currentThread ().getName () + " started");  
          }  
          catch ( InterruptedException e ) {  
             throw new RuntimeException ( e );  
          }  
       } );  
    }  
          
}

```
explanation 


Good catch — here’s what’s happening when you move this line:

```java
new Thread(ThreDExampeTwo::test).start();
```

**ABOVE** the first `IntStream.range` loop.

---

### 🔍 **What happens now (step by step)**

1️⃣ **Main thread starts** and hits:

```java
new Thread(ThreDExampeTwo::test).start();
```

✅ This creates a **new thread** (Thread-0) and immediately starts it.  
✅ That new thread will begin running `test()` (printing **11–19**) **independently**.

---

2️⃣ **Main thread does NOT wait** for the new thread.  
✅ Right after starting Thread-0, the **main thread continues** and starts this:

```java
IntStream.range(1, 10).forEach(...)
```

✅ That prints **1–9** on the **main thread**.

---

### ⚡ **Why don’t 11–19 finish first?**

Because **both threads run at the same time** now:

- **Thread-0** prints `11–19`
    
- **main** prints `1–9`
    

✅ **Thread scheduling is handled by the JVM + OS**.

👉 Neither thread “waits” for the other; they are **concurrent**.

---

### 🔁 **What about order?**

Because they run at the same time:

- Sometimes you’ll see `1 - main started` before `11 - Thread-0 started`
    
- Sometimes you might see `11 - Thread-0 started` before `1 - main started`
    

💡 The order **is NOT guaranteed** — it depends on how the CPU scheduler switches between threads.

---

### 🏁 **Key point: Why don’t 11–19 finish first?**

- Starting a thread with `start()` **just tells the JVM**:  
    “Here’s some work for another thread — go do it when you can.”
    
- It **doesn’t block** the main thread.
    
- It also **doesn’t guarantee** the new thread will “run to completion” before main continues.
    

✅ **Both threads run in parallel** → their outputs will be **interleaved**.

---

### 📝 **If you wanted 11–19 to finish first**

You would need the **main thread to wait** for Thread-0 to finish using `join()`:

```java
Thread t = new Thread(ThreDExampeTwo::test);
t.start();
t.join();   // ✅ wait for Thread-0 to finish before continuing

IntStream.range(1, 10).forEach(...);
```

✅ Now main will **pause** until `test()` finishes printing **11–19**,  
then continue to print **1–9**.

---

👉 Want me to **show you the version using `join()`** so **11–19 always print first, then 1–9**?