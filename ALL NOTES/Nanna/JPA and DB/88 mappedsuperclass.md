---
notion_page_id: 3f5db6aa-17a8-8154-981f-f95437bb8e79
---
Perfect 🔥  
**NEXT 1 = `@MappedSuperclass` vs `@Inheritance`**

This is one of the most misunderstood JPA topics — and very common in interviews.

Let’s go step-by-step.

---

# 🧠 Big Idea First

Both are about **code reuse**.

But they behave VERY differently at database level.

```text
@Inheritance      → polymorphic entity hierarchy
@MappedSuperclass → field reuse only (no table)
```

---

# 1️⃣ What is `@MappedSuperclass`?

> A class whose fields are inherited by entities,  
> but the class itself is NOT an entity.

---

## 📄 Example: Base Audit Fields

### 📄 `BaseEntity.java`

```java
@MappedSuperclass
public abstract class BaseEntity {

    @Id
    @GeneratedValue
    private Long id;

    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}
```

---

## 📄 `User.java`

```java
@Entity
public class User extends BaseEntity {

    private String name;
    private String email;
}
```

---

## 📄 `Product.java`

```java
@Entity
public class Product extends BaseEntity {

    private String title;
    private Double price;
}
```

---

# 📊 Database Result

### users table

```sql
id | created_at | updated_at | name | email
```

### product table

```sql
id | created_at | updated_at | title | price
```

---

### Important:

There is **NO table for BaseEntity**.

You CANNOT do:

```java
List<BaseEntity> list = repository.findAll(); // ❌
```

Because BaseEntity is not an entity.

---

# 2️⃣ What is `@Inheritance`?

> Used when base class itself is an entity  
> and we want polymorphic behavior.

---

## 📄 `Employee.java`

```java
@Entity
@Inheritance(strategy = InheritanceType.SINGLE_TABLE)
public abstract class Employee {

    @Id
    @GeneratedValue
    private Long id;

    private String name;
}
```

---

## 📄 `Manager.java`

```java
@Entity
public class Manager extends Employee {

    private Double bonus;
}
```

---

# 📊 Database (SINGLE_TABLE)

```sql
id | name | bonus | employee_type
```

---

Now you CAN do:

```java
List<Employee> employees = employeeRepository.findAll(); // ✅
```

JPA returns:

- Manager objects
    
- Developer objects
    
- Correct subclass instances
    

This is polymorphism.

---

# 🔥 Major Differences

|Feature|@MappedSuperclass|@Inheritance|
|---|---|---|
|Base class is entity|❌|✅|
|Base class has table|❌|Depends on strategy|
|Polymorphic queries|❌|✅|
|Used for audit fields|✅|❌|
|Used for entity hierarchy|❌|✅|

---

# 🧠 Mental Model

```text
@MappedSuperclass
= Copy fields into child tables

@Inheritance
= Real entity hierarchy in database
```

---

# 🚨 Common Beginner Mistake

Using `@Inheritance` for audit fields.

Wrong:

```java
@Entity
@Inheritance(...)
public class BaseEntity { ... }
```

Why wrong?

- Creates unnecessary table
    
- Adds complexity
    
- No polymorphism needed
    

Correct:

```java
@MappedSuperclass
```

---

# 🎯 Real-World Usage Pattern

Most applications use:

```text
@MappedSuperclass → for id, audit fields
@Inheritance → only when real polymorphic model exists
```

---

# 🧠 Visual Comparison

```mermaid
flowchart TD
    A[MappedSuperclass]
    B[Fields copied]
    C[No table]

    A --> B --> C
```

```mermaid
flowchart TD
    D[Inheritance]
    E[Base entity]
    F[Subclass entities]
    G[Polymorphic queries]

    D --> E --> F --> G
```

---

# 🎯 Interview-Ready Answer

> `@MappedSuperclass` is used for field reuse without creating a separate table or supporting polymorphic queries. `@Inheritance` is used when the base class is an entity and supports polymorphism across subclasses, mapped using SINGLE_TABLE, JOINED, or TABLE_PER_CLASS strategies.

---

# 📌 Common & Tricky Interview Questions

### ❓ Can we query a MappedSuperclass?

➡️ ❌ No.

### ❓ Can MappedSuperclass have @Id?

➡️ ✅ Yes.

### ❓ Does MappedSuperclass create a table?

➡️ ❌ Never.

### ❓ When should you use Inheritance?

➡️ When polymorphism is required.

### ❓ Which is more common in real projects?

➡️ `@MappedSuperclass`.

---

# 🚀 Next Advanced Topics

Now you're entering deep Hibernate mastery.

Choose next:

1️⃣ `@Embeddable` vs `@MappedSuperclass`  
2️⃣ Polymorphic JPQL queries  
3️⃣ `@Version` and optimistic locking

Say `next 1`, `next 2`, or `next 3` 🔥