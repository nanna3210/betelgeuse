---
notion_page_id: 3f5db6aa-17a8-8162-81d0-ef5e93c5fabd
---
Ahh, I see where you’re stuck, Nanna 👍 — let’s slow it down and untangle this.

The **purpose of the State Pattern** is:

> **Make an object change its behavior when its internal state changes — without using `if/else` or `switch`.**

---

## 🔹 The Roles

1. **`PackageState` (the interface)**
    
    - Defines the _common behavior_ that all states must implement.
        
    - Example: `updateState(PackageContext context)`.
        
    
    ```java
    public interface PackageState {
        void updateState(PackageContext context);
    }
    ```
    
    👉 Think of it as: “Any state must know how to handle an update.”
    

---

2. **Concrete States (`OrderedState`, `ShippedState`, `DeliveredState`)**
    
    - Each one **implements `PackageState`**.
        
    - Each one knows **its own behavior** and **what the next state should be**.
        
    
    ```java
    public class OrderedState implements PackageState {
        @Override
        public void updateState(PackageContext context) {
            System.out.println("Package is ordered, not yet shipped.");
            context.setState(new ShippedState()); // 👈 transition
        }
    }
    ```
    
    👉 So: _When a package is Ordered, next time it should behave like Shipped._
    

---

3. **`PackageContext` (the Context)**
    
    - The "main" object that the client works with.
        
    - It **holds a reference to the current state** (a `PackageState`).
        
    - When you call `context.update()`, it **delegates to the current state**.
        
    
    ```java
    public class PackageContext {
        private PackageState state;
    
        public PackageContext() {
            state = new OrderedState(); // default state
        }
    
        public void setState(PackageState state) {
            this.state = state;
        }
    
        public void update() {
            state.updateState(this); // delegate
        }
    }
    ```
    
    👉 The context itself doesn’t decide behavior — it trusts the current state to decide.
    

---

## 🔹 The Purpose of `PackageContext holding PackageState`

Think of `PackageContext` like the package itself 📦.

- A package can be **Ordered**, **Shipped**, or **Delivered**.
    
- Instead of a `String status = "ORDERED"` and writing a `switch`, we store an actual **state object** inside the package.
    

So:

```java
PackageContext pkg = new PackageContext(); // starts in OrderedState
pkg.update(); // behaves like Ordered
pkg.update(); // behaves like Shipped
pkg.update(); // behaves like Delivered
```

---

## 🔹 Why not just put everything in `PackageContext`?

If you put everything inside `PackageContext`, you’d end up with a big `if/else`:

```java
if (status.equals("ORDERED")) { ... }
else if (status.equals("SHIPPED")) { ... }
else if (status.equals("DELIVERED")) { ... }
```

That’s messy and violates the **Open/Closed Principle**.  
With the State Pattern:

- You can add a new state (e.g., `CancelledState`) by just creating a new class.
    
- You don’t have to touch existing code.
    

---

✅ **Summary in plain English**:

- `PackageState` = rulebook (what all states must do).
    
- `OrderedState`, `ShippedState`, etc. = actual states (they know their behavior + when to move to another state).
    
- `PackageContext` = the package itself, which just **holds the current state** and asks it what to do.
    

---

👉 Do you want me to draw you a **step-by-step flow diagram** showing how the context changes from `OrderedState → ShippedState → DeliveredState` so you can visualize it better?
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

