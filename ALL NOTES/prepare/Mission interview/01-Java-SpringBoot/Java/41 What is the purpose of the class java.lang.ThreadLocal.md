---
notion_page_id: 3f5db6aa-17a8-81d3-9922-e3a8dc4883ef
---

The purpose of the **`java.lang.ThreadLocal`** class is to provide **thread-local variables** — variables that are **unique to each thread** that accesses them.

That means:

- Each thread has its **own, isolated copy** of the variable.
    
- One thread’s value **does not affect** the value seen by another thread.
    
- It’s useful when you want to avoid **synchronization overhead** but still keep per-thread state.
    

---

### **Key Points**

1. **Isolation**:
    
    - Values stored in a `ThreadLocal` are not shared between threads.
        
    - Internally, each thread has a map that stores its own copy of the `ThreadLocal` variables.
        
2. **No Synchronization Needed**:
    
    - Because each thread has its own copy, there is no need to use `synchronized` or other locking mechanisms.
        
3. **Typical Use Cases**:
    
    - Storing per-thread **user sessions** in a web application.
        
    - Holding **database connections** in a thread-safe way.
        
    - Keeping **formatter objects** (e.g., `SimpleDateFormat`), which are **not thread-safe**.
        
    - Keeping **transaction context** or request-specific data without passing it through multiple method calls.
        

---

### **Example:**

```java
public class ThreadLocalExample {
    private static ThreadLocal<Integer> threadLocalValue = ThreadLocal.withInitial(() -> 0);

    public static void main(String[] args) {
        Runnable task = () -> {
            int value = threadLocalValue.get();
            value += 1;
            threadLocalValue.set(value);
            System.out.println(Thread.currentThread().getName() + ": " + threadLocalValue.get());
        };

        Thread t1 = new Thread(task, "Thread-1");
        Thread t2 = new Thread(task, "Thread-2");

        t1.start();
        t2.start();
    }
}
```

**Output:**

```
Thread-1: 1
Thread-2: 1
```

Even though `threadLocalValue` is static, each thread gets its **own value**.

---

### **Important Notes**

- **Memory Leak Risk**: If a thread pool is used, you **must call `remove()`** when the `ThreadLocal` value is no longer needed; otherwise, old data might stay attached to the thread forever.
    
- **Not a Replacement for All Synchronization**: It’s only useful for storing **per-thread** state, not for sharing data.
    

---

If you want, I can also show you **how `ThreadLocal` is implemented internally** with each thread’s internal map. That would make the concept crystal clear.