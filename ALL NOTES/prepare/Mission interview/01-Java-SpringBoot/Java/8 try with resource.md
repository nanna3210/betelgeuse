---
notion_page_id: 3f5db6aa-17a8-811d-b270-e79612e5789d
---
Alright — let’s go **deep** into **try-with-resources** so you fully understand it.

---

## 🔵 **What is try-with-resources?**

Try-with-resources is a **Java language feature** introduced in **Java 7** (as part of **Project Coin**).

👉 It’s used to **automatically close resources** (like files, sockets, DB connections) **without needing explicit `finally` blocks**.

---

## 🟢 **The Problem Before Java 7**

Before Java 7, closing resources was **manual**:

```java
BufferedReader br = null;
try {
    br = new BufferedReader(new FileReader("data.txt"));
    System.out.println(br.readLine());
} catch (IOException e) {
    e.printStackTrace();
} finally {
    if (br != null) {
        try {
            br.close(); // MUST close manually
        } catch (IOException e) {
            e.printStackTrace();
        }
    }
}
```

⚠️ Problems:

- Lots of **boilerplate code**.
    
- Easy to **forget** `close()`.
    
- Easy to cause **resource leaks**.
    

---

## 🟠 **The Solution: Try-with-resources**

Since Java 7:

```java
try (BufferedReader br = new BufferedReader(new FileReader("data.txt"))) {
    System.out.println(br.readLine());
} catch (IOException e) {
    e.printStackTrace();
}
```

✅ **No `finally` block needed**.  
✅ Java **automatically calls `br.close()`** after the try block ends — even if there’s an exception.

---

## 🔴 **Key Rules of Try-with-Resources**

### 1️⃣ **The resource must implement `AutoCloseable`**

- `AutoCloseable` is an interface with one method:
    
    ```java
    void close() throws Exception;
    ```
    
- All standard “closeable” things (like `BufferedReader`, `FileInputStream`, `Connection`, etc.) implement either:
    
    - `AutoCloseable`
        
    - or `Closeable` (older, from Java 5, which extends `AutoCloseable`).
        

❌ If a class does **not** implement `AutoCloseable`, you **cannot** use it in try‑with‑resources.

---

### 2️⃣ **Multiple resources allowed**

You can declare **more than one resource**:

```java
try (
    BufferedReader br = new BufferedReader(new FileReader("data.txt"));
    PrintWriter pw = new PrintWriter(new FileWriter("out.txt"))
) {
    pw.println(br.readLine());
}
```

✅ Java will:

1. **Close `pw` first**.
    
2. Then **close `br`**.  
    (→ resources are closed in **reverse order** of creation.)
    

---

### 3️⃣ **Resources are closed even if an exception is thrown**

- If something throws inside the try block, Java **still closes all resources**.
    

---

### 4️⃣ **Suppressed Exceptions**

- If `close()` also throws an exception, it doesn’t override the original exception from the try block.
    
- Instead, it gets stored as a **suppressed exception**.
    

```java
try (MyResource r = new MyResource()) {
    throw new RuntimeException("main exception");
}
```

If `close()` also throws, you’ll see:

```
Exception in thread "main" java.lang.RuntimeException: main exception
    Suppressed: java.lang.Exception: from close()
```

✅ You can retrieve them with `Throwable.getSuppressed()`.

---

### 5️⃣ **Since Java 9 – Effectively Final Resources**

From **Java 9 onwards**, you don’t have to declare the resource inside the `try()`.  
You can pass an **already existing variable** (if it’s effectively final):

```java
BufferedReader br = new BufferedReader(new FileReader("data.txt"));
try (br) {   // ✅ valid since Java 9
    System.out.println(br.readLine());
}
```

---

## 🟣 **How Does It Work Under the Hood?**

The compiler rewrites:

```java
try (BufferedReader br = new BufferedReader(...)) {
    // use br
}
```

…into something like:

```java
BufferedReader br = new BufferedReader(...);
Throwable primaryEx = null;
try {
    // use br
} catch (Throwable t) {
    primaryEx = t;
    throw t;
} finally {
    if (br != null) {
        if (primaryEx != null) {
            try {
                br.close();
            } catch (Throwable closeEx) {
                primaryEx.addSuppressed(closeEx);
            }
        } else {
            br.close();
        }
    }
}
```

👉 This explains **suppressed exceptions** and **reverse order closing**.

---

## 🟤 **Common Classes Used in Try-with-Resources**

✅ File / I/O:

- `BufferedReader`, `BufferedWriter`
    
- `FileReader`, `FileWriter`
    
- `FileInputStream`, `FileOutputStream`
    

✅ JDBC:

- `Connection`, `Statement`, `ResultSet`
    

✅ Networking:

- `Socket`, `ServerSocket`
    

✅ Others:

- `ZipFile`, `Scanner`, etc.
    

---

## ⚫ **Back to Your Case: `ExecutorService`**

- In **Java 17 and below**: `ExecutorService` **does NOT implement `AutoCloseable`**, so **you can’t use try‑with‑resources**.
    
- In **Java 19+**: it **does implement `AutoCloseable`**, so you **can**.
    

---

## ✅ **Summary**

- ✅ **try‑with‑resources** simplifies code and prevents leaks by **automatically calling `close()`**.
    
- ✅ Only objects that **implement `AutoCloseable`** (or `Closeable`) can be used.
    
- ✅ Multiple resources allowed; closed in **reverse order**.
    
- ✅ Exceptions from `close()` become **suppressed** exceptions.
    
- ✅ From **Java 9+**, you can pass existing variables into `try()`.
    
- ✅ From **Java 19**, even `ExecutorService` became `AutoCloseable`.
    

---

👉 Would you like me to **draw a flow diagram** (how try‑with‑resources works internally with open, try block, close, suppressed exceptions)?