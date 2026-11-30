---
notion_page_id: 3f5db6aa-17a8-81be-bdc9-c8fef632a6f8
---
Perfect follow-up — this is exactly where **Hibernate’s `@Type` (or modern equivalent)** is used with UUID + BINARY storage 👌

Since you’re using **Hibernate 6 / Spring Boot 3**, the approach is slightly updated.

---

# 🧠 Topic: Using UUID with `@Type` / Hibernate Mapping

## 1️⃣ What Is This?

When storing a **UUID in BINARY(16)**, Hibernate must know **how to convert UUID ↔ binary data**.

That’s where Hibernate type mapping comes in.

---

## 2️⃣ Why Is It Used?

Java UUID ≠ Database BINARY automatically.  
Hibernate needs help to:

✔ Convert UUID to 16-byte binary  
✔ Convert binary back to UUID

---

## 3️⃣ Core Idea in One Line

> We tell Hibernate how to store a UUID efficiently using a binary column type mapping.

---

## 4️⃣ Hibernate 6+ Way (Spring Boot 3)

In Hibernate 6, `@Type(type = "...")` is replaced with **`@JdbcTypeCode`**.

### ✅ Recommended Modern Mapping

```java
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

@Id
@GeneratedValue
@org.hibernate.annotations.UuidGenerator
@JdbcTypeCode(SqlTypes.BINARY)
@Column(columnDefinition = "BINARY(16)")
private UUID id;
```

---

## 5️⃣ 🗺 Mermaid Diagram — UUID Conversion Flow

```mermaid
flowchart LR
    A[Java UUID] --> B[Hibernate Type Mapping]
    B --> C[BINARY 16 Column in DB]
    C --> B
    B --> A

```

Hibernate handles conversion both ways.

---

## 6️⃣ Older Hibernate 5 Way (For Knowledge)

Before Hibernate 6:

```java
@Type(type = "org.hibernate.type.UUIDBinaryType")
@Column(columnDefinition = "BINARY(16)")
private UUID id;
```

But **this is deprecated in Hibernate 6**.

---

## 7️⃣ Real-Time Example

Microservice generating order IDs:

- Java creates UUID
    
- Hibernate stores it as compact binary
    
- DB indexes efficiently
    

---

## 8️⃣ Real-Time Use Case

|System|Why UUID Binary|
|---|---|
|Distributed microservices|No ID collision|
|High-performance DB|Smaller index size|

---

## ⚠️ Common Mistakes

❌ Using `VARCHAR(255)` for UUID  
❌ Using old `@Type` in Hibernate 6  
❌ Forgetting `columnDefinition = "BINARY(16)"`

---

## ✅ Best Practice

|Hibernate Version|Annotation|
|---|---|
|Hibernate 6+|`@JdbcTypeCode(SqlTypes.BINARY)`|
|Hibernate 5|`@Type(UUIDBinaryType)`|

---

## 🎯 Interview-Ready Answer

> “In Hibernate 6, UUID fields stored as BINARY(16) use @JdbcTypeCode(SqlTypes.BINARY) to handle conversion between Java UUID and database binary format. Earlier versions used @Type with UUIDBinaryType.”

---

## 📝 Quick Revision Notes

- UUID = 16 bytes
    
- Use BINARY(16) for performance
    
- Hibernate 6 uses `@JdbcTypeCode`
    
- Old `@Type` is legacy
    
- Always pair with `@UuidGenerator`
    

---

Next powerful topic:  
👉 Difference between `@EmbeddedId` and `@MapsId`