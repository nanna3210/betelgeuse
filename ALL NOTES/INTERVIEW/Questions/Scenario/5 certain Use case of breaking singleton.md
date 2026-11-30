---
notion_page_id: 3f5db6aa-17a8-81ee-b5d2-e7daff5b2c63
---

Let’s carefully unpack what you described 👇

---

### 1. `Cloneable` in Java

- `Cloneable` is a **marker interface** (it has no methods).
    
- Its purpose is to tell the **JVM runtime** that an object is eligible for cloning through `Object.clone()`.
    
- Without implementing `Cloneable`, if you call `clone()`, the JVM throws a `CloneNotSupportedException`.
    

---

### 2. `Object.clone()`

- In `java.lang.Object`, the `clone()` method is **protected**.
    
- This means it is **not accessible** outside the class hierarchy (unless you override and make it `public`).
    
- That’s why usually you override `clone()` in your own class and declare it as `public`.
    

Example:

```java
class CommonUtils implements Cloneable {
    @Override
    public Object clone() throws CloneNotSupportedException {
        return super.clone(); // calls Object.clone()
    }
}
```

Now, `CommonUtils` has a **public clone()** method.

---

### 3. Subclassing a `Cloneable`-enabled class

If you extend `CommonUtils` in another class (say `Printer`):

```java
class Printer extends CommonUtils {
    // no need to override clone() unless you want custom cloning
}
```

- Since `CommonUtils` already **exposed** `clone()` as public,
    
- `Printer` automatically **inherits a public clone()**.
    
- So you can call:
    

```java
Printer p1 = new Printer();
Printer p2 = (Printer) p1.clone(); // works fine
```

---

✅ **So yes, your statement is correct**:

- You created a `CommonUtils` class implementing `Cloneable`.
    
- You overrode `clone()` and made it `public`.
    
- Then your `Printer` class extends `CommonUtils`, so it **inherits the public clone method**.
    

---

Would you like me to also show you 🔥 how to make `clone()` **deep clone** instead of shallow clone, since by default `Object.clone()` only performs shallow copy?
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

