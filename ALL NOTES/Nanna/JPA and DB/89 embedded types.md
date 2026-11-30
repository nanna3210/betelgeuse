---
notion_page_id: 3f5db6aa-17a8-818d-9f29-f2b0a6dcc506
---
Excellent 🔥  
Now we enter **Java Embedded Types in JPA** — this is about `@Embeddable` and `@Embedded`.

This is different from:

- `@Inheritance`
    
- `@MappedSuperclass`
    

This is about **composition**, not inheritance.

---

# 🧠 Big Idea

> Embedded types allow you to model value objects that are stored in the same table as the owning entity.

Think:

```text
User
 ├── id
 ├── name
 └── Address (embedded object)
```

But there is **NO separate address table**.

---

# 1️⃣ What is `@Embeddable`?

> A class whose fields are mapped into the parent entity’s table.

---

## 📄 Step 1: Create Embeddable Class

### 📄 `Address.java`

```java
@Embeddable
public class Address {

    private String street;
    private String city;
    private String zipCode;
}
```

---

# 2️⃣ Use It Inside an Entity

### 📄 `User.java`

```java
@Entity
public class User {

    @Id
    @GeneratedValue
    private Long id;

    private String name;

    @Embedded
    private Address address;
}
```

---

# 📊 Database Structure

There is only ONE table:

```sql
users
-----------------------------------
id | name | street | city | zip_code
```

✔ Address fields flattened  
✔ No extra table  
✔ No joins

---

# 🧠 Important Concept

```text
Embedded = composition
Inheritance = hierarchy
MappedSuperclass = reuse
```

---

# 3️⃣ Multiple Embedded Objects (Problem)

Suppose:

```java
@Embedded
private Address homeAddress;

@Embedded
private Address officeAddress;
```

💥 Column name conflict:

- street
    
- city
    
- zipCode
    

---

# 4️⃣ Solve With `@AttributeOverrides`

```java
@Embedded
@AttributeOverrides({
    @AttributeOverride(
        name = "street",
        column = @Column(name = "home_street")
    ),
    @AttributeOverride(
        name = "city",
        column = @Column(name = "home_city")
    )
})
private Address homeAddress;
```

---

Now database:

```sql
home_street
home_city
office_street
office_city
```

---

# 5️⃣ When Should You Use Embedded Types?

Use for:

- Address
    
- Money
    
- Audit info
    
- Coordinates
    
- Geo location
    
- Composite fields
    

📌 Rule:

```text
Use embedded for value objects,
not for entities with identity.
```

---

# 6️⃣ Embedded vs Entity (CRITICAL Difference)

|Feature|Embedded|Entity|
|---|---|---|
|Has identity|❌|✅|
|Has its own table|❌|✅|
|Can be shared|❌|✅|
|Has lifecycle|❌|✅|
|Good for value objects|✅|❌|

---

# 7️⃣ Embedded Object Is Part of Parent

Deleting parent:

```java
entityManager.remove(user);
```

Address is automatically removed.

Because:

- It's not separate
    
- It’s just columns
    

---

# 8️⃣ Nested Embedded Types

You can embed inside embedded:

```java
@Embeddable
public class GeoLocation {
    private Double latitude;
    private Double longitude;
}
```

```java
@Embeddable
public class Address {
    private String city;

    @Embedded
    private GeoLocation location;
}
```

All flattened into same table.

---

# 🧠 Visual Model

```mermaid
flowchart TD
    A[User Entity]
    B[Address Embedded]
    C[street column]
    D[city column]

    A --> B
    B --> C
    B --> D
```

---

# 9️⃣ Embedded in Query

JPQL supports nested access:

```java
@Query("""
    SELECT u
    FROM User u
    WHERE u.address.city = :city
""")
List<User> findByCity(@Param("city") String city);
```

✔ Works  
✔ No join required

---

# 🔟 Embedded Collections (Advanced)

You can use:

```java
@ElementCollection
private List<Address> previousAddresses;
```

This creates a separate table.

Different concept — we can go deeper later.

---

# 🧠 Mental Model

```text
Embedded type
= Value object
= No identity
= Stored inside parent table
```

---

# 🎯 Interview-Ready Answer

> Embedded types in JPA allow modeling value objects using `@Embeddable` and `@Embedded`. Their fields are stored in the owning entity’s table and they do not have their own identity or lifecycle. They are ideal for representing concepts like address, money, or coordinates.

---

# 📌 Common & Tricky Interview Questions

### ❓ Does Embedded create a table?

➡️ ❌ No.

### ❓ Can Embedded have @Id?

➡️ ❌ No.

### ❓ Can Embedded contain another Embedded?

➡️ ✅ Yes.

### ❓ When should you NOT use Embedded?

➡️ When object has its own identity or must be shared.

### ❓ Difference between Embedded and OneToOne?

➡️ Embedded → same table  
OneToOne → separate table

---

# 🚀 What’s Next?

You are now entering advanced mapping territory.

Choose next:

1️⃣ `@ElementCollection` deep dive  
2️⃣ Composite Primary Keys (`@EmbeddedId`)  
3️⃣ Optimistic Locking (`@Version`)

Say `next 1`, `next 2`, or `next 3` 🔥