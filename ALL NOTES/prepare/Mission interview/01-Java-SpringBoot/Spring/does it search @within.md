---
notion_page_id: 3f5db6aa-17a8-81d7-9c55-e7dd7d4f4c7b
---
Yes, Spring uses **`@within`** and **`@annotation`** pointcut designators internally to detect and apply transactional behavior when you use `@Transactional`.

Let’s break this down:

---

### ✅ What `@within` Means:

In AspectJ and Spring AOP, `@within(com.xyz.SomeAnnotation)` matches **all join points (method executions)** within **types annotated** with a given annotation.

---

### 🧠 In Spring’s Transaction Management:

Spring uses a **composite pointcut** that includes both:

- `@annotation(org.springframework.transaction.annotation.Transactional)` – matches methods annotated with `@Transactional`
    
- `@within(org.springframework.transaction.annotation.Transactional)` – matches all methods **inside a class** annotated with `@Transactional`
    

So yes — **if a class is annotated**, Spring will match methods using `@within`.

---

### 📌 Examples:

#### 1. Method-level `@Transactional` (uses `@annotation`)

```java
public class MyService {
    
    @Transactional
    public void save() {
        // matched by @annotation
    }
}
```

#### 2. Class-level `@Transactional` (uses `@within`)

```java
@Transactional
public class MyService {

    public void save() {
        // matched by @within
    }

    public void delete() {
        // also matched by @within
    }
}
```

So Spring’s AOP engine uses both designators to ensure that **both class-level and method-level annotations are intercepted**.

---

### ✅ Under the Hood (Simplified):

Internally, Spring constructs a pointcut expression like:

```java
(@within(org.springframework.transaction.annotation.Transactional) 
 || 
 @annotation(org.springframework.transaction.annotation.Transactional))
```

---

### 🚀 Summary:

|Annotation Placement|Matched by|Spring Support|
|---|---|---|
|On method|`@annotation`|✅ Yes|
|On class|`@within`|✅ Yes|

Let me know if you want to create a custom aspect that replicates this behavior for learning!