---
notion_page_id: 3f5db6aa-17a8-81fb-ade1-e86aa4e43e52
---
Got it 👍 Nanna. Let me create a **structured tutorial** for you using your own example (`Pizza`, `BasePizza`, `CheeseBurstDecorator`, `JalepanoDecorator`) and summarize **all your doubts + clarifications**.

---

# 🎯 Tutorial: Decorator Pattern in Java (With Pizza Example)

The **Decorator Pattern** lets you dynamically add new behaviors or responsibilities to an object _without modifying its original class_.

---

## 1. Basic Setup

You started with `Pizza` as an **interface**:

```java
public interface Pizza {
    String getDescription();
    double getCost();
}
```

✅ Using an **interface** is perfectly fine here.  
Alternative: You can use an **abstract class** if you want to provide some _default implementations_ or _common logic_.

---

## 2. Base Implementation

Your **base pizza**:

```java
public class BasePizza implements Pizza {
    @Override
    public String getDescription() {
        return "Plain Pizza";
    }

    @Override
    public double getCost() {
        return 100.0;
    }
}
```

---

## 3. The Decorator Superclass

To avoid repeating code, you create an **abstract decorator**:

```java
public abstract class PizzaDecorator implements Pizza {
    protected Pizza pizza; // Composition

    public PizzaDecorator(Pizza pizza) {
        this.pizza = pizza;
    }
}
```

⚡ Key point:  
Every **decorator** _is-a_ `Pizza` (because it implements `Pizza`)  
and _has-a_ `Pizza` (through composition).

---

## 4. Concrete Decorators

### Cheese Burst Decorator:

```java
public class CheeseBurstDecorator extends PizzaDecorator {
    public CheeseBurstDecorator(Pizza pizza) {
        super(pizza);
    }

    @Override
    public String getDescription() {
        return pizza.getDescription() + ", Cheese Burst";
    }

    @Override
    public double getCost() {
        return pizza.getCost() + 50.0;
    }
}
```

### Jalepano Decorator:

```java
public class JalepanoDecorator extends PizzaDecorator {
    public JalepanoDecorator(Pizza pizza) {
        super(pizza);
    }

    @Override
    public String getDescription() {
        return pizza.getDescription() + ", Jalepano";
    }

    @Override
    public double getCost() {
        return pizza.getCost() + 30.0;
    }
}
```

---

## 5. Using the Decorators

```java
public class Main {
    public static void main(String[] args) {
        Pizza pizza = new JalepanoDecorator(
                          new CheeseBurstDecorator(
                              new BasePizza()
                          )
                      );

        System.out.println("Description: " + pizza.getDescription());
        System.out.println("Cost: " + pizza.getCost());
    }
}
```

✅ Output:

```
Description: Plain Pizza, Cheese Burst, Jalepano
Cost: 180.0
```

---

## 6. 🔑 Doubts You Had (and Answers)

### ❓ What if I have **two or more abstract methods** in `Pizza`?

✔ No issue. All decorators must implement them.  
Example: You already have `getDescription()` and `getCost()`.

---

### ❓ Can I make the decorator’s `pizza` field **private**?

✔ Yes, making it **private** is better (encapsulation).  
We don’t want child decorators to directly manipulate it.  
So:

```java
private Pizza pizza;
```

is a **good practice**.

---

### ❓ Why use **abstract class** vs **interface** for Pizza?

- **Interface** → pure contract, no shared code.
    
- **Abstract class** → useful if you want default implementations or partially shared code.
    

Since `Pizza` only defines behavior (no default logic), **interface is fine** ✅.

---

### ❓ Is it good practice to hold:

```java
JalepanoDecorator jalepanoDecorator = new JalepanoDecorator(...);
```

✔ Not necessary.  
Best practice is to declare it as the **type of the abstraction**:

```java
Pizza pizza = new JalepanoDecorator(...);
```

This way, your code is flexible and loosely coupled.

---

### ❓ So every class extending `PizzaDecorator` is also a Pizza?

✔ Exactly. Because `PizzaDecorator` implements `Pizza`, all its children are **Pizza** too.

---

## 7. Best Practices Recap

✅ Use **interfaces** for base contract (`Pizza`).  
✅ Use an **abstract decorator** to avoid duplicate code.  
✅ Keep the wrapped object **private** for encapsulation.  
✅ Always **program to an interface**:

```java
Pizza pizza = new JalepanoDecorator(new CheeseBurstDecorator(new BasePizza()));
```

❌ Don’t tie your code to concrete classes unless absolutely needed.  
✅ Decorators should be **composable** and follow **Open-Closed Principle** (add features without modifying existing code).

---

# 🚀 Final Takeaway

The **Decorator Pattern** is powerful when you want to **extend behavior at runtime**.  
In your Pizza example:

- `BasePizza` = core object
    
- `CheeseBurstDecorator` / `JalepanoDecorator` = additional features
    
- You can keep stacking decorators without changing existing code.
    

---

👉 Would you like me to also draw you a **UML diagram** of this Pizza Decorator flow (so you can visually remember it later)?
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

