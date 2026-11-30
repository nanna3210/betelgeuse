---
notion_page_id: 3f5db6aa-17a8-814e-96b6-c65dda4e25ce
---
Perfect 🔥 Now we’ll connect **UUID concepts with actual Hibernate annotations** — exactly how it’s used in real projects.

---

# 🧠 Topic: Using UUID as Primary Key with `@Column`, `@GenericGenerator`, and `@GeneratedValue`

## 1️⃣ What Is This?

This is how we configure **Hibernate to generate UUID primary keys** and store them efficiently in the database.

We control:

- How UUID is generated
    
- How it is stored in DB
    

---

## 2️⃣ Why Is It Used?

UUIDs are useful when:

✔ IDs must be globally unique  
✔ Multiple services insert data  
✔ IDs should not be guessable

---

## 3️⃣ Core Idea in One Line

> Hibernate can generate UUIDs automatically and store them either as readable strings or compact binary values.

---

## 4️⃣ How It Works (Step-by-Step)

1. Entity is created
    
2. Hibernate generates a UUID (v4 random by default)
    
3. UUID is converted to DB format
    
4. Stored in the primary key column
    

---

## 5️⃣ 🗺 Mermaid Diagram — UUID Generation Flow

```mermaid
flowchart LR
    A[Entity Created] --> B[Hibernate UUID Generator]
    B --> C[UUID Generated]
    C --> D[Converted to DB Format]
    D --> E[Stored as Primary Key]
```

---

# 🧩 Option 1 — Store UUID as STRING (CHAR(36))

### 📌 Database Column

```sql
id CHAR(36) PRIMARY KEY
```

### 📌 Entity Mapping

```java
import org.hibernate.annotations.GenericGenerator;

@Entity
public class Order {

    @Id
    @GeneratedValue(generator = "uuid-gen")
    @GenericGenerator(name = "uuid-gen", strategy = "uuid2")
    @Column(columnDefinition = "CHAR(36)")
    private String id;
}
```

### 🧠 Explanation

|Annotation|Purpose|
|---|---|
|`@GenericGenerator`|Tells Hibernate to use UUID v4 generator|
|`@GeneratedValue`|Links to custom generator|
|`@Column`|Stores UUID as string|

---

# 🧩 Option 2 — Store UUID as BINARY(16) (Recommended)

### 📌 Database Column

```sql
id BINARY(16) PRIMARY KEY
```

### 📌 Entity Mapping

```java
import java.util.UUID;
import org.hibernate.annotations.GenericGenerator;
import org.hibernate.annotations.Type;

@Entity
public class Order {

    @Id
    @GeneratedValue(generator = "uuid-gen")
    @GenericGenerator(name = "uuid-gen", strategy = "uuid2")
    @Column(columnDefinition = "BINARY(16)")
    @Type(value = org.hibernate.type.UUIDBinaryType.class)
    private UUID id;
}
```

---

## 6️⃣ Why Use BINARY Instead of String?

|Feature|CHAR(36)|BINARY(16)|
|---|---|---|
|Storage|36 bytes|16 bytes|
|Index Speed|Slower|Faster|
|Readability|Yes|No|

---

## 7️⃣ Real-Time Example

Microservice architecture:

- Order Service generates UUID
    
- Payment Service generates UUID
    
- No collision even across systems
    

---

## 🏭 Real-Time Use Case

|System|UUID Format|
|---|---|
|Public APIs|CHAR(36)|
|High-performance DB|BINARY(16)|

---

## ⚠️ Common Mistakes

❌ Using `VARCHAR(255)` for UUID  
❌ Using UUID without indexing  
❌ Forgetting correct type mapping

---

## ✅ Best Practice

|Use Case|Mapping|
|---|---|
|Debug-friendly|String UUID|
|Production DB|Binary UUID|

---

## 🎯 Interview-Ready Answer

> “Hibernate can generate UUID primary keys using @GenericGenerator with the uuid2 strategy. The UUID can be stored as a CHAR(36) string for readability or BINARY(16) for better performance. @GeneratedValue links the generator, and @Column defines the database storage format.”

---

## 📝 Quick Revision Notes

- UUID = 128-bit ID
    
- `uuid2` = random UUID v4
    
- Store as CHAR(36) or BINARY(16)
    
- Binary is faster, string is readable
    
- Use `@GenericGenerator` + `@GeneratedValue`
    

---

Next powerful topic suggestion:  
👉 How UUID affects database indexing and fragmentation