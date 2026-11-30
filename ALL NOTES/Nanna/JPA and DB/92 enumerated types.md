---
notion_page_id: 3f5db6aa-17a8-8137-ba95-d7dd1c199e65
---
Perfect 🔥  
Now let’s master **Java Enumerated Types in JPA** — this is about mapping `enum` to database columns.

This topic is small in syntax but BIG in production impact.

---

# 🧠 Why Enums Matter

Suppose you have:

```java
public enum Status {
    ACTIVE,
    INACTIVE,
    BLOCKED
}
```

And inside entity:

```java
private Status status;
```

How does JPA store this in DB?

That’s where `@Enumerated` comes in.

---

# 1️⃣ Basic Enum Mapping

## 📄 `Status.java`

```java
public enum Status {
    ACTIVE,
    INACTIVE,
    BLOCKED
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

    @Enumerated(EnumType.STRING)
    private Status status;
}
```

---

# 🧩 Two Enum Storage Strategies

```text
EnumType.ORDINAL
EnumType.STRING
```

Let’s compare carefully.

---

# 2️⃣ EnumType.ORDINAL (Dangerous ⚠️)

```java
@Enumerated(EnumType.ORDINAL)
```

### Stored in DB as:

|Enum Value|Stored Value|
|---|---|
|ACTIVE|0|
|INACTIVE|1|
|BLOCKED|2|

---

### ❌ Problem

If you later reorder enum:

```java
public enum Status {
    BLOCKED,
    ACTIVE,
    INACTIVE
}
```

Now:

|Old Data|Meaning Changes|
|---|---|
|0|BLOCKED (was ACTIVE)|

💥 Data corruption  
💥 Production disaster

---

# 🚨 Rule

```text
NEVER use ORDINAL in production
```

Unless:

- Enum never changes
    
- You fully control schema
    
- Performance is extremely critical
    

---

# 3️⃣ EnumType.STRING (Recommended ✅)

```java
@Enumerated(EnumType.STRING)
```

Stored in DB:

|status|
|---|
|ACTIVE|
|BLOCKED|

✔ Safe  
✔ Readable  
✔ Maintainable

---

# 🧠 Why STRING Is Better

If you reorder enum:

```java
BLOCKED,
ACTIVE,
INACTIVE
```

Data still valid.

---

# 4️⃣ Database Column Example

```sql
users
--------------------------
id | name | status
--------------------------
1  | John | ACTIVE
2  | Sam  | BLOCKED
```

---

# 5️⃣ Default Behavior (Important)

If you write:

```java
private Status status;
```

Without `@Enumerated`:

👉 Default = `ORDINAL` ❌

Very dangerous.

Always explicitly write:

```java
@Enumerated(EnumType.STRING)
```

---

# 6️⃣ Enum in Query

JPQL works naturally:

```java
@Query("""
    SELECT u
    FROM User u
    WHERE u.status = :status
""")
List<User> findByStatus(@Param("status") Status status);
```

Usage:

```java
userRepository.findByStatus(Status.ACTIVE);
```

✔ Type safe  
✔ Clean

---

# 7️⃣ Enum + Native Query

Be careful:

```java
@Query(
  value = "SELECT * FROM users WHERE status = :status",
  nativeQuery = true
)
```

You must pass:

```java
Status.ACTIVE.name()
```

Because native SQL doesn’t auto-convert enum.

---

# 8️⃣ Advanced: Custom Enum Mapping (Converter)

Suppose DB stores:

```text
A
I
B
```

Instead of full string.

Create converter:

---

## 📄 `StatusConverter.java`

```java
@Converter(autoApply = true)
public class StatusConverter
        implements AttributeConverter<Status, String> {

    @Override
    public String convertToDatabaseColumn(Status status) {
        if (status == null) return null;

        return switch (status) {
            case ACTIVE -> "A";
            case INACTIVE -> "I";
            case BLOCKED -> "B";
        };
    }

    @Override
    public Status convertToEntityAttribute(String dbValue) {
        if (dbValue == null) return null;

        return switch (dbValue) {
            case "A" -> Status.ACTIVE;
            case "I" -> Status.INACTIVE;
            case "B" -> Status.BLOCKED;
            default -> throw new IllegalArgumentException();
        };
    }
}
```

Now no need for `@Enumerated`.

---

# 🧠 Enum in Embedded / ElementCollection

You can use enum inside:

```java
@ElementCollection
private List<Status> statuses;
```

JPA creates join table with enum column.

---

# 🧠 Visual Model

```mermaid
flowchart TD
    A[Enum Status]
    B[@Enumerated]
    C[DB Column]

    A --> B --> C
```

---

# 📊 STRING vs ORDINAL Comparison

|Feature|STRING|ORDINAL|
|---|---|---|
|Safe|✅|❌|
|Readable in DB|✅|❌|
|Reordering safe|✅|❌|
|Storage size|Slightly larger|Smaller|
|Recommended|✅|❌|

---

# 🎯 Interview-Ready Answer

> In JPA, enums are mapped using `@Enumerated` with either `EnumType.STRING` or `EnumType.ORDINAL`. `STRING` is recommended because it is safe against enum reordering, while `ORDINAL` stores numeric positions and can cause data corruption if enum constants are reordered.

---

# 📌 Common & Tricky Interview Questions

### ❓ What is default enum mapping?

➡️ ORDINAL (dangerous)

### ❓ Why is ORDINAL risky?

➡️ Enum reordering corrupts data.

### ❓ Which enum mapping should be used?

➡️ STRING.

### ❓ Can we customize enum mapping?

➡️ Yes, using `AttributeConverter`.

### ❓ Does enum mapping affect performance?

➡️ Slightly, but STRING is almost always fine.

---

# 🚀 Next Advanced Topics

You are now mastering entity modeling.

Choose next:

1️⃣ `@Version` and Optimistic Locking  
2️⃣ Cascade types & orphan removal  
3️⃣ Transaction isolation levels

Say `next 1`, `next 2`, or `next 3` 🔥