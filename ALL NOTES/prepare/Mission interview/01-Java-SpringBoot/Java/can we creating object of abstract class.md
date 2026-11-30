---
notion_page_id: 3f5db6aa-17a8-81c3-8643-f390b1be4fe3
---
Great question, Nanna!

---

## ❌ **No, you cannot create an object of an abstract class directly** in Java.

### Because:

> An **abstract class is incomplete** — it may have abstract methods (without a body), so Java **doesn't allow instantiating it** directly.

---

## ✅ But... You **can** create:

1. **References** to an abstract class.
    
2. **Objects of concrete subclasses** of the abstract class.
    
3. **Anonymous inner class** instances (special case).
    

---

## ✅ Example 1: **Cannot instantiate abstract class directly**

```java
abstract class Animal {
    abstract void sound();
}
```

```java
public class Main {
    public static void main(String[] args) {
        // ❌ Error: Cannot instantiate the type Animal
        Animal a = new Animal(); // ❌ Compilation error
    }
}
```

---

## ✅ Example 2: **Instantiate subclass of abstract class**

```java
abstract class Animal {
    abstract void sound();
}

class Dog extends Animal {
    @Override
    void sound() {
        System.out.println("Bark");
    }
}

public class Main {
    public static void main(String[] args) {
        Animal a = new Dog();  // ✅ Valid
        a.sound();             // Output: Bark
    }
}
```

---

## ✅ Example 3: **Using Anonymous Inner Class**

You can create an object using an **anonymous class** if you only need it once:

```java
abstract class Animal {
    abstract void sound();
}

public class Main {
    public static void main(String[] args) {
        Animal a = new Animal() {
            @Override
            void sound() {
                System.out.println("Roar from anonymous class");
            }
        };

        a.sound();  // Output: Roar from anonymous class
    }
}
```

---

## 🧾 Summary:

|Action|Allowed?|Notes|
|---|---|---|
|`new AbstractClass()`|❌ No|Direct instantiation is not allowed|
|`new SubclassOfAbstract()`|✅ Yes|If subclass is concrete|
|Anonymous inner class of abstract|✅ Yes|Allows single-use implementation|

---

Let me know if you want to see abstract classes used in real-world frameworks like Spring or JavaFX!