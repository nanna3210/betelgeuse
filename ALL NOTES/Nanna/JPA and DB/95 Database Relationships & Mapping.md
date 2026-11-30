---
notion_page_id: 3f5db6aa-17a8-814d-8cb3-c7990acaee22
---
Excellent 🔥  
Now we enter one of the most important areas in Hibernate:

# 🧩 Database Relationship Mappings in JPA

This is core architecture knowledge.

We will go step-by-step:

1️⃣ `@OneToOne`  
2️⃣ `@ManyToOne`  
3️⃣ `@OneToMany`  
4️⃣ `@ManyToMany`  
5️⃣ Owning vs Inverse side  
6️⃣ Fetch types  
7️⃣ Cascade & orphan removal

---

# 🧠 Big Picture

In relational DB:

```text
One-to-One
One-to-Many
Many-to-One
Many-to-Many
```

In JPA:

```text
@OneToOne
@OneToMany
@ManyToOne
@ManyToMany
```

---

# 1️⃣ One-to-One Mapping

## Example:

User ↔ Profile

Each user has one profile.

---

## 📄 `User.java`

```java
@Entity
public class User {

    @Id
    @GeneratedValue
    private Long id;

    private String name;

    @OneToOne
    @JoinColumn(name = "profile_id")
    private Profile profile;
}
```

---

## 📄 `Profile.java`

```java
@Entity
public class Profile {

    @Id
    @GeneratedValue
    private Long id;

    private String bio;
}
```

---

# 📊 Database

```sql
users
id | name | profile_id

profiles
id | bio
```

`profile_id` is foreign key.

---

# 🧠 Owning Side

The side with `@JoinColumn` is the **owning side**.

Only owning side controls foreign key updates.

---

# 2️⃣ Many-to-One Mapping (Most Common 🔥)

## Example:

Many Users → One Department

---

## 📄 `User.java`

```java
@Entity
public class User {

    @Id
    @GeneratedValue
    private Long id;

    private String name;

    @ManyToOne
    @JoinColumn(name = "department_id")
    private Department department;
}
```

---

## 📄 `Department.java`

```java
@Entity
public class Department {

    @Id
    @GeneratedValue
    private Long id;

    private String name;
}
```

---

# 📊 Database

```sql
users
id | name | department_id

departments
id | name
```

---

# 🚨 Important Rule

```text
@ManyToOne is EAGER by default
```

This can cause performance issues.

Best practice:

```java
@ManyToOne(fetch = FetchType.LAZY)
```

---

# 3️⃣ One-to-Many Mapping

Reverse of ManyToOne.

---

## 📄 `Department.java`

```java
@Entity
public class Department {

    @Id
    @GeneratedValue
    private Long id;

    private String name;

    @OneToMany(mappedBy = "department")
    private List<User> users;
}
```

---

# 🧠 mappedBy Means

```text
Foreign key is managed on other side.
```

OneToMany side does NOT own the relationship.

---

# 🔥 Important

```text
@OneToMany is LAZY by default
```

---

# 4️⃣ Many-to-Many Mapping

Example:  
Student ↔ Course

---

## 📄 `Student.java`

```java
@Entity
public class Student {

    @Id
    @GeneratedValue
    private Long id;

    private String name;

    @ManyToMany
    @JoinTable(
        name = "student_course",
        joinColumns = @JoinColumn(name = "student_id"),
        inverseJoinColumns = @JoinColumn(name = "course_id")
    )
    private List<Course> courses;
}
```

---

## 📊 Database

```sql
student_course
student_id | course_id
```

Join table automatically created.

---

# 🚨 Many-to-Many Warning

Never use ManyToMany in complex systems.

Instead:

```text
Create explicit join entity
```

Example:  
Enrollment entity with its own ID.

---

# 🧠 Owning vs Inverse Side (CRITICAL)

In bidirectional relationships:

```text
Owning side = side with @JoinColumn
Inverse side = side with mappedBy
```

Only owning side updates foreign key.

---

# 🔥 Example: Bidirectional ManyToOne

```java
// User.java
@ManyToOne
@JoinColumn(name = "department_id")
private Department department;
```

```java
// Department.java
@OneToMany(mappedBy = "department")
private List<User> users;
```

---

# ⚠️ If You Update Only Inverse Side

```java
department.getUsers().add(user);
```

Foreign key not updated ❌

You must update owning side:

```java
user.setDepartment(department);
```

---

# 🧠 Fetch Types Summary

|Relationship|Default Fetch|
|---|---|
|@ManyToOne|EAGER ❌|
|@OneToOne|EAGER ❌|
|@OneToMany|LAZY ✅|
|@ManyToMany|LAZY ✅|

Best practice:

```text
Always prefer LAZY.
```

---

# 🔥 Cascade Types

```java
@OneToMany(cascade = CascadeType.ALL)
```

Cascade options:

```text
PERSIST
MERGE
REMOVE
REFRESH
DETACH
ALL
```

Example:

```java
departmentRepository.save(department);
```

If cascade ALL:  
→ saves users automatically.

---

# 🧠 Orphan Removal

```java
@OneToMany(
    mappedBy = "department",
    orphanRemoval = true
)
```

If you remove child from collection:  
→ It gets deleted from DB.

---

# 🎯 Interview-Ready Answer

> JPA supports relationship mappings using annotations like `@OneToOne`, `@ManyToOne`, `@OneToMany`, and `@ManyToMany`. The owning side is responsible for managing the foreign key. Fetch types and cascade configurations significantly impact performance and behavior.

---

# 📌 Common & Tricky Interview Questions

### ❓ What is owning side?

➡️ Side with `@JoinColumn`.

### ❓ Default fetch for ManyToOne?

➡️ EAGER (bad for performance).

### ❓ Can we use ManyToMany in production?

➡️ Prefer explicit join entity.

### ❓ What happens if only inverse side is updated?

➡️ Foreign key not updated.

### ❓ What does orphanRemoval do?

➡️ Deletes removed child entities.

---

# 🚀 Next Advanced Relationship Topics

Now we can go deeper:

1️⃣ N+1 Query Problem  
2️⃣ Fetch Join & EntityGraph  
3️⃣ Cascade vs orphanRemoval deep dive

Say `next 1`, `next 2`, or `next 3` 🔥