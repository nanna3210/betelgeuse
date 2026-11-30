---
notion_page_id: 3f5db6aa-17a8-8135-9b8c-eeedf23150d1
---
Great question 👌

Let’s break down what your entity does:

```java
@Entity
public class Person {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String name;

    @OneToOne
    @JoinColumn(name = "passport_id")   // 👈 foreign key column
    private Passport passport;
}
```

---

### 🔎 What happens in the database?

- **`Person` table** will have a new column: `passport_id`.
    
- This `passport_id` will be a **foreign key** referencing the **primary key of the `Passport` table**.
    
- The **`Passport` table itself will not get any reference to `Person`** (no back column), unless you explicitly make it bidirectional.
    

---

### Example Table Structure

**Person Table**

|id (PK)|name|passport_id (FK → Passport.id)|
|---|---|---|
|1|John Doe|101|

**Passport Table**

|id (PK)|number|
|---|---|
|101|X12345|

---

### ✅ Key Point

- With `@JoinColumn(name = "passport_id")`, the **owning side is `Person`**.
    
- JPA will not create anything extra in `Passport`.
    
- If you want a **bidirectional relationship**, you must add in `Passport`:
    

```java
@Entity
public class Passport {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String number;

    @OneToOne(mappedBy = "passport")  // 👈 inverse side
    private Person person;
}
```

---

👉 So, to answer directly:  
Your current code will **only create a foreign key column (`passport_id`) in `Person` table**, nothing in `Passport`.

---

Do you want me to also show you how to make this relation **unique** (so that no two persons can share the same passport)?