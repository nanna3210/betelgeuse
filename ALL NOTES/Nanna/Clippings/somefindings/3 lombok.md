---
notion_page_id: 3f5db6aa-17a8-811b-b111-fdc3caa2612d
---
In Lombok, the **`@Builder`** annotation already generates a builder for your class. The **`toBuilder` attribute** is a powerful extension:

```java
@Builder(toBuilder = true)
public class User {
    private final String name;
    private final int age;
    private final String email;
}
```

---

## 🔑 What `toBuilder = true` Does

- It generates a **`toBuilder()` method** inside your class.
- This method returns a **builder pre‑populated with the current object’s values**.
- You can then modify only the fields you want and build a new immutable object.

---

## 🧩 Example Usage

```java
User nav = User.builder()
               .name("Nav")
               .age(25)
               .email("nav@example.com")
               .build();

// Create a modified copy using toBuilder
User updatedNav = nav.toBuilder()
                     .age(26)   // only change age
                     .build();
```

- `nav` remains unchanged (immutable).
- `updatedNav` is a new object with updated age, but all other fields copied.

---

## 🧠 Why It’s Useful

- **Immutability + Flexibility** → you don’t need setters, but you can still “clone and tweak” objects easily.
- **Cleaner code** → avoids writing copy constructors or manual cloning logic.
- **Consistency** → ensures all builder logic (validation, defaults) is reused.

---

✅ **In short:**  
`@Builder(toBuilder = true)` lets you take an existing immutable object, spin up a builder with its values, tweak what you need, and build a new object — perfect for immutable domain models.

Would you like me to also show a **Mermaid diagram** of this flow (`User → toBuilder() → Builder → new User`) so you can visualize how cloning and modification works step by step?

If you **don’t mention `toBuilder = true`** in Lombok’s `@Builder`, then Lombok will only generate the **static builder() method** for creating new objects. It will **not** generate the `toBuilder()` method inside your class.

---

## 🔑 What Happens Without `toBuilder`

```java
@Builder
public class User {
    private final String name;
    private final int age;
    private final String email;
}
```

Generated methods:

- `User.builder()` → creates a fresh builder with empty/default values.
- `User.Builder` inner class → chainable setters (`name()`, `age()`, etc.).
- `build()` → constructs a new `User`.

But **no `toBuilder()` method** exists in `User`.

---

## ⚠️ Limitation

- You can only create **new objects from scratch**.
- If you want to “clone and tweak” an existing object, you must manually copy values:
    
    ```java
    User nav = User.builder()
                   .name("Nav")
                   .age(25)
                   .email("nav@example.com")
                   .build();
    
    // Without toBuilder, you must do this manually:
    User updatedNav = User.builder()
                          .name(nav.getName())
                          .age(26) // changed
                          .email(nav.getEmail())
                          .build();
    ```
    
- This is repetitive and error‑prone.
## What does `toBuilder()` do?

It takes the existing object's values and creates a **builder pre-populated with those values**.
So:
```
nav.toBuilder()
```
conceptually does:
```
Existing User
┌───────────────────┐
│ name  = Nav       │
│ age   = 25        │
│ email = nav@...   │
└─────────┬─────────┘
          │
          │ toBuilder()
          ▼
┌───────────────────┐
│ UserBuilder       │
│                   │
│ name  = Nav       │
│ age   = 25        │
│ email = nav@...   │
└───────────────────┘
```
Now you can change only what you want.
```
User updatedNav = nav.toBuilder()
        .age(26)
        .build();
```
That's it.

---

## ✅ With `toBuilder = true`

```java
@Builder(toBuilder = true)
public class User { ... }
```

Now you can:

```java
User updatedNav = nav.toBuilder()
                     .age(26)
                     .build();
```

- Much cleaner.
- Reuses builder logic.
- Preserves immutability while allowing easy modifications.

---

## 🧠 In short

- **Without `toBuilder = true`** → you only get `builder()` for fresh objects.
- **With `toBuilder = true`** → you also get `toBuilder()` for cloning and tweaking existing immutable objects.

---

Would you like me to show a **diagram comparing the two flows** (with vs without `toBuilder`) so you can visually see the difference in object creation?