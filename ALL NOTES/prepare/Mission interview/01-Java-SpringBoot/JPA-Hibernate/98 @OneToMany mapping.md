---
notion_page_id: 3f5db6aa-17a8-81f0-9484-f7c9c84beb2a
---
Excellent 🔥  
Now we go deep into **`@OneToMany` mapping** — both:

1️⃣ **Unidirectional OneToMany**  
2️⃣ **Bidirectional OneToMany**

This is VERY important because most performance problems in Hibernate start here.

---

# 🧠 First Understand the Database Reality

In relational DB:

```text
One Department → Many Users
```

Database always implements this as:

```text
users table contains department_id (FK)
```

So technically:

```text
ManyToOne owns the foreign key.
```

That is the foundation.

---

# 1️⃣ Unidirectional OneToMany (Not Recommended ⚠️)

Let’s try:

---

## 📄 `Department.java`

```java
@Entity
public class Department {

    @Id
    @GeneratedValue
    private Long id;

    private String name;

    @OneToMany
    @JoinColumn(name = "department_id")
    private List<User> users = new ArrayList<>();
}
```

---

## 📄 `User.java`

```java
@Entity
public class User {

    @Id
    @GeneratedValue
    private Long id;

    private String name;
}
```

---

# 📊 Database Structure

```sql
users
--------------------------
id | name | department_id
```

---

# 🔥 What Happens Internally

When you save Department:

```java
Department dept = new Department();
User u1 = new User();

dept.getUsers().add(u1);

entityManager.persist(dept);
```

Hibernate does:

1️⃣ INSERT user (without FK)  
2️⃣ UPDATE user set department_id

💥 Extra UPDATE query

---

# 🧠 Why This Is Inefficient

Because:

- There is no ManyToOne side
    
- Hibernate doesn't control FK naturally
    
- It must issue UPDATE after INSERT
    

---

# 🚨 Unidirectional OneToMany Without @JoinColumn

If you remove `@JoinColumn`:

Hibernate creates join table:

```sql
department_users
department_id | user_id
```

Even worse.

---

# ⚠️ Conclusion

```text
Unidirectional OneToMany is inefficient.
```

Avoid it.

---

# 2️⃣ Bidirectional OneToMany (Recommended ✅)

Now we do it correctly.

---

## 📄 `User.java` (Owning Side)

```java
@Entity
public class User {

    @Id
    @GeneratedValue
    private Long id;

    private String name;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "department_id")
    private Department department;
}
```

---

## 📄 `Department.java` (Inverse Side)

```java
@Entity
public class Department {

    @Id
    @GeneratedValue
    private Long id;

    private String name;

    @OneToMany(mappedBy = "department")
    private List<User> users = new ArrayList<>();
}
```

---

# 🧠 Key Concept

```text
mappedBy means:
Department does NOT own the foreign key.
User owns it.
```

Only `User` updates `department_id`.

---

# 🔥 Correct Way to Set Relationship

You MUST update both sides.

---

## Best Practice Helper Method

```java
public void addUser(User user) {
    users.add(user);
    user.setDepartment(this);
}
```

---

## Usage

```java
Department dept = new Department();
User user = new User();

dept.addUser(user);

entityManager.persist(dept);
```

Hibernate does:

```text
INSERT department
INSERT user (with department_id set)
```

✔ No extra update  
✔ Clean  
✔ Efficient

---

# 📊 Comparison Table

|Feature|Unidirectional|Bidirectional|
|---|---|---|
|Efficient FK handling|❌|✅|
|Extra UPDATE|Often|No|
|Join table risk|Yes|No|
|Recommended|❌|✅|

---

# 🧠 Visualization

### Unidirectional

```mermaid
flowchart TD
    A[Department]
    B[User]
    A --> B
```

Hibernate confused about FK.

---

### Bidirectional

```mermaid
flowchart TD
    A[Department]
    B[User FK owner]

    B --> A
    A -.mappedBy.- B
```

Clear ownership.

---

# 🔥 Important Performance Tip

Always prefer:

```text
ManyToOne owning side + OneToMany mappedBy
```

Because:

```text
Foreign key always lives on Many side.
```

---

# ⚠️ Common Mistake

Only updating inverse side:

```java
department.getUsers().add(user);
```

But not:

```java
user.setDepartment(department);
```

Result:  
Foreign key not updated.

---

# 🧠 Fetch Type Behavior

Default:

|Side|Default Fetch|
|---|---|
|@ManyToOne|EAGER ❌|
|@OneToMany|LAZY ✅|

Best practice:

```java
@ManyToOne(fetch = FetchType.LAZY)
```

---

# 🎯 Interview-Ready Answer

> In a OneToMany relationship, the ManyToOne side owns the foreign key. A unidirectional OneToMany is inefficient because Hibernate must issue additional update statements or create a join table. A bidirectional mapping with ManyToOne as the owning side and OneToMany using mappedBy is the recommended and most efficient approach.

---

# 📌 Common & Tricky Interview Questions

### ❓ Who owns the relationship?

➡️ Side with @JoinColumn (ManyToOne side).

### ❓ Why is unidirectional OneToMany bad?

➡️ Extra update queries or join table.

### ❓ What does mappedBy mean?

➡️ This side does not manage FK.

### ❓ Should we always update both sides?

➡️ Yes, for object consistency.

### ❓ Which side controls DB update?

➡️ Owning side.

---

# 🚀 Next Advanced Topics

Now we are ready for real Hibernate problems:

1️⃣ N+1 Query Problem  
2️⃣ Fetch Join & EntityGraph  
3️⃣ orphanRemoval deep dive

Say `next 1`, `next 2`, or `next 3` 🔥