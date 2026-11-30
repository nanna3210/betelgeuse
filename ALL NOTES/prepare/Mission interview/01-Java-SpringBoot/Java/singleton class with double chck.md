---
notion_page_id: 3f5db6aa-17a8-8173-a8b9-d2b66f53e30b
---
Great question, Nanna!

---

## 🔒 `synchronized(DbConnection.class)` — What it Means

### 🧠 In simple terms:

It tells the JVM:

> “**Only one thread at a time** is allowed to enter this block of code, and all threads must acquire a **lock on the `DbConnection.class` object** before entering.”

---

## 🔍 Let's break it down:

### ✅ `DbConnection.class` is a **Class object**

Every class in Java has an associated special object called its **Class object**, which is created when the class is **first loaded by the JVM**.

When you write:

```java
synchronized(DbConnection.class) {
    // critical section
}
```

You are using that **Class object as a lock (monitor)**. This is important when you're writing code inside a **static method**, because:

- **You don’t have an instance (`this`) to lock on**
    
- So you must lock on something shared: `DbConnection.class`
    

---

### 🔄 When a thread enters:

1. JVM checks: "Is the `DbConnection.class` monitor (lock) free?"
    
2. If yes → Thread enters and holds the lock
    
3. If no → Thread waits (blocked) until the lock is released
    

---

## 📦 Visual Example

```java
public static DbConnection getInstance() {
    if (dbConnection == null) {
        synchronized (DbConnection.class) {
            if (dbConnection == null) {
                dbConnection = new DbConnection("localhost://3306");
            }
        }
    }
    return dbConnection;
}
```

### 🔐 Locking Behavior:

- `synchronized (DbConnection.class)` ensures that **only one thread at a time** can execute the code that creates the singleton object.
    
- The lock is on the `Class` object (`DbConnection.class`) which is shared by **all threads**, so this works even in `static` methods.
    

---

## 🔁 Why Not Use `this`?

Because `this` means the **current object**, and in a `static` method like `getInstance()`, there is **no object — only the class itself**.

```java
// ❌ This won't work in static context
synchronized(this) // Error in static method
```

---

## ✅ Summary

|Expression|Locks On|Used In|
|---|---|---|
|`synchronized(this)`|Current object (instance)|Instance methods|
|`synchronized(SomeClass.class)`|The Class object (shared)|Static methods|

---

So `synchronized(DbConnection.class)` means:

> “Let’s lock on the `DbConnection` class itself so that no other thread can enter this block at the same time, even across all threads and regardless of instances.”

Would you like a visual diagram to show how this lock is shared among threads?