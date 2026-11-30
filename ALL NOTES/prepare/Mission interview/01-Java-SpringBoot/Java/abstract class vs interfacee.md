---
notion_page_id: 3f5db6aa-17a8-8175-8c1e-fa6673063bf6
---
Great question, Nanna! Let's clearly compare **`abstract class` vs `interface`** in Java — both are used to define contracts or blueprints, but they serve **different purposes** and have **different capabilities**.

---

## 🆚 **Abstract Class vs Interface in Java**

|Feature|**Abstract Class**|**Interface**|
|---|---|---|
|**Purpose**|Base class with partial implementation|Pure abstraction (blueprint for behavior)|
|**Keyword**|`abstract class`|`interface`|
|**Methods**|Can have abstract **and concrete (non-abstract)** methods|All methods are abstract by default (until Java 8+)|
|**Constructors**|✅ Can have constructors|❌ Cannot have constructors|
|**State (fields)**|✅ Can have fields with any access (private, protected)|✅ Can have constants (public static final) only|
|**Access Modifiers on methods**|✅ Can be private, protected, public|🔒 Methods are `public` by default (no `private` before Java 9)|
|**Multiple Inheritance**|❌ Java doesn't support multiple inheritance of classes|✅ A class can implement multiple interfaces|
|**Inheritance keyword**|`extends`|`implements`|
|**Java 8+ changes**|No major change|✅ Can have `default` and `static` methods (Java 8+), `private` (Java 9+)|
|**Use case**|"Is-a" relationship with shared code|"Can-do" relationship with only behavior|

---

## 🔍 Quick Example

### ✅ **Abstract Class Example**

```java
abstract class Animal {
    String name;

    Animal(String name) {
        this.name = name;
    }

    abstract void sound();  // abstract method

    void eat() {
        System.out.println(name + " is eating");
    }
}
```

### ✅ **Interface Example**

```java
interface Flyable {
    void fly();  // implicitly public and abstract
}
```

### ✅ A class using both:

```java
class Bird extends Animal implements Flyable {
    Bird(String name) {
        super(name);
    }

    void sound() {
        System.out.println(name + " tweets");
    }

    public void fly() {
        System.out.println(name + " is flying");
    }
}
```

---

## 🧠 When to Use What?

|If you need...|Use|
|---|---|
|Shared base behavior + some implementation|🔷 `abstract class`|
|Only method declarations (no state/code)|🔶 `interface`|
|Multiple inheritance of types|🔶 `interface`|
|Evolving API with default methods|🔶 `interface` (Java 8+)|

---

## 🧾 Summary

- **Abstract class** = partial blueprint + partial implementation.
    
- **Interface** = 100% behavior contract (now with default/static methods too).
    
- You can **combine both** in real-world designs.
    

---

Let me know if you'd like a cheat sheet or memory tricks to remember when to use abstract classes vs interfaces!