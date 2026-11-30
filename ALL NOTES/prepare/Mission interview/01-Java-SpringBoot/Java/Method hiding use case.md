---
notion_page_id: 3f5db6aa-17a8-816a-b50b-ec0b9229f06f
---
Great question! While **method hiding** (i.e., defining a `static` method in a subclass with the same signature as one in the superclass) is **allowed** in Java, it is **rarely used intentionally in real-world applications**.

That said, here’s a breakdown of:

---

## ✅ **What method hiding is for — and when it might be used**

---

### 🔷 1. **Library or API Evolution (Backward Compatibility)**

Imagine you're maintaining a library:

```java
// v1 of your API
public class Logger {
    public static void log(String message) {
        System.out.println("LOG: " + message);
    }
}
```

In a newer version, you might want to change the logging behavior in a subclass:

```java
public class AdvancedLogger extends Logger {
    public static void log(String message) {
        System.out.println("ADVANCED LOG: " + message.toUpperCase());
    }
}
```

Even though this is **method hiding**, not overriding, it lets advanced users call:

```java
AdvancedLogger.log("hello");
```

without affecting legacy users still calling:

```java
Logger.log("hello");
```

> ✅ This helps with API evolution without breaking old code.

---

### 🔷 2. **To clarify behavior in utility classes**

For example:

```java
class MathUtils {
    public static void printType() {
        System.out.println("Generic MathUtils");
    }
}

class GeometryUtils extends MathUtils {
    public static void printType() {
        System.out.println("Geometry-specific Utils");
    }
}
```

This setup allows:

```java
MathUtils.printType();     // Generic MathUtils
GeometryUtils.printType(); // Geometry-specific Utils
```

✅ You can "group" utility methods under subclass-specific categories without touching instance behavior.

---

### 🔷 3. **To Educate / Demonstrate Java Behavior (like you're doing now!)**

In real-world enterprise codebases, **method hiding is more often a byproduct of mistakes** rather than deliberate design.

But it's:

- Used in **Java certification** questions (OCP, SCJP).
    
- Taught in **OOP courses** to highlight the difference between compile-time and runtime behavior.
    

---

## ⚠️ Why method hiding is rarely recommended

|Reason|Explanation|
|---|---|
|❌ Breaks polymorphism|You expect `Child.method()` to be called, but it’s not|
|❌ Confusing|Behavior changes based on reference type, not object type|
|❌ Can introduce subtle bugs|Especially in large codebases with mixed references|

---

## ✅ When to use it?

Use method hiding **only when**:

- You are deliberately **changing static behavior in subclasses** for organizational purposes.
    
- You want to **avoid breaking legacy code** while introducing new static APIs.
    
- You want to **clarify grouping** of static utility logic.
    

---

Let me know if you want a visual example comparing method overriding and hiding in the same codebase!