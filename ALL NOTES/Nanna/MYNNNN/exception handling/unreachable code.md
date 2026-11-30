---
notion_page_id: 3f5db6aa-17a8-811c-80b0-cd54f710059f
---
You're absolutely right — and this is a key concept in Java's **control flow analysis**.

Let’s break it down clearly:

---

## ✅ Statement:

> If we write any statement **after a `throw`**, we get a **compile-time error**:  
> **"unreachable code"**

### ❓ Why?

Because the Java compiler **knows** that once a `throw` statement executes, the **method will exit immediately** (either by propagating the exception or ending execution if not caught).

So, **any code written after `throw` will never be executed** — and the compiler flags this as a logical error.

---

### 🔥 Example:

```java
public class Test {
    public static void main(String[] args) {
        throw new RuntimeException("Boom!");
        System.out.println("This will not compile!"); // ❌ Unreachable code
    }
}
```

### 🧨 Compile-time error:

```
error: unreachable statement
        System.out.println("This will not compile!");
        ^
```

---

## 🔍 What's really happening?

The compiler sees:

- `throw new ...`
    
- and knows that **no code beyond that point can be reached**
    
- so it marks it as **unreachable**, and Java **does not allow unreachable code** to exist in a valid program
    

---

## ✅ Valid Version:

If you **guard the throw in an if-block**, it becomes conditionally reachable:

```java
public class Test {
    public static void main(String[] args) {
        if (true) {
            throw new RuntimeException("Boom!");
        }

        // still unreachable in this specific case, but Java doesn't flag it because it's conditionally reachable
        System.out.println("Now it's syntactically okay"); // ✅ Compiles
    }
}
```

---

## 🧠 Summary

|Concept|Explanation|
|---|---|
|`throw` ends method execution|Like `return`, `throw` immediately exits the method|
|Code after `throw` is unreachable|JVM will never get there, so compiler flags it as error|
|Java forbids unreachable code|For safety, maintainability, and correctness|
|Exception: conditional `throw`|If `throw` is inside `if` or other block, code **may be considered reachable**|

---

Let me know if you'd like to see how this applies with `return`, `break`, or infinite loops too!