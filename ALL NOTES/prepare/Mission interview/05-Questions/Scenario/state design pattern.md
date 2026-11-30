---
notion_page_id: 3f5db6aa-17a8-8133-9f02-e8e1571707c7
---
Perfect pick again, Nanna 👌 — the **State Design Pattern** is one of the most useful behavioral design patterns, especially when you have objects whose behavior **changes depending on their internal state**.

Let’s break it down step by step 👇

---

# 🔹 1. The Cause (Why do we need it?)

Suppose you’re modeling an object (say a **Package delivery system**).  
A package can be in different states:

- **Ordered**
    
- **Shipped**
    
- **Delivered**
    

If you use plain `if/else` or `switch`, you’d end up with code like this:

```java
public void updateStatus() {
    switch (status) {
        case "ORDERED":
            System.out.println("Package is ordered.");
            break;
        case "SHIPPED":
            System.out.println("Package is shipped.");
            break;
        case "DELIVERED":
            System.out.println("Package delivered.");
            break;
    }
}
```

Problems:

- Every time you add/remove a state → you must modify this `switch` (violates Open/Closed Principle).
    
- Business logic for each state is scattered, not encapsulated.
    
- Code grows messy as states increase.
    

---

# 🔹 2. The Solution

👉 **State Design Pattern** says:

- Represent each state as a **separate class**.
    
- Put state-specific behavior inside that class.
    
- The main object (called **Context**) delegates work to the current state.
    
- Changing the state = swapping the state object.
    

This makes behavior changes **polymorphic**, not conditional.

---

# 🔹 3. Structure

**Participants:**

1. **State (interface)** → defines common behavior for all states.
    
2. **Concrete States** → implement behavior for each specific state.
    
3. **Context** → maintains a reference to the current state object and delegates requests to it.
    

---

# 🔹 4. Implementation Example (Package Delivery System)

### Step 1: Define the State interface

```java
public interface PackageState {
    void updateState(PackageContext context);
}
```

---

### Step 2: Concrete States

```java
public class OrderedState implements PackageState {
    @Override
    public void updateState(PackageContext context) {
        System.out.println("Package is ordered, not yet shipped.");
        context.setState(new ShippedState());
    }
}

public class ShippedState implements PackageState {
    @Override
    public void updateState(PackageContext context) {
        System.out.println("Package is shipped.");
        context.setState(new DeliveredState());
    }
}

public class DeliveredState implements PackageState {
    @Override
    public void updateState(PackageContext context) {
        System.out.println("Package is delivered. No further updates.");
    }
}
```

---

### Step 3: The Context

```java
public class PackageContext {
    private PackageState state;

    public PackageContext() {
        state = new OrderedState(); // initial state
    }

    public void setState(PackageState state) {
        this.state = state;
    }

    public void update() {
        state.updateState(this); // delegate to current state
    }
}
```

---

### Step 4: Client Code

```java
public class StatePatternDemo {
    public static void main(String[] args) {
        PackageContext pkg = new PackageContext();

        pkg.update(); // Ordered → Shipped
        pkg.update(); // Shipped → Delivered
        pkg.update(); // Delivered → stays delivered
    }
}
```

---

# 🔹 5. Output

```
Package is ordered, not yet shipped.
Package is shipped.
Package is delivered. No further updates.
```

---

# 🔹 6. Benefits

✅ Removes big `if/else` or `switch` chains.  
✅ Each state’s behavior is encapsulated in its own class.  
✅ Open/Closed Principle → add new states without changing old code.  
✅ Cleaner, more maintainable code.

---

# 🔹 7. When to Use

- When an object’s behavior depends on its state.
    
- When you want to avoid `if/else` or `switch` complexity.
    
- Examples:
    
    - Workflow engines (Draft → Review → Approved → Published).
        
    - Order processing (Pending → Paid → Shipped → Delivered).
        
    - Game characters (Idle → Walking → Running → Jumping).
        

---

👉 Do you want me to show you the **same State Pattern example adapted to a Spring Boot app** (like order status in a JPA entity + service layer)?
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

