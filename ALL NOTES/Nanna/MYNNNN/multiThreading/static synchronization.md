---
notion_page_id: 3f5db6aa-17a8-815a-a8a4-d6fd7bbb898d
---
You're referring to **class-level locking** in Java — an important concept for managing concurrency when multiple threads interact with **static data or behavior**.

Let’s break this down step-by-step and explain it **clearly and practically**.

---

## 🔐 **"Every class in Java has a unique lock"** — What does that mean?

In Java, each `.class` object (like `Printer.class`) has an **intrinsic lock**. This lock is **shared across all instances** of that class.

When you write:

```java
synchronized(Printer.class) {
    // critical section
}
```

Or:

```java
public static synchronized void someStaticMethod() {
    // critical section
}
```

You're acquiring the **class-level lock**, which is the lock on `Printer.class`.

---

## 🧵 **What happens when a thread calls a static synchronized method?**

1. The thread tries to acquire the **class-level lock** (lock on `ClassName.class`).
    
2. Once it acquires it, **no other thread can enter any other static synchronized method of that class**.
    
3. However, other types of methods are **not blocked**, because they use **a different lock**.
    

---

## ✅ Other Threads Can Still Execute:

|Method Type|Can other threads execute it while class-level lock is held?|Why?|
|---|---|---|
|Normal static methods|✅ Yes|Not synchronized — no lock|
|Normal instance methods|✅ Yes|Not synchronized — no lock|
|Synchronized instance methods|✅ Yes|Use **object-level lock** (on `this`), not class lock|

---

## 🔑 Signature of Class-level Locking Block:

```java
synchronized (ClassName.class) {
    // synchronized block with class-level lock
}
```

This is equivalent to a `static synchronized` method. For example:

```java
public class Printer {
    public static void printConfig() {
        synchronized (Printer.class) {
            System.out.println("Printing config...");
        }
    }
}
```

Or you could just write:

```java
public static synchronized void printConfig() {
    System.out.println("Printing config...");
}
```

Both acquire the **class-level lock**, preventing **other static synchronized methods** from executing simultaneously.

---

## 🧪 Practical Example:

```java
public class Printer {

    public static synchronized void staticSyncMethod() {
        System.out.println(Thread.currentThread().getName() + " - in staticSyncMethod");
        try { Thread.sleep(2000); } catch (InterruptedException e) {}
    }

    public void instanceSyncMethod() {
        synchronized (this) {
            System.out.println(Thread.currentThread().getName() + " - in instanceSyncMethod");
        }
    }

    public static void staticMethod() {
        System.out.println(Thread.currentThread().getName() + " - in staticMethod");
    }

    public void normalInstanceMethod() {
        System.out.println(Thread.currentThread().getName() + " - in normalInstanceMethod");
    }
}
```

If `Thread A` is in `staticSyncMethod()`, then:

- **Thread B cannot enter another `static synchronized` method**, because the **class lock is held**.
    
- But **Thread B can** enter:
    
    - `staticMethod()`
        
    - `normalInstanceMethod()`
        
    - `instanceSyncMethod()` (if it has a different object or the same, but not already locked)
        

---

## 📌 Summary

- Static synchronized → uses **class-level lock**.
    
- Instance synchronized → uses **object-level lock**.
    
- Static normal → no lock.
    
- Instance normal → no lock.
    

This allows different parts of a program to **run concurrently** without always blocking each other.

Let me know if you'd like a visual diagram or a multithreaded demo using this.