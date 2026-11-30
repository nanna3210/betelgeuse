---
notion_page_id: 3f5db6aa-17a8-8128-8997-d1e7177c8084
---
Great question 🚀 — `@JoinColumn` has several attributes you can use to fine-tune how the **foreign key column** is created and behaves in the database.

Here are the most important ones:

---

### 🔑 Common `@JoinColumn` attributes

1. **`name`**
    
    - The name of the foreign key column in the owning table.
        
    - Default = `<association field name>_<referencedColumnName>`
        
    - Example:
        
        ```java
        @JoinColumn(name = "passport_id")
        ```
        
2. **`referencedColumnName`**
    
    - The column name in the target entity (the referenced table) that this FK points to.
        
    - Default = the primary key column of the target entity.
        
    - Example:
        
        ```java
        @JoinColumn(name = "passport_id", referencedColumnName = "serial_number")
        ```
        
3. **`nullable`**
    
    - Whether the FK column allows `NULL`.
        
    - Default = `true`.
        
    - Example:
        
        ```java
        @JoinColumn(name = "passport_id", nullable = false) // must always have a passport
        ```
        
4. **`unique`**
    
    - Whether the FK column should have a `UNIQUE` constraint.
        
    - Useful in `@OneToOne` relationships (since only one Person can point to one Passport).
        
    - Example:
        
        ```java
        @JoinColumn(name = "passport_id", unique = true)
        ```
        
5. **`insertable`**
    
    - Whether the column should be included in SQL `INSERT` statements.
        
    - Default = `true`.
        
    - Often set to `false` if the column is mapped elsewhere.
        
6. **`updatable`**
    
    - Whether the column should be included in SQL `UPDATE` statements.
        
    - Default = `true`.
        
    - Example:
        
        ```java
        @JoinColumn(name = "passport_id", updatable = false)
        ```
        
7. **`foreignKey`**
    
    - Lets you define the actual foreign key constraint name and behavior.
        
    - Example:
        
        ```java
        @JoinColumn(
            name = "passport_id",
            foreignKey = @ForeignKey(name = "FK_PERSON_PASSPORT")
        )
        ```
        
8. **`columnDefinition`**
    
    - Lets you specify the exact SQL column definition for the foreign key.
        
    - Example:
        
        ```java
        @JoinColumn(
            name = "passport_id",
            columnDefinition = "BIGINT NOT NULL"
        )
        ```
        
9. **`table`**
    
    - If you are using secondary tables, this specifies the table that contains the join column.
        
    - Rarely used in simple mappings.
        

---

### ✅ Example with multiple attributes

```java
@OneToOne
@JoinColumn(
    name = "passport_id",                // column in Person table
    referencedColumnName = "id",         // points to Passport.id
    nullable = false,                    // must always exist
    unique = true,                       // enforce one-to-one
    foreignKey = @ForeignKey(name = "FK_PERSON_PASSPORT")
)
private Passport passport;
```

This will create a foreign key in `Person` table:

```sql
passport_id BIGINT NOT NULL UNIQUE,
CONSTRAINT FK_PERSON_PASSPORT FOREIGN KEY (passport_id) REFERENCES Passport(id)
```

---

👉 Do you want me to also list the **rare attributes** (`table`, `insertable`, `updatable`) with examples, or keep focus only on the ones you’ll commonly use in real projects?