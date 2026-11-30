---
notion_page_id: 3f5db6aa-17a8-81c0-bda3-d497e3134f6b
---
Perfect 🙌 let’s interpret this line step by step:

```java
@OneToOne
@JoinColumn(name = "passport_id")
private Passport passport;
```

---

### 🔎 What it means in JPA:

1. **`@OneToOne`**
    
    - Declares a **one-to-one relationship** between `Person` (the entity this is inside) and `Passport`.
        
    - Each `Person` can have at most one `Passport`.
        
    - Each `Passport` can be assigned to at most one `Person`.
        
2. **`@JoinColumn(name = "passport_id")`**
    
    - Tells JPA:
        
        > “The foreign key column will be in the **Person** table, named `passport_id`.”
        
    - This column will store the **primary key value of the `Passport`** table.
        
3. **`private Passport passport;`**
    
    - The `Person` entity now has an object reference to `Passport`.
        
    - JPA will manage this mapping automatically: if you load a `Person`, Hibernate can fetch its linked `Passport`.
        

---

### ✅ Database Result

**Person Table**

|id (PK)|name|passport_id (FK → Passport.id)|
|---|---|---|
|1|John Doe|101|

**Passport Table**

|id (PK)|passportNumber|
|---|---|
|101|X12345|

---

### ⚡ Key Point

- This line makes **`Person` the owning side** of the relationship.
    
- The **foreign key lives in Person**, not in Passport.
    
- If you later put `@OneToOne(mappedBy = "passport")` inside `Passport`, that would just make it bidirectional (back reference).
    

---

👉 So in plain English:  
This annotation says **“In the `Person` table, create a column called `passport_id` that stores the id of the `Passport` this person is linked to.”**

---

Do you also want me to compare this with the opposite mapping, i.e., if we put `@JoinColumn(name="person_id")` inside `Passport` instead?