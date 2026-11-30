---
notion_page_id: 3f5db6aa-17a8-8175-b26f-e5cb600d9e0c
---
Here’s a clear and complete breakdown of the **difference between method overloading and method overriding** in Java:

---

### 🧩 1. **Definition**

|Feature|**Method Overloading**|**Method Overriding**|
|---|---|---|
|What it is|Defining **multiple methods** with the **same name** but **different parameters** in the **same class**|Redefining a **parent class method** in a **subclass** with the **same signature**|
|Polymorphism Type|Compile-time polymorphism|Runtime polymorphism|

---

### 🧪 2. **Example**

#### ✅ **Overloading Example (Same Class)**

```java
class Calculator {
    int add(int a, int b) {
        return a + b;
    }

    double add(double a, double b) {
        return a + b;
    }
}
```

#### ✅ **Overriding Example (Parent and Child)**

```java
class Animal {
    void sound() {
        System.out.println("Animal makes sound");
    }
}

class Dog extends Animal {
    @Override
    void sound() {
        System.out.println("Dog barks");
    }
}
```

---

### 🔍 3. **Key Differences**

|Criteria|**Overloading**|**Overriding**|
|---|---|---|
|Class Relationship|Same class|Requires inheritance (Parent–Child)|
|Method Signature|Must differ in parameters (type or count)|Must be **exactly the same** (name, parameters, return type)|
|Return Type|Can be different|Must be same or covariant|
|Access Modifier|Can be anything|Cannot reduce visibility (e.g. public → protected ❌)|
|Static Methods|Can be overloaded|Cannot be overridden — they are hidden|
|Final Methods|Can be overloaded|Cannot be overridden|
|Constructors|Can be overloaded|Cannot be overridden|
|`@Override` annotation|Not used|Commonly used (helps catch mistakes)|
|When it happens|Compile time|Runtime|

---

### 🧠 Real-world Analogy

|Overloading|Overriding|
|---|---|
|Same name, different tools (e.g. print something vs print with format)|Parent behavior changed by child (e.g. generic animal sound vs dog’s bark)|

---

### 🟢 Summary:

- **Overloading** = same method name, **different parameters**, **same class**
    
- **Overriding** = same method name, **same parameters**, **different classes (inheritance)**
    

---

Let me know if you want a Java program that demonstrates both together in action!