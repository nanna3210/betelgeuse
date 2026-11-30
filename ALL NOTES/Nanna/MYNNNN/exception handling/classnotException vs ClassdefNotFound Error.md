---
notion_page_id: 3f5db6aa-17a8-8177-86bc-f5f188f21d5d
---
Great question! `NoClassDefFoundError` and `ClassNotFoundException` both relate to **class loading issues**, but they are **not the same**, and they occur in **different situations**.

Let’s compare them clearly:

---

## 🔹 `ClassNotFoundException` (Checked Exception)

|Feature|Description|
|---|---|
|**Type**|❗ Checked Exception (must be handled or declared)|
|**When it occurs**|When the **JVM or class loader can't find the class at runtime** via `Class.forName()` or similar reflective methods|
|**Typical cause**|Class **not found in classpath**, or **wrong class name** passed to loader|
|**Fix**|Check classpath, ensure `.class` is available, or correct class name|

### 🔸 Example:

```java
Class.forName("com.example.Foo");  // throws ClassNotFoundException if Foo.class not found
```

---

## 🔹 `NoClassDefFoundError` (Unchecked Error)

|Feature|Description|
|---|---|
|**Type**|❗ Unchecked **Error** (extends `Error`, not `Exception`)|
|**When it occurs**|When the class was **available at compile time**, but **missing at runtime**|
|**Typical cause**|A dependent class was **removed, renamed, or corrupted** after compilation|
|**Fix**|Ensure all dependent `.class` files are present at runtime|

### 🔸 Example:

```java
Foo foo = new Foo();  // Foo.class compiled fine, but missing during runtime → NoClassDefFoundError
```

---

## 🔍 Key Differences

|Feature|`ClassNotFoundException`|`NoClassDefFoundError`|
|---|---|---|
|Type|**Checked Exception**|**Runtime Error**|
|When does it occur?|Class not found **during reflective loading**|Class was present at compile time, but **not at runtime**|
|Typical method that causes it|`Class.forName("...")`|Normal class usage (`new`, static ref, etc.)|
|Can you catch it?|✅ Yes|❌ Generally not — it’s an Error|
|Who throws it?|You (indirectly), via reflection|JVM|

---

## 🔁 Quick Analogy

|Scenario|What you get|
|---|---|
|You ask JVM: “Load a class by name” (`Class.forName("X")`) and it's missing|`ClassNotFoundException`|
|You use a class directly (`new X()`), it compiled fine, but it's missing at runtime|`NoClassDefFoundError`|

---

## 🧪 Real Example to Demonstrate Both

### Step 1: Compile a class using another

```java
// File: A.java
public class A {
    public void sayHi() {
        System.out.println("Hi from A");
    }
}

// File: B.java
public class B {
    public static void main(String[] args) {
        A a = new A();
        a.sayHi();
    }
}
```

Now compile both:

```bash
javac A.java B.java
```

### Step 2: Delete `A.class`

```bash
rm A.class
```

### Step 3: Run `B`:

```bash
java B
```

### ✅ Result:

```
Exception in thread "main" java.lang.NoClassDefFoundError: A
```

---

## ✅ Summary Table

|Aspect|`ClassNotFoundException`|`NoClassDefFoundError`|
|---|---|---|
|Type|Checked Exception|Unchecked Error|
|When?|Dynamic loading via reflection|Normal class use but class missing|
|Recoverable?|Yes (can handle with try-catch)|No (indicates serious error)|
|Occurs at compile time?|No|No|
|Occurs at runtime?|Yes|Yes|

---

Let me know if you’d like a code demo or a visual diagram!