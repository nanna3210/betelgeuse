---
notion_page_id: 3f5db6aa-17a8-81f3-b354-ef11f1fad7ad
---
Excellent question, Nanna 👏 — you're diving into **Spring Session’s JDBC implementation**, where the `SPRING_SESSION` table is the backbone of **database-backed session management**.

Let’s go step by step to understand **what the `SPRING_SESSION` table is**, **why it exists**, **how it works**, and **how to configure and use it** in Spring Boot.

---

## 🌱 1. What is `SPRING_SESSION`?

When you use **Spring Session with JDBC**, Spring Boot stores session data in your **database** instead of server memory (RAM).

It automatically creates **two tables** in your database:

1. `SPRING_SESSION`
    
2. `SPRING_SESSION_ATTRIBUTES`
    

Together, they hold the complete session information — similar to how `HttpSession` works in a web container (like Tomcat).

---

## ⚙️ 2. Why Use It?

Normally, sessions are stored **in memory** → they’re lost when:

- The server restarts
    
- You deploy multiple instances (load balanced)
    

By storing sessions in a **shared database**, all servers share the same session data:

✅ No “session lost” when scaling horizontally  
✅ Survives restarts  
✅ Centralized control

---

## 🧱 3. Structure of `SPRING_SESSION` Table

Here’s the schema Spring Boot creates (simplified for clarity):

```sql
CREATE TABLE SPRING_SESSION (
  PRIMARY_ID CHAR(36) NOT NULL,
  SESSION_ID CHAR(36) NOT NULL,
  CREATION_TIME BIGINT NOT NULL,
  LAST_ACCESS_TIME BIGINT NOT NULL,
  MAX_INACTIVE_INTERVAL INT NOT NULL,
  EXPIRY_TIME BIGINT NOT NULL,
  PRINCIPAL_NAME VARCHAR(100),
  CONSTRAINT SPRING_SESSION_PK PRIMARY KEY (PRIMARY_ID)
);

CREATE UNIQUE INDEX SPRING_SESSION_IX1 ON SPRING_SESSION (SESSION_ID);
CREATE INDEX SPRING_SESSION_IX2 ON SPRING_SESSION (EXPIRY_TIME);
CREATE INDEX SPRING_SESSION_IX3 ON SPRING_SESSION (PRINCIPAL_NAME);
```

---

### 📋 Explanation of Each Column

|Column|Type|Description|
|---|---|---|
|**PRIMARY_ID**|CHAR(36)|Internal unique ID for the session|
|**SESSION_ID**|CHAR(36)|Public session ID returned to the user (like the `JSESSIONID` cookie)|
|**CREATION_TIME**|BIGINT|Time when session was first created (epoch milliseconds)|
|**LAST_ACCESS_TIME**|BIGINT|Last time the user made a request using this session|
|**MAX_INACTIVE_INTERVAL**|INT|Session timeout (in seconds) — after which it expires|
|**EXPIRY_TIME**|BIGINT|When the session should expire (used for cleanup)|
|**PRINCIPAL_NAME**|VARCHAR(100)|The username (if authenticated); null for anonymous sessions|

---

## 🧩 4. Structure of `SPRING_SESSION_ATTRIBUTES` Table

This table stores session attributes — the key-value pairs you normally store in `HttpSession`.

```sql
CREATE TABLE SPRING_SESSION_ATTRIBUTES (
  SESSION_PRIMARY_ID CHAR(36) NOT NULL,
  ATTRIBUTE_NAME VARCHAR(200) NOT NULL,
  ATTRIBUTE_BYTES BYTEA NOT NULL,
  CONSTRAINT SPRING_SESSION_ATTRIBUTES_PK PRIMARY KEY (SESSION_PRIMARY_ID, ATTRIBUTE_NAME),
  CONSTRAINT SPRING_SESSION_ATTRIBUTES_FK FOREIGN KEY (SESSION_PRIMARY_ID)
    REFERENCES SPRING_SESSION(PRIMARY_ID)
    ON DELETE CASCADE
);
```

|Column|Description|
|---|---|
|**SESSION_PRIMARY_ID**|Foreign key to `SPRING_SESSION.PRIMARY_ID`|
|**ATTRIBUTE_NAME**|Attribute key (like `"username"` or `"cart"`)|
|**ATTRIBUTE_BYTES**|Binary-serialized value of the attribute|

---

## 🧠 5. How It Works

Here’s what happens behind the scenes when you use JDBC-based sessions:

1. User logs in → Spring creates a session.
    
2. Spring saves it in `SPRING_SESSION` and `SPRING_SESSION_ATTRIBUTES`.
    
3. The browser gets a cookie named `SESSION` (or `JSESSIONID`) containing the session ID.
    
4. On next request, Spring looks up that session ID in the DB.
    
5. It restores the session state.
    
6. When session expires or user logs out → rows are deleted.
    

---

## 🔧 6. How to Enable JDBC Session in Spring Boot

### Step 1: Add Dependency

In `pom.xml`:

```xml
<dependency>
  <groupId>org.springframework.session</groupId>
  <artifactId>spring-session-jdbc</artifactId>
</dependency>
```

Spring Boot will automatically detect it and create necessary beans.

---

### Step 2: Configure in `application.yml`

```yaml
spring:
  session:
    store-type: jdbc
  datasource:
    url: jdbc:mysql://localhost:3306/myapp
    username: root
    password: nanna32100
    driver-class-name: com.mysql.cj.jdbc.Driver
server:
  servlet:
    session:
      timeout: 30m
```

---

### Step 3: Create Tables

Spring won’t create tables automatically unless you enable schema initialization.

You can use the provided SQL from Spring Session:

```bash
spring-session-jdbc/schema-mysql.sql
```

Or tell Spring to initialize automatically:

```yaml
spring.session.jdbc.initialize-schema=always
```

This will create the `SPRING_SESSION` and `SPRING_SESSION_ATTRIBUTES` tables on startup.

---

## 🧹 7. Session Cleanup

Expired sessions are automatically removed.

Spring uses this query under the hood:

```sql
DELETE FROM SPRING_SESSION WHERE EXPIRY_TIME < CURRENT_TIMESTAMP;
```

You can also trigger it manually or schedule a cleanup job.

---

## 🌍 8. In Multi-Server Setup

When you have multiple Spring Boot servers connected to the same database, all of them share session state:

```
[User] ⇄ [Load Balancer]
         ↙         ↘
   [Server 1]   [Server 2]
        \         /
       [MySQL: SPRING_SESSION]
```

✅ Any server can restore session state from DB  
✅ Works perfectly under load balancing  
✅ Survives restarts

---

## 📦 9. Example Usage

Let’s say you store a username in the session:

```java
session.setAttribute("username", "nanna");
```

Spring will store:

- Row in `SPRING_SESSION`
    
- Row in `SPRING_SESSION_ATTRIBUTES`:
    
    - `ATTRIBUTE_NAME = username`
        
    - `ATTRIBUTE_BYTES = (binary of "nanna")`
        

When you later call:

```java
session.getAttribute("username");
```

Spring retrieves and deserializes the value.

---

## ⚖️ 10. Pros & Cons

|✅ Advantages|❌ Disadvantages|
|---|---|
|Survives restarts|Slower than in-memory|
|Works across servers|DB load increases|
|Easy to monitor|Needs cleanup of expired sessions|
|Can query who’s logged in|Serialization adds overhead|

---

## 🧠 TL;DR Summary

|Item|Description|
|---|---|
|**Table**|`SPRING_SESSION` + `SPRING_SESSION_ATTRIBUTES`|
|**Purpose**|Stores session info in database|
|**Default timeout**|30 minutes|
|**Enable with**|`spring-session-jdbc`|
|**Schema init**|`spring.session.jdbc.initialize-schema=always`|
|**Multi-server ready**|✅ Yes|
|**Alternative**|Redis, MongoDB, or JWT (stateless)|

---

Would you like me to show you a **live example** (Java + MySQL) of how session data appears in `SPRING_SESSION` after login — including what’s actually stored in each column?  
It helps visualize what happens under the hood.