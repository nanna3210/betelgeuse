---
notion_page_id: 3f5db6aa-17a8-8128-a0e4-f9d499eec5b1
---
Ah 👍 what you’ve written here is **not the usual way** to model a `@OneToOne` — it actually creates **two foreign keys** and can lead to circular references in the database. Let’s go step by step:

---

### 🔎 What happens with your code:

```java
@Entity
public class Passport {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String passportNumber;

    @OneToOne
    @JoinColumn(name = "person_id")   // 👈 creates FK in Passport
    private Person person;
}
```

```java
@Entity
public class Person {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String name;

    @OneToOne
    @JoinColumn(name = "passport_id")  // 👈 creates FK in Person
    private Passport passport;
}
```

- `Person` has a column `passport_id` (FK → Passport.id).
    
- `Passport` has a column `person_id` (FK → Person.id).
    
- This creates **two foreign keys** pointing at each other.
    
- Hibernate may try to manage both → **circular relationship, schema complexity, risk of constraint errors**.
    

---

### ✅ The Correct Way

In a **One-to-One**, only **one table should have the foreign key**.  
You must clearly mark one side as the **owning side** with `@JoinColumn`, and the other as the **inverse side** with `mappedBy`.

#### Example: Person owns the relationship

```java
@Entity
public class Person {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String name;

    @OneToOne
    @JoinColumn(name = "passport_id")   // 👈 FK in Person table
    private Passport passport;
}
```

```java
@Entity
public class Passport {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String passportNumber;

    @OneToOne(mappedBy = "passport")   // 👈 inverse side
    private Person person;
}
```

---

### 🔎 Resulting schema

- **Person table** → columns: `id`, `name`, `passport_id` (FK).
    
- **Passport table** → columns: `id`, `passportNumber`.
    
- No circular FKs, just one reference.
    

---

👉 So, to answer directly:  
The way you wrote it will create **two foreign key columns** (one in each table) → not recommended.  
Instead, pick **one owning side** with `@JoinColumn` and make the other side use `mappedBy`.

---

Do you want me to also show you the version where **Passport owns the relationship** instead of Person?