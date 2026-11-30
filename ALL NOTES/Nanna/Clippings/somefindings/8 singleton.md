---
notion_page_id: 3f5db6aa-17a8-8100-971e-fd4cbbff136f
---
Here’s a **Mermaid class diagram** that illustrates the **Singleton Pattern** — showing how a single instance of a class is created and accessed globally:

```mermaid
classDiagram
    class Singleton {
        -static Singleton instance
        -Singleton()
        +static Singleton getInstance()
        +operation()
    }

    %% Notes
    Singleton : "Private constructor prevents direct instantiation"
    Singleton : "Static getInstance() ensures only one object"

    %% Usage
    class Client {
        +main()
    }

    Client --> Singleton : calls getInstance()
```

---

## 🧠 How to Read This

- **Singleton class**
    - Has a **private static field** `instance` to hold the single object.
    - Constructor is **private**, so no one can call `new Singleton()`.
    - `getInstance()` checks if `instance` is null → creates it once → returns the same object every time.
- **Client**
    - Calls `Singleton.getInstance()` whenever it needs the object.
    - Always gets the same instance, ensuring global consistency.

---

✅ **In short:** The diagram shows how the Singleton pattern enforces **one and only one instance** of a class, accessible through a static method.

Would you like me to also create a **sequence diagram** showing the runtime flow (Client → Singleton.getInstance() → returns same object repeatedly) so you can visualize how calls always return the same instance?