---
notion_page_id: 3f5db6aa-17a8-8173-b1d9-e3ed839d1c81
---
Great question, Nav — let’s unpack **why the Builder pattern was introduced** and what problems it solves.

---

## ⚠️ Problems Before Builder Pattern

### 1. **Telescoping Constructors**

When a class has many optional parameters, constructors become overloaded and messy:

```java
public class User {
    private String name;
    private int age;
    private String email;
    private String phone;

    // Too many constructors
    public User(String name) { ... }
    public User(String name, int age) { ... }
    public User(String name, int age, String email) { ... }
    public User(String name, int age, String email, String phone) { ... }
}
```

- Hard to read.
- Easy to call the wrong constructor.
- Doesn’t scale when more fields are added.

---

### 2. **Setter Overuse (Mutable Objects)**

Another approach is using setters:

```java
User u = new User();
u.setName("Nav");
u.setAge(25);
u.setEmail("nav@example.com");
```

- Object is mutable → risk of inconsistent state.
- You might forget to set required fields.
- Thread safety issues.
as in 
But look at the object immediately after:
```
User user = new User();
```
It's already a valid Java object, but it may be **invalid according to your business rules**.
```
User
├── name  = null       ❌
├── email = null       ❌
└── age   = 0          ❌
```
You can accidentally do:
Imagine:

```
User user = new User();

user.setName("Nanna");

// something happens here

user.setEmail("nanna@gmail.com");

user.setAge(25);
```

If some other code gets access to that object during this period, it sees an incomplete object.
That's what people mean by:
> **risk of inconsistent state**
## Builder changes the construction process

Instead of creating the actual `User` immediately, we create a **Builder**.

```
User user = User.builder()
        .name("Nanna")
        .email("nanna@gmail.com")
        .age(25)
        .build();
```

---

### 3. **Readability & Maintainability**

When constructing complex objects, the intent gets lost:

```java
new User("Nav", 25, "nav@example.com", "9999999999");
```

- Which argument is which?
- Hard to maintain when parameters grow.

---

## ✅ Why Builder Pattern Was Introduced

The **Builder pattern** solves these problems by:

1. **Readable object creation** — chain methods show intent clearly.
2. **Immutable objects** — build once, then freeze.
3. **Flexibility** — optional fields can be skipped without multiple constructors.
4. **Maintainability** — adding new fields doesn’t break existing code.

---

## 🧩 Example: Builder Pattern in Action

```java
public class User {
    private final String name;
    private final int age;
    private final String email;
    private final String phone;

    private User(Builder builder) {
        this.name = builder.name;
        this.age = builder.age;
        this.email = builder.email;
        this.phone = builder.phone;
    }

    public static class Builder {
        private String name;
        private int age;
        private String email;
        private String phone;

        public Builder name(String name) {
            this.name = name;
            return this;
        }
        public Builder age(int age) {
            this.age = age;
            return this;
        }
        public Builder email(String email) {
            this.email = email;
            return this;
        }
        public Builder phone(String phone) {
            this.phone = phone;
            return this;
        }
        public User build() {
            return new User(this);
        }
    }
}
```
# 6. This gives you immutability

The builder itself is mutable:

```
Builder
├── name  → can change
├── email → can change
└── age   → can change
```

But the final object can be immutable:

```
User
├── final name
├── final email
└── final age
```

That's why you'll often see:

```
Builder = mutable
User    = immutable
```

This is one of the most important ideas behind the pattern.

### Usage:

```java
User nav = new User.Builder()
                 .name("Nav")
                 .age(25)
                 .email("nav@example.com")
                 .phone("9999999999")
                 .build();
```

---

## 🧠 In short

The Builder pattern was introduced to **avoid telescoping constructors, mutable setters, and unreadable object creation**. It gives you **clean, flexible, and immutable object construction**.

---

Would you like me to also create a **Mermaid diagram showing the Builder pattern flow** (User → Builder → build() → User object) so you can visualize how the construction works step by step?

```mermaid
classDiagram
    class User {
        -final String name
        -final int age
        -final String email
        -final String phone
        <<immutable>>
    }

    class Builder {
        -String name
        -int age
        -String email
        -String phone
        +Builder name(String name)
        +Builder age(int age)
        +Builder email(String email)
        +Builder phone(String phone)
        +User build()
    }

    User <-- Builder : "constructed via build( Userbuilder builder )"

```