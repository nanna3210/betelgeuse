---
notion_page_id: 3f5db6aa-17a8-81c7-93d2-edd8ccda97b4
---
Awesome question 👌 — the **Builder Design Pattern** is a very common **creational pattern** and it often confuses people with things like **Decorator**. Let’s break it down step by step.

---

# 🧱 Builder Design Pattern

## 🎯 Intent

- **Problem**: When an object has **many fields** (mandatory + optional), writing constructors becomes messy:
    
    - **Telescoping constructors problem**:
        
        ```java
        User user = new User("Alice", 25, "India", null, null, null);  
        ```
        
        👎 Hard to read, hard to maintain.
        
- **Solution**: Builder lets you construct objects **step by step** with **readable method chaining**:
    
    ```java
    User user = User.builder()
                    .name("Alice")
                    .age(25)
                    .country("India")
                    .build();
    ```
    

👉 Builder is **creational** because it focuses on how objects are **created** (not how they behave).

---

## ⚡ Without Builder → Telescoping Problem

```java
public class User {
    private String name;
    private int age;
    private String country;
    private String email;
    private String phone;

    // constructor with all args
    public User(String name, int age, String country, String email, String phone) {
        this.name = name;
        this.age = age;
        this.country = country;
        this.email = email;
        this.phone = phone;
    }
}

// Client
User user = new User("Alice", 25, "India", null, null); // confusing
```

👎 Issues:

- Hard to know what each `null` means.
    
- Too many constructors needed for combinations.
    

---

## ✅ With Builder

```java
public class User {
    private String name;
    private int age;
    private String country;
    private String email;
    private String phone;

    private User(Builder builder) {
        this.name = builder.name;
        this.age = builder.age;
        this.country = builder.country;
        this.email = builder.email;
        this.phone = builder.phone;
    }

    public static class Builder {
        private String name;
        private int age;
        private String country;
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
        public Builder country(String country) {
            this.country = country;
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

### Client

```java
User user = new User.Builder()
                  .name("Alice")
                  .age(25)
                  .country("India")
                  .email("alice@email.com")
                  .build();
```

👍 Advantages:

- No need for telescoping constructors.
    
- Easy to read and maintain.
    
- Immutable object after creation.
    

---

## 🔑 Builder vs Decorator

|Aspect|**Builder** (Creational)|**Decorator** (Structural)|
|---|---|---|
|Purpose|Step-by-step object creation with flexibility|Add new behavior to an object dynamically|
|Focus|Object construction|Object functionality extension|
|Example|Building a `User` object with optional fields|Wrapping a `DataSource` to add compression/encryption|
|Pattern Family|Creational (how objects are made)|Structural (how objects are combined)|

👉 They solve **different problems**.

---

## 🕒 When to Apply Builder

- When you have a class with **lots of optional parameters**.
    
- When you want **immutable objects**.
    
- When object creation involves **steps** (like constructing complex reports, queries, documents).
    

---

## 🚀 Example of Usage in Real World

- **Lombok** `@Builder` annotation in Java.
    
- **Spring Boot** `ResponseEntity.ok().header(...).body(...)`.
    
- **StringBuilder** in Java.
    

---

✅ So Builder solves the **constructor telescoping problem** by providing a clean, readable, flexible way to create complex objects.

---

Do you want me to also show you a **Splitwise LLD** (your earlier question) where we can use **Builder** (like when constructing an Expense with many optional fields: description, participants, notes, split strategy)?
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

