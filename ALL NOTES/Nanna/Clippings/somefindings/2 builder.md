---
notion_page_id: 3f5db6aa-17a8-816d-82b8-c507dae824a6
---
Great follow‑up, Nav — let’s dig into **how the Builder pattern enforces immutability**.

---

## 🔑 The Problem Without Builder

- If you use **setters** or expose public fields, the object can be changed after creation:
    
    ```java
    User u = new User();
    u.setName("Nav");
    u.setAge(25);
    // Later someone can still do:
    u.setAge(30); // Mutates state
    ```
    
- This breaks immutability — the object’s state can drift unexpectedly.

---

## ✅ How Builder Solves It

1. **Private final fields in the main class**
    
    ```java
    public class User {
        private final String name;
        private final int age;
        private final String email;
        private final String phone;
    }
    ```
    
    - Once assigned in the constructor, they **cannot be changed**.
2. **No setters in the main class**
    
    - The `User` class exposes only getters.
    - No one can modify fields after construction.
3. **Builder acts as a staging area**
    
    - You set values in the `Builder` (mutable).
    - When you call `build()`, those values are copied into the `User` object’s final fields.
    - After that, the `User` object is **frozen**.
4. **Immutable guarantee**
    
    - The `User` object is constructed once and never changes.
    - Any modification requires creating a new `User` via a new `Builder`.

---

## 🧩 Example

```java
User nav = new User.Builder()
                 .name("Nav")
                 .age(25)
                 .email("nav@example.com")
                 .build();

// nav is immutable
nav.setAge(30); // ❌ Compile error, no setter
```

---

## 🧠 Why This Matters

- **Thread safety** → immutable objects can be safely shared across threads.
- **Consistency** → once built, the object’s state is guaranteed.
- **Readability** → construction logic is clear and flexible, but the final object is locked.

---

✅ **In short:**  
The Builder pattern enforces immutability by separating **mutable construction (Builder)** from **immutable final object (User)**. Once `build()` is called, the object’s fields are fixed and cannot be changed.

---

Would you like me to create a **sequence diagram** showing the runtime flow — `Builder` collects values → `build()` → immutable `User` object — so you can visualize how immutability is achieved step by step?
```mermaid
sequenceDiagram
    participant Client
    participant Builder
    participant User

    Client->>Builder: new Builder()
    Client->>Builder: name("Nav")
    Builder-->>Builder: set name field
    Client->>Builder: age(25)
    Builder-->>Builder: set age field
    Client->>Builder: email("nav@example.com")
    Builder-->>Builder: set email field
    Client->>Builder: build()
    Builder->>User: construct User(name, age, email)
    User-->>Client: immutable User object

```