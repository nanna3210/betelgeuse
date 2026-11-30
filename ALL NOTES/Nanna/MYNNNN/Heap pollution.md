---
notion_page_id: 3f5db6aa-17a8-814a-8a12-f4142387837c
---
### 💥 What is **Heap Pollution** in Java?

**Heap pollution** occurs when a variable of a **parameterized type** (like `List<String>`) refers to an object that **does not match its generic type** (e.g., `List<Integer>` or raw type).  
This can lead to **runtime exceptions**, usually `ClassCastException`, even though the code may compile with warnings.

---

### 🧠 Why it happens:

Due to **type erasure**, Java erases generic type information at runtime. So:

```java
List<String> list = new ArrayList<>();
```

and

```java
List<Integer> list = new ArrayList<>();
```

are **both just `List`** at runtime — the type information (`String`, `Integer`) is **erased**. This allows incompatible assignments to sneak in when generics are not used safely.

---

### 🔥 Example of Heap Pollution:

```java
import java.util.*;

public class HeapPollutionExample {

    public static void main(String[] args) {
        List<String> list = new ArrayList<>();
        addUnsafe(list);
        String s = list.get(0); // 💥 ClassCastException
        System.out.println(s);
    }

    @SuppressWarnings("unchecked")
    static void addUnsafe(List list) {
        list.add(10); // adds Integer into List<String>
    }
}
```

#### Output:

```
Exception in thread "main" java.lang.ClassCastException: java.lang.Integer cannot be cast to java.lang.String
```

---

### ✅ How to Prevent Heap Pollution:

1. **Avoid mixing raw types with generics**
    
2. **Use @SafeVarargs** and only when you're sure it's safe
    
3. **Do not use generic varargs unsafely**
    

---

### ⚠️ Common Sources of Heap Pollution:

|Source|Why it’s dangerous|
|---|---|
|Raw types|Type checks are bypassed|
|Varargs with generics|Generic arrays aren't type-safe|
|Unchecked casts|Break type assumptions|

---

### ✅ Summary

- **Heap pollution** = assigning a parameterized type to a reference of an incompatible type at runtime.
    
- Caused by **type erasure**, **raw types**, or **unsafe casts**.
    
- Can lead to **runtime crashes** (`ClassCastException`).
    
- Avoid by writing **type-safe**, **generic-aware** code.
    

Let me know if you’d like an example with `@SafeVarargs` and heap pollution protection.