---
notion_page_id: 3f5db6aa-17a8-8145-86e3-e0ee2fe48049
---
Perfect, Nanna 💡 — let’s break down exactly **what `JdbcUserDetailsManager` does**, the **tables it expects**, and how it differs from your **JPA setup**.

---

## 🧠 What is `JdbcUserDetailsManager`?

`JdbcUserDetailsManager` is a built-in class in Spring Security that implements `UserDetailsManager` and `UserDetailsService`.

It **reads and writes user data directly from the database** using **SQL queries**, _not_ using JPA or Hibernate.

So — if you use this, Spring expects your database to already have a **specific table structure** and **column names**.

---

## 🧩 Default Tables Expected by `JdbcUserDetailsManager`

### 1️⃣ `users` table

This table stores usernames, passwords, and account status.

```sql
CREATE TABLE users (
  username VARCHAR(50) NOT NULL PRIMARY KEY,
  password VARCHAR(100) NOT NULL,
  enabled BOOLEAN NOT NULL
);
```

📝 Example row:

|username|password|enabled|
|---|---|---|
|nanna|`$2a$10$0zj...`|true|

---

### 2️⃣ `authorities` table

This table stores roles (or authorities) assigned to each user.

```sql
CREATE TABLE authorities (
  username VARCHAR(50) NOT NULL,
  authority VARCHAR(50) NOT NULL,
  CONSTRAINT fk_authorities_users FOREIGN KEY(username) REFERENCES users(username)
);
```

📝 Example row:

|username|authority|
|---|---|
|nanna|ROLE_USER|
|admin|ROLE_ADMIN|

---

## ⚙️ 3️⃣ How It Works Internally

`JdbcUserDetailsManager` uses SQL queries like:

```sql
SELECT username, password, enabled FROM users WHERE username = ?;
SELECT username, authority FROM authorities WHERE username = ?;
```

to fetch authentication info.

You can even override these queries if your table names or columns are different:

```java
jdbcUserDetailsManager.setUsersByUsernameQuery("SELECT user_name, pass, active FROM app_users WHERE user_name = ?");
jdbcUserDetailsManager.setAuthoritiesByUsernameQuery("SELECT user_name, role_name FROM user_roles WHERE user_name = ?");
```

---

## 🚫 4️⃣ Why It’s Not Needed in Your Case

Since **you already have**:

- `UserEntity`
    
- `UserRepository`
    
- `JpaUserDetailsService`
    

You’re already using **JPA**, which gives you more flexibility — custom columns (`email`, `fullName`, etc.) and relationships — things `JdbcUserDetailsManager` can’t easily handle.

`JdbcUserDetailsManager` is more for **quick setups** or **legacy apps** without JPA.

---

## ✅ 5️⃣ When to Use `JdbcUserDetailsManager`

Use it only if:

- You don’t want JPA.
    
- You’re fine with Spring Security’s default schema.
    
- You want Spring to automatically manage users (add/update/delete) via methods like:
    

```java
jdbcUserDetailsManager.createUser(user);
jdbcUserDetailsManager.deleteUser("nanna");
jdbcUserDetailsManager.updateUser(user);
```

---

## 🧩 6️⃣ TL;DR Comparison Table

|Feature|`JpaUserDetailsService`|`JdbcUserDetailsManager`|
|---|---|---|
|Uses JPA / Hibernate|✅ Yes|❌ No|
|Needs entity class|✅ Yes (`UserEntity`)|❌ No|
|Works with custom schema|✅ Fully customizable|⚠️ Limited|
|Automatically creates/updates users|❌ (you do it manually)|✅ Built-in methods|
|Best for|Microservices, real-world apps|Quick demos, legacy apps|

---

Would you like me to show you a **side-by-side diagram (Mermaid)** showing how login works in both `JPA` and `JDBC` approaches?