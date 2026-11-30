---
notion_page_id: 3f5db6aa-17a8-81d0-9721-f7e90a97355f
---
Perfect 🔥  
Now let’s talk about **Hibernate Created Date** — how to automatically store `createdAt` (and updated date) in entities.

This is part of **auditing** and extremely common in production systems.

---

# 🧠 Problem Statement

Instead of manually doing:

```java
user.setCreatedAt(LocalDateTime.now());
```

We want Hibernate to:

✔ Automatically set created date on insert  
✔ Automatically update modified date on update  
✔ No manual code

---

# 🔥 There Are 3 Ways To Do It

```text
1️⃣ Hibernate @CreationTimestamp / @UpdateTimestamp
2️⃣ JPA lifecycle callbacks (@PrePersist / @PreUpdate)
3️⃣ Spring Data JPA Auditing (@CreatedDate)
```

Let’s go step-by-step.

---

# 1️⃣ Hibernate Way (Easiest) ✅

Hibernate provides:

```text
@CreationTimestamp
@UpdateTimestamp
```

---

## 📄 Example: User Entity

```java
@Entity
public class User {

    @Id
    @GeneratedValue
    private Long id;

    private String name;

    @CreationTimestamp
    private LocalDateTime createdAt;

    @UpdateTimestamp
    private LocalDateTime updatedAt;
}
```

---

# 📊 What Happens

### On INSERT

```sql
INSERT INTO users (...)
```

Hibernate automatically sets:

```text
createdAt = now()
updatedAt = now()
```

---

### On UPDATE

```sql
UPDATE users ...
```

Hibernate automatically updates:

```text
updatedAt = now()
```

✔ No manual code  
✔ Very clean

---

# 🧠 Important

These annotations are:

```text
org.hibernate.annotations.*
```

They are Hibernate-specific, not pure JPA.

---

# 2️⃣ Pure JPA Way (Portable)

Using lifecycle callbacks.

---

## 📄 Example

```java
@Entity
public class User {

    @Id
    @GeneratedValue
    private Long id;

    private String name;

    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    @PrePersist
    public void onCreate() {
        this.createdAt = LocalDateTime.now();
        this.updatedAt = LocalDateTime.now();
    }

    @PreUpdate
    public void onUpdate() {
        this.updatedAt = LocalDateTime.now();
    }
}
```

---

# 🔍 Lifecycle Flow

```mermaid
flowchart TD
    A[Persist called]
    B[@PrePersist]
    C[Insert]
    D[@PreUpdate]
    E[Update]

    A --> B --> C
    C --> D --> E
```

✔ Pure JPA  
✔ No Hibernate dependency

---

# 3️⃣ Spring Data JPA Auditing (Enterprise Level)

If you're using Spring Boot, this is best practice.

---

## Step 1: Enable Auditing

```java
@EnableJpaAuditing
@SpringBootApplication
public class Application {
}
```

---

## Step 2: Base Audit Class

```java
@MappedSuperclass
@EntityListeners(AuditingEntityListener.class)
public abstract class Auditable {

    @CreatedDate
    private LocalDateTime createdAt;

    @LastModifiedDate
    private LocalDateTime updatedAt;
}
```

---

## Step 3: Extend It

```java
@Entity
public class User extends Auditable {

    @Id
    @GeneratedValue
    private Long id;

    private String name;
}
```

---

# 🧠 Which One Should You Use?

|Method|Portable|Easy|Enterprise Ready|
|---|---|---|---|
|Hibernate annotations|❌|✅|⚠️|
|Lifecycle callbacks|✅|⚠️|⚠️|
|Spring Auditing|⚠️|✅|✅|

---

# 🔥 Production Best Practice

In Spring Boot projects:

```text
Use Spring Data JPA Auditing
```

In pure Hibernate project:

```text
Use @CreationTimestamp
```

---

# ⚠️ Common Mistakes

### ❌ Setting column manually

```java
@Column(updatable = false)
```

If used incorrectly, updates may fail.

---

### ❌ Using LocalDate instead of LocalDateTime

```java
private LocalDate createdAt; // loses time precision
```

Use:

```java
LocalDateTime
Instant (best for UTC)
```

---

# 🧠 Database Default Alternative

You can also use DB default:

```sql
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
```

But Hibernate may override it.

---

# 🎯 Interview-Ready Answer

> Hibernate supports automatic timestamp management using `@CreationTimestamp` and `@UpdateTimestamp`. In pure JPA, lifecycle callbacks like `@PrePersist` and `@PreUpdate` can be used. In Spring Boot applications, Spring Data JPA auditing with `@CreatedDate` and `@LastModifiedDate` is the preferred enterprise solution.

---

# 📌 Common & Tricky Interview Questions

### ❓ Does @CreationTimestamp work in pure JPA?

➡️ No, Hibernate only.

### ❓ Is created date updated on update?

➡️ No, only update date changes.

### ❓ Which is more portable?

➡️ Lifecycle callbacks.

### ❓ Best solution in Spring Boot?

➡️ Spring Data JPA Auditing.

### ❓ Should we store time in UTC?

➡️ Yes, preferably using Instant.

---

# 🚀 Next Advanced Topics

You're now deep into auditing and lifecycle.

Choose next:

1️⃣ Optimistic Locking (`@Version`)  
2️⃣ Cascade types & orphan removal  
3️⃣ Transaction isolation levels

Say `next 1`, `next 2`, or `next 3` 🔥