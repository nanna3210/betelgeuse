---
notion_page_id: 3f5db6aa-17a8-81cd-a54b-d2416d1c39df
---
Good question 👍

In **JPA/Hibernate**, `fetch` type decides **when related entities are loaded from the database**.

### Two main types:

#### 1. **`FetchType.EAGER`**

- The related entity is **always fetched immediately** (with the main entity) using a `JOIN`.
    
- Example:
    
    ```java
    @OneToOne(fetch = FetchType.EAGER)
    private Passport passport;
    ```
    
    👉 Whenever you load a `User`, Hibernate will also load the `Passport` eagerly.
    

#### 2. **`FetchType.LAZY`**

- The related entity is **loaded only when accessed** (on demand).
    
- Hibernate uses a **proxy object** until you call a method that requires the data.
    
- Example:
    
    ```java
    @OneToMany(mappedBy = "user", fetch = FetchType.LAZY)
    private List<Order> orders;
    ```
    
    👉 When you load a `User`, orders are **not fetched** until you call `user.getOrders()`.
    

---

### Default FetchType (depends on relationship):

- `@OneToOne` → **EAGER**
    
- `@ManyToOne` → **EAGER**
    
- `@OneToMany` → **LAZY**
    
- `@ManyToMany` → **LAZY**
    

---

⚡ Example:

```java
@Entity
class User {
    @OneToOne(fetch = FetchType.LAZY, cascade = CascadeType.ALL)
    @JoinColumn(name = "passport_id")
    private Passport passport;
}
```

- Here, `passport` will be **lazy-loaded** (fetched only when used).
    

---

👉 Do you want me to also explain **why it's recommended to use `LAZY` most of the time** instead of `EAGER`?