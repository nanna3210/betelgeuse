---
notion_page_id: 3f5db6aa-17a8-813b-a62e-f3aa05aa9c61
---
Great setup — you just need to make **Spring run the correct schema for the correct database** based on profile.

Right now you have:

- **H2** → `application.properties`
    
- **MySQL** → `application-local.properties`
    
- You want to use **`schema.sql`** to initialize tables
    

The key is: **H2 and MySQL use slightly different SQL**, so we should separate them.

---

## 🧠 How Spring Runs schema.sql

Spring Boot auto-runs SQL files at startup:

|File|Purpose|
|---|---|
|`schema.sql`|Create tables|
|`data.sql`|Insert data|

But this runs **for every DB** unless we tell Spring otherwise.

---

# ✅ Best Practice: Use Platform-Specific SQL Files

Spring Boot supports **database-specific scripts**.

---

## 📁 Step 1 — Create Separate Schema Files

```
src/main/resources/
 ├── schema-h2.sql
 ├── schema-mysql.sql
 ├── data-h2.sql
 └── data-mysql.sql
```

---

## 📄 schema-h2.sql

```sql
CREATE TABLE book (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255)
);
```

(H2 supports AUTO_INCREMENT)

---

## 📄 schema-mysql.sql

```sql
CREATE TABLE book (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255)
);
```

(MySQL syntax — often similar but can differ for dates, booleans, etc.)

---

## 📄 data-h2.sql

```sql
INSERT INTO book (title) VALUES ('H2 Book 1');
INSERT INTO book (title) VALUES ('H2 Book 2');
```

---

## 📄 data-mysql.sql

```sql
INSERT INTO book (title) VALUES ('MySQL Book 1');
INSERT INTO book (title) VALUES ('MySQL Book 2');
```

---

# ⚙️ Step 2 — Tell Spring Which One to Use

### In **application.properties** (H2 default)

```properties
spring.datasource.url=jdbc:h2:mem:testdb
spring.sql.init.platform=h2
spring.jpa.hibernate.ddl-auto=none
```

---

### In **application-local.properties** (MySQL)

```properties
spring.datasource.url=jdbc:mysql://localhost:3306/bookdb
spring.datasource.username=root
spring.datasource.password=nanna32100

spring.sql.init.platform=mysql
spring.jpa.hibernate.ddl-auto=none
```

---

## 🔍 What `spring.sql.init.platform` Does

It makes Spring look for:

```
schema-${platform}.sql
data-${platform}.sql
```

So:

|Profile|Platform|Files Loaded|
|---|---|---|
|default (H2)|h2|schema-h2.sql + data-h2.sql|
|local (MySQL)|mysql|schema-mysql.sql + data-mysql.sql|

---

## 🚨 Important Setting

Make sure Hibernate does NOT try to auto-create tables too:

```properties
spring.jpa.hibernate.ddl-auto=none
```

Otherwise Hibernate and `schema.sql` may conflict.

---

## ▶ How You Run It

### H2 (default)

Just run app → uses `application.properties` → loads H2 schema

### MySQL

Run with profile:

```
-Dspring.profiles.active=local
```

Spring loads:

- MySQL datasource
    
- `schema-mysql.sql`
    
- `data-mysql.sql`
    

---

# 🎯 Interview-Ready Explanation

> “We use Spring Boot’s platform-specific SQL initialization by setting `spring.sql.init.platform`. This allows us to maintain separate schema and data scripts for H2 in tests and MySQL in local or production environments.”

---

If you want, next I can show:

👉 How to let Hibernate create tables for H2 but use schema.sql only for MySQL  
👉 How Flyway/Liquibase replace schema.sql in real projects