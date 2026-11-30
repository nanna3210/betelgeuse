---
notion_page_id: 3f5db6aa-17a8-81b0-b451-d54016362bf3
---
This is a **very important core Java concept**.  
Let’s explain it **clearly, precisely, and with execution flow**, especially for a class that **extends `Thread`**.

---

## 1️⃣ When you call `start()`

```java
class MyThread extends Thread {
    public void run() {
        System.out.println(Thread.currentThread().getName());
    }
}

MyThread t = new MyThread();
t.start();
```

### ✅ What happens internally

1. JVM checks thread state (`NEW`)
    
2. Creates a **new OS-level thread**
    
3. That new thread calls `run()`
    
4. Code runs **in parallel** with main thread
    

### 🔹 Output (example)

```
Thread-0
```

- `run()` executes in **a different thread**
    
- True **multithreading**
    

---

## 2️⃣ When you call `run()` directly

```java
MyThread t = new MyThread();
t.run();
```

### ❌ What happens

1. **No new thread is created**
    
2. `run()` is treated like a **normal method call**
    
3. Executes in the **current thread (main)**
    

### 🔹 Output

```
main
```

- No concurrency
    
- No thread lifecycle change
    
- No scheduling by JVM
    

---

## 3️⃣ Key Differences (Side-by-side)

|Aspect|`start()`|`run()`|
|---|---|---|
|Creates new thread|✅ Yes|❌ No|
|Calls `run()` internally|✅ Yes|❌ No|
|Executes concurrently|✅ Yes|❌ No|
|Thread state change|NEW → RUNNABLE|No change|
|JVM / OS involvement|✅ Yes|❌ No|
|Can be called twice|❌ No|✅ Yes|

---

## 4️⃣ Thread state explanation

### Using `start()`

```
NEW → RUNNABLE → (RUNNING / WAITING / BLOCKED) → TERMINATED
```

### Using `run()`

```
No state change
```

---

## 5️⃣ Why `run()` exists at all?

Because `Thread` implements `Runnable`:

```java
public class Thread implements Runnable
```

- `run()` defines **what the thread does**
    
- `start()` defines **how the thread starts**
    

This separation allows:

- Thread pools
    
- Executors
    
- Reusable tasks
    

---

## 6️⃣ Real-world analogy 🧠

🚗 **Car example**

|Action|Meaning|
|---|---|
|`start()`|Start the engine and drive|
|`run()`|Push the car manually|

---

## 7️⃣ Common interview trap ⚠️

❓ _“If I override `run()`, why can’t I call it directly?”_

✔ You **can**, but:

- It won’t create a new thread
    
- It defeats multithreading
    

---

## 🔑 Interview-ready final answer

> **Calling `start()` creates a new thread and executes `run()` concurrently, whereas calling `run()` directly executes it as a normal method in the current thread without creating a new thread.**

---

If you want next:

- Why `Runnable` is preferred over extending `Thread`
    
- Difference between `Thread` and `ExecutorService`
    
- How JVM schedules threads
    
- Example showing race condition difference
    

Just tell me 👍