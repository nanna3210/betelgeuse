---
notion_page_id: 3f5db6aa-17a8-8107-89f8-ccdcb68101a9
---
Great! Let’s **slow down** and explain the `Person` and `MyTask` program step-by-step in **simple terms**.

---

### 🧾 Full Code First:

```java
class MyTask implements Runnable {
    @Override
    public void run() {
        Person p = new Person();  // Step 1
        p.name = Thread.currentThread().getName();  // Step 2
        System.out.println(p.name);  // Step 3
    }
}

class Person {
    String name;  // just one field
}

public class Main {
    public static void main(String[] args) {
        Thread t1 = new Thread(new MyTask(), "Thread-1");
        Thread t2 = new Thread(new MyTask(), "Thread-2");

        t1.start();
        t2.start();
    }
}
```

---

### 🔍 Now Let's Understand Line-by-Line

---

## 🧩 Class: `Person`

```java
class Person {
    String name;
}
```

This is a **simple class** with one field:

- `String name`: This will store the name of the person (in our case, the thread name).
    

---

## 🔄 Class: `MyTask`

```java
class MyTask implements Runnable {
    @Override
    public void run() {
        Person p = new Person();  // Line A
        p.name = Thread.currentThread().getName();  // Line B
        System.out.println(p.name);  // Line C
    }
}
```

### What happens in the `run()` method?

- **Line A**: A new `Person` object is created.
    
    - Stored in **heap memory**
        
    - The reference variable `p` is stored in the **thread’s own stack**
        
- **Line B**: `p.name` is set to the **name of the current thread** (like `"Thread-1"` or `"Thread-2"`).
    
- **Line C**: Print the name → e.g., `Thread-1` or `Thread-2`
    

---

## 🧪 Main Method

```java
public class Main {
    public static void main(String[] args) {
        Thread t1 = new Thread(new MyTask(), "Thread-1");
        Thread t2 = new Thread(new MyTask(), "Thread-2");

        t1.start();
        t2.start();
    }
}
```

- Creates **two threads**:
    
    - `t1` runs `MyTask`, thread name is `"Thread-1"`
        
    - `t2` runs `MyTask`, thread name is `"Thread-2"`
        
- When each thread runs, it will:
    
    1. Create its own `Person` object
        
    2. Set the name to its thread name
        
    3. Print that name
        

---

## 🧠 Final Output (Expected)

You may see:

```
Thread-1
Thread-2
```

(or in any order, because threads run independently)

---

### ✅ Summary

|Thread|Creates `Person` object?|What is printed?|
|---|---|---|
|Thread-1|Yes|"Thread-1"|
|Thread-2|Yes|"Thread-2"|

Each thread has **its own Person object**, so no conflict, no sharing.

---

Let me know if you'd like a diagram of the memory too — or what happens when threads share the same object.