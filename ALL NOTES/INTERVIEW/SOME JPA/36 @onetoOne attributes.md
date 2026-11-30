---
notion_page_id: 3f5db6aa-17a8-8164-9ee0-d46bf0d134cd
---
Good question 👍 Let’s go over the **attributes of `@OneToOne`** in **Spring Data JPA (Jakarta Persistence API)**.

---

### **`@OneToOne` attributes**

1. **`mappedBy`**
    
    - Defines the field in the **other entity** that owns the relationship.
        
    - Used on the **inverse (non-owning) side** of the relationship.
        
    - Example:
        
        ```java
        @OneToOne(mappedBy = "passport")
        private Person person;
        ```
        
2. **`cascade`**
    
    - Specifies the cascade operations (like persist, merge, remove) that should be applied to the associated entity.
        
    - Example:
        
        ```java
        @OneToOne(cascade = CascadeType.ALL)
        private Passport passport;
        ```
        
3. **`fetch`**
    
    - Defines how data is loaded.
        
    - Options:
        
        - `FetchType.EAGER` (default for `@OneToOne`) → loads related entity immediately.
            
        - `FetchType.LAZY` → loads related entity only when accessed.
            
    - Example:
        
        ```java
        @OneToOne(fetch = FetchType.LAZY)
        private Passport passport;
        ```
        
4. **`optional`**
    
    - Whether the relationship is optional (i.e., the foreign key can be null).
        
    - Default = `true`.
        
    - Example:
        
        ```java
        @OneToOne(optional = false) // must always have a passport
        private Passport passport;
        ```
        
5. **`orphanRemoval`** (JPA 2.0+)
    
    - If `true`, removing the reference to the associated entity will also delete it from the database.
        
    - Example:
        
        ```java
        @OneToOne(orphanRemoval = true)
        private Passport passport;
        ```
        
6. **`targetEntity`**
    
    - Specifies the class of the associated entity if it cannot be inferred from the field type.
        
    - Rarely needed (because usually inferred).
        
    - Example:
        
        ```java
        @OneToOne(targetEntity = Passport.class)
        private Object passport;
        ```
        

---

✅ **Summary**:  
`@OneToOne` attributes let you control **ownership (`mappedBy`)**, **cascading behavior**, **fetch strategy**, **nullability (`optional`)**, **orphan removal**, and even **explicit target entity type**.

---

Do you want me to also list the **attributes of `@JoinColumn` and `@OneToOne` side by side in a table** so you can clearly compare?