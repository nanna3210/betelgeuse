---
notion_page_id: 3f5db6aa-17a8-813a-8e49-d18ae82980a3
---
Great! Let's clarify the difference in **return type rules** for **method overloading** vs **method overriding** using **simple examples**:

---

## 🔁 1. **Overloading: Return type CAN be different**

In **method overloading**, the return type can be different because **the method signatures are already distinguished by the parameters**.

### ✅ Example:

```java
class Calculator {
    int calculate(int a, int b) {
        return a + b;
    }

    double calculate(double a, double b) {
        return a + b;
    }

    String calculate(String a, String b) {
        return a + b;
    }
}
```

✅ This compiles because the **parameter types differ**, so Java doesn’t care that the return types (`int`, `double`, `String`) are different.

---

## 🚫 Overloading Error (if only return type is different)

```java
class Calculator {
    int calculate(int a, int b) {
        return a + b;
    }

    // ❌ Compile-time error: Same parameters, different return type
    double calculate(int a, int b) {
        return a + b;
    }
}
```

🔴 **Error**: Java says “duplicate method” because the parameters are the same — changing only the return type is **not enough** to overload.

---

## 🔁 2. **Overriding: Return type must be SAME or COVARIANT**

In **overriding**, the return type must be:

- Exactly the same  
    **OR**
    
- A **subclass** (called a _covariant return type_)
    

---

### ✅ Example with Same Return Type:

```java
class Animal {
    Animal getAnimal() {
        return new Animal();
    }
}

class Dog extends Animal {
    @Override
    Animal getAnimal() {
        return new Dog(); // OK — same return type
    }
}
```

---

### ✅ Example with Covariant Return Type:

```java
class Animal {
    Animal getAnimal() {
        return new Animal();
    }
}

class Dog extends Animal {
    @Override
    Dog getAnimal() {
        return new Dog(); // ✅ OK — Dog is a subclass of Animal
    }
}
```

✅ This is called **covariant return type** — allowed in Java 5 and later.

---

### 🚫 Invalid Overriding Example (Unrelated Return Type):

```java
class Animal {
    Animal getAnimal() {
        return new Animal();
    }
}

class Dog extends Animal {
    // ❌ Error: String is not a subtype of Animal
    @Override
    String getAnimal() {
        return "Not Allowed";
    }
}
```

---

## ✅ Summary Table

|Feature|Overloading|Overriding (same class hierarchy)|
|---|---|---|
|Can change return type?|✅ Yes (if parameters differ)|✅ Only if return type is covariant|
|Only return type differs|❌ Not allowed|❌ Not allowed|
|Return type unrelated|✅ In overloading|❌ In overriding|

---

Let me know if you’d like a compiled demo with class and output for these!