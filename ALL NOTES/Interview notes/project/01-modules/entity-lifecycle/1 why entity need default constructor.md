---
notion_page_id: 3f5db6aa-17a8-81e6-887d-ec43ca6ff401
---
It can feel a bit counter-intuitive to add a "useless" empty constructor when you’ve already built a perfectly good one that takes all the fields. However, for JPA (and the Hibernate engine underneath), that default constructor is a **strict requirement**.

Here is the "why" behind the scenes:

### 1. Proxy Creation (The "Stand-in")

Hibernate often doesn't load your data immediately. It uses **Lazy Loading**. Instead of giving you the real object right away, it creates a **Proxy**—a hollow shell of your Entity.

To create this shell, Hibernate uses **Java Reflection**. Reflection needs a way to say "give me a new instance of this class" without knowing which specific data (ID, Name, etc.) to put in yet. The easiest way to do that is `Class.newInstance()`, which specifically looks for that no-argument constructor.

### 2. The Two-Step Hydration Process

When you fetch an entity from the database (e.g., `repository.findById(1)`), Hibernate doesn't "fill" the object the way a human does. It follows these steps:

1. **Instantiation:** It creates a "blank" object using the **default constructor**.
    
2. **Population:** It uses **Reflection** (or Setter methods) to inject the values from the database columns into the fields of that blank object.
    

If you don't provide a default constructor, Step 1 fails, and Hibernate throws an `InstantiationException`.

---

### Key Requirements for the Constructor

You don't have to make the constructor `public`. To keep your code "cleaner" and prevent other developers from creating empty, invalid objects, you can follow these rules:

- **Access Level:** It can be `protected`. This is enough for JPA/Hibernate to see it, but it hides it from most of your application logic.
    
- **Don't make it `private`:** While some versions of Hibernate can handle private constructors, the JPA specification technically requires it to be `public` or `protected`.
    

---

### Pro-Tip: Using Lombok

If you are tired of typing out these constructors manually in your Spring Boot app, most developers use **Lombok** annotations:

Java

```
@Entity
@Getter
@Setter
@NoArgsConstructor // <--- This creates the protected/public empty constructor
@AllArgsConstructor // <--- This creates the one with all your fields
public class User {
    @Id
    private Long id;
    private String name;
}
```

### Summary Table

|**Feature**|**Requirement**|**Reason**|
|---|---|---|
|**Constructor**|No-args (Default)|Required for Reflection/Proxying|
|**Visibility**|`public` or `protected`|Must be accessible to the JPA Provider|
|**Logic**|Empty|Hibernate will overwrite fields anyway|

Since you're working with Entities, would you like to see how to properly handle **`equals()` and `hashCode()`** so your Entities don't behave strangely in Sets or Maps?