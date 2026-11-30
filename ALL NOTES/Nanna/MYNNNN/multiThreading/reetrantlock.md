---
notion_page_id: 3f5db6aa-17a8-8197-b8f5-cfa4467f37f7
---
```java
public class Patient  {  
    public Patient ( int severity , String name ) {  
       this.severity = severity;  
       this.name     = name;  
    }  
    private String name;  
    private int    severity;  
    private final ReentrantLock lock = new ReentrantLock ();  
    public String getName ( ) {  
       return name;  
    }  
          
public void safesetName(String name  ) {  
       lock.lock ();  
       try {  
          String name1 = Thread.currentThread ().getName ();  
          System.out.println ("acquired lock by " +name1);  
          this.name = name;  
          Thread.sleep ( 2000 );  
                 }  
       catch ( InterruptedException c ) {  
          Thread.currentThread ().interrupt ();  
                 }finally {  
          lock.unlock ();  
                 }  
       }  
    public void setName ( String name ) {  
       this.name = name;  
    }  
    public int getSeverity ( ) {  
       return severity;  
    }  
    public void setSeverity ( int severity ) {  
       this.severity = severity;  
    }  
      
}
```


```java
public class JustTtrial {  
  
          
public static void main ( String[] args ) throws InterruptedException {  
       Patient nanna = new Patient ( 1 , "nanna" );  
       Runnable task = ( ) -> {  
          String name = Thread.currentThread ().getName ();  
          System.out.println ("trying to acquirelock  by the  thread " + name);  
          nanna.safesetName ( name );  
          System.out.println ("the name of the patient is set to - "+ name);  
                
         
       };  
                
         
Thread thOne = new Thread ( task , "Thread One " );  
       Thread thTwo = new Thread ( task , "Thread two " );  
       thTwo.start ();  
       thOne.start ();  
       thOne.join ();  
       thTwo.join ();  
    }  
          
}
```

explanation 
Perfect! Now that I see your exact output:

```
trying to acquirelock  by the  thread Thread two 
trying to acquirelock  by the  thread Thread One 
acquired lock by Thread two 
acquired lock by Thread One 
the name of the patient is set to - Thread two 
the name of the patient is set to - Thread One 
```

Let's go step-by-step and **explain what's happening under the hood** with threading and locking.

---

## 🧠 Step-by-Step Execution

### Setup:

You created two threads (`Thread One`, `Thread two`) that both try to:

1. Print: `"trying to acquirelock by ..."`
    
2. Call `nanna.safesetName(...)`, which uses `lock.lock()`
    

### Execution Breakdown:

---

### ✅ Step 1: Both threads start concurrently

You wrote:

```java
thTwo.start();
thOne.start();
```

This starts both threads **almost at the same time**. However, the actual execution order of the threads is **not guaranteed** — it depends on the OS + JVM scheduler.

In this run:

- **Thread two** starts executing first
    
- **Thread One** follows immediately after
    

So you see:

```
trying to acquirelock  by the  thread Thread two 
trying to acquirelock  by the  thread Thread One 
```

⚠️ This is expected because **these `println()` statements are outside the lock**, so they run without waiting.

---

### ✅ Step 2: `Thread two` acquires the lock first

In `safesetName()`:

```java
lock.lock();
System.out.println("acquired lock by " + threadName);
Thread.sleep(2000); // holds lock
```

- `Thread two` acquires the lock first and prints:
    
    ```
    acquired lock by Thread two 
    ```
    
- Then it sleeps for 2 seconds **while holding the lock**
    

---

### ✅ Step 3: `Thread One` is blocked at `lock.lock()`

- While `Thread One` tries to acquire the lock, it **gets blocked**.
    
- It waits silently until `Thread two` calls `lock.unlock()` in `finally`.
    

---

### ✅ Step 4: `Thread two` finishes and unlocks

After 2 seconds:

- `Thread two` sets the name and unlocks
    
- Prints:
    
    ```
    the name of the patient is set to - Thread two 
    ```
    

Now the lock is free.

---

### ✅ Step 5: `Thread One` acquires the lock

- JVM scheduler now lets `Thread One` grab the lock.
    
- It prints:
    
    ```
    acquired lock by Thread One 
    ```
    

Then sleeps for 2 seconds...

---

### ✅ Step 6: `Thread One` sets the name and unlocks

Finally:

```
the name of the patient is set to - Thread One 
```

---

## 🔁 Timeline Visualization

```
[Thread two]       ---> prints trying to acquire lock
                    ---> acquires lock
                    ---> sleeps 2s
                    ---> prints set name to Thread two
                    ---> releases lock

[Thread One]       ---> prints trying to acquire lock
                    ---> waits (blocked at lock.lock())
                    ---> acquires lock
                    ---> sleeps 2s
                    ---> prints set name to Thread One
                    ---> releases lock
```

✅ You can see that **`ReentrantLock` guarantees mutual exclusion**: only one thread modifies the `Patient` at a time.

---

## 📌 Summary

|Line|Meaning|
|---|---|
|`trying to acquirelock`|Printed before attempting to acquire lock (outside critical section)|
|`acquired lock by...`|Thread actually acquires lock|
|`Thread.sleep(2000)`|Holds the lock to simulate long operation|
|Second thread waits silently|Because `.lock()` is blocking|
|`lock.unlock()`|Frees the lock for next thread|

---

Let me know if you want to see how this would behave using `synchronized` instead of `ReentrantLock` — it behaves similarly!