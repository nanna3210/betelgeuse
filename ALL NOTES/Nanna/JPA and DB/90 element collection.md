---
notion_page_id: 3f5db6aa-17a8-8194-be4a-ecb17ffed13f
---
Perfect 🔥  
Now we go deep into **`@ElementCollection`** — one of the most misunderstood JPA mappings.

This is about storing **collections of value types**, not entities.

---

# 🧠 Big Idea

> `@ElementCollection` is used when you want to store a collection of basic or embeddable types that do NOT have their own identity.

It is NOT for entities.

---

# 1️⃣ Basic Example – Collection of Strings

## 📄 `User.java`

```java
@Entity
public class User {

    @Id
    @GeneratedValue
    private Long id;

    private String name;

    @ElementCollection
    private List<String> phoneNumbers;
}
```

---

# 📊 Database Structure

Two tables are created:

### users

```sql
id | name
```

### user_phone_numbers

```sql
user_id | phone_numbers
```

✔ Foreign key to parent  
✔ No ID column  
✔ No separate entity

---

# 🧠 Important Rule

```text
ElementCollection elements
= no primary key
= no identity
= owned entirely by parent
```

---

# 2️⃣ Collection of Embeddable Types

Let’s use Address as embedded type.

---

## 📄 `Address.java`

```java
@Embeddable
public class Address {

    private String city;
    private String street;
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

    @ElementCollection
    private List<Address> addresses;
}
```

---

# 📊 Database Structure

### users

```sql
id | name
```

### user_addresses

```sql
user_id | city | street
```

✔ No address ID  
✔ Fully dependent on user

---

# 3️⃣ Customizing Table Name

```java
@ElementCollection
@CollectionTable(
    name = "user_addresses",
    joinColumns = @JoinColumn(name = "user_id")
)
private List<Address> addresses;
```

---

# 4️⃣ Difference: ElementCollection vs OneToMany

|Feature|ElementCollection|OneToMany|
|---|---|---|
|Separate entity|❌|✅|
|Has @Id|❌|✅|
|Has lifecycle|❌|✅|
|Suitable for value object|✅|❌|
|Can exist independently|❌|✅|

---

# 5️⃣ Major Limitation ⚠️

ElementCollection is:

- Always LAZY
    
- Always fully replaced on update
    

Example:

```java
user.getAddresses().add(new Address("Delhi", "MG Road"));
```

Hibernate often:

1. Deletes all rows
    
2. Inserts all rows again
    

Not efficient for large collections.

---

# 6️⃣ Performance Warning 🚨

If you have:

```java
@ElementCollection
private List<String> tags;
```

And update one tag:

Hibernate may:

```sql
DELETE FROM user_tags WHERE user_id = ?
INSERT ...
INSERT ...
INSERT ...
```

Even if only one changed.

---

# 7️⃣ Fetching Behavior

Default:

```text
LAZY
```

If you try:

```java
user.getAddresses().size();
```

Outside transaction:

💥 LazyInitializationException

---

# 8️⃣ Querying ElementCollection

You can query like:

```java
@Query("""
    SELECT u
    FROM User u
    JOIN u.addresses a
    WHERE a.city = :city
""")
List<User> findByCity(@Param("city") String city);
```

✔ Works like join  
✔ JPA handles mapping

---

# 🧠 Visual Model

```mermaid
flowchart TD
    A[User]
    B[ElementCollection table]
    C[No ID]
    D[Foreign Key only]

    A --> B
    B --> C
    B --> D
```

---

# 9️⃣ When Should You Use ElementCollection?

Use when:

✔ Data has no identity  
✔ Cannot exist without parent  
✔ Small collections  
✔ Truly value-based

Examples:

- Tags
    
- Phone numbers
    
- Addresses (if simple)
    
- Preferences
    
- Roles (if simple enum)
    

---

# 🔟 When NOT to Use It

Avoid when:

❌ Collection grows large  
❌ Needs independent updates  
❌ Needs its own lifecycle  
❌ Needs indexing  
❌ Needs auditing

Then use `@OneToMany`.

---

# 🧠 Mental Model

```text
ElementCollection
= value collection
= dependent
= no identity
= separate table
```

---

# 🎯 Interview-Ready Answer

> `@ElementCollection` is used to persist collections of basic or embeddable value types that do not have their own identity. JPA creates a separate table linked by foreign key, and the collection is fully dependent on the parent entity.

---

# 📌 Common & Tricky Interview Questions

### ❓ Does ElementCollection have primary key?

➡️ ❌ No.

### ❓ Can ElementCollection contain entities?

➡️ ❌ No.

### ❓ Is it good for large collections?

➡️ ❌ Not recommended.

### ❓ What happens on update?

➡️ Often delete + reinsert.

### ❓ Difference between Embedded and ElementCollection?

➡️ Embedded → single object  
➡️ ElementCollection → collection of value objects

---

# 🚀 Next Advanced Topics

You’re now deep into mapping internals.

Choose next:

1️⃣ Composite Primary Keys (`@EmbeddedId`)  
2️⃣ Optimistic Locking (`@Version`)  
3️⃣ Cascade types & orphan removal

Say `next 1`, `next 2`, or `next 3` 🔥