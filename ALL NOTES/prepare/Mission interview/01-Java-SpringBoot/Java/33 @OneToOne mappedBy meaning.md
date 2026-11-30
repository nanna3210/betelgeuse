---
notion_page_id: 3f5db6aa-17a8-81f8-b51a-fa77f32ba4e6
---
Great catch 👌 This is one of the trickiest things in JPA relationships.

---

### 🔎 What does `@OneToOne(mappedBy = "passport")` mean?

- `mappedBy` tells JPA:  
    **“This side is not the owner. The other entity has the foreign key column. Look for the field named `passport` in that entity.”**
    

So in your case:

```java
@Entity
public class Passport {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String passportNumber;

    @OneToOne(mappedBy = "passport")   // 👈 "passport" refers to the field in Person
    private Person person;
}
```

Here, `mappedBy = "passport"` means:  
👉 Go to the **Person** entity, find the field named `passport`, and that’s the **owning side** of the relationship.

---

### 📌 Person entity (owning side)

```java
@Entity
public class Person {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String name;

    @OneToOne
    @JoinColumn(name = "passport_id")   // 👈 FK column lives here
    private Passport passport;
}
```

---

### ✅ What happens in the database

- Only **Person** has a `passport_id` column (foreign key → `Passport.id`).
    
- **Passport** has no extra column — it just knows it is linked because JPA reads it through `mappedBy`.
    

---

### 🔄 Quick analogy

Think of `mappedBy` like saying:

> “I don’t own the relationship. The other class has a field called **X** that owns it. I’m just the back-reference.”

---

👉 So, `"passport"` is **the name of the field in `Person` class**:

```java
private Passport passport;
```

---

Would you like me to also illustrate this with an **actual generated SQL schema** (so you can see the columns and foreign keys that Hibernate will create)?