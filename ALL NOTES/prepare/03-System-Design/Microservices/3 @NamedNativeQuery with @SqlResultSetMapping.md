---
notion_page_id: 3f5db6aa-17a8-814a-b755-ec70c24e6de7
---
Ah, perfect, Nanna! Now we’ll go **full advanced mode**: using **`@NamedNativeQuery`** with **`@SqlResultSetMapping`** to map **partial fields** directly to a **DTO** or **entity**. This is often used in **production-grade applications** where you need type-safe native queries with partial selection.

Let’s go step by step.

---

## 🧩 1. Scenario

Suppose we have this entity:

```java
@Entity
public class Customer {
    @Id
    private Long id;
    private String name;
    private String email;
    private String city;
}
```

We want a **native query** that returns only `name` and `email` mapped to a **DTO**.

---

## 🧩 2. Create DTO

```java
public class CustomerDTO {
    private String name;
    private String email;

    public CustomerDTO(String name, String email) {
        this.name = name;
        this.email = email;
    }

    // getters
    public String getName() { return name; }
    public String getEmail() { return email; }
}
```

---

## 🧩 3. Define `@SqlResultSetMapping` + `@NamedNativeQuery`

```java
@Entity
@SqlResultSetMapping(
    name = "CustomerDTOMapping",
    classes = @ConstructorResult(
        targetClass = CustomerDTO.class,
        columns = {
            @ColumnResult(name = "name", type = String.class),
            @ColumnResult(name = "email", type = String.class)
        }
    )
)
@NamedNativeQuery(
    name = "Customer.findNameEmailByCity",
    query = "SELECT name, email FROM customer WHERE city = :city",
    resultSetMapping = "CustomerDTOMapping"
)
public class Customer {
    @Id
    private Long id;
    private String name;
    private String email;
    private String city;
}
```

**Explanation:**

- `@SqlResultSetMapping` → maps **columns from native query** to a **DTO constructor**.
    
- `@NamedNativeQuery` → the **named native SQL query**.
    
- `resultSetMapping` → refers to the mapping name.
    
- `@ColumnResult(name="...")` → must match **column aliases** in the SQL.
    

---

## 🧩 4. Using `EntityManager` to execute Named Native Query

```java
@Autowired
private EntityManager em;

public List<CustomerDTO> getCustomersByCity(String city) {
    return em.createNamedQuery("Customer.findNameEmailByCity", CustomerDTO.class)
             .setParameter("city", city)
             .getResultList();
}
```

✅ Returns a **list of CustomerDTO** directly — type-safe, no casting.

---

## 🧩 5. Update / Delete Named Native Query

You can also use **`@Modifying` + `@Transactional`** with `@NamedNativeQuery`:

```java
@NamedNativeQuery(
    name = "Customer.deleteByCity",
    query = "DELETE FROM customer WHERE city = :city"
)
```

Usage:

```java
@Modifying
@Transactional
public int deleteByCity(String city) {
    return em.createNamedQuery("Customer.deleteByCity")
             .setParameter("city", city)
             .executeUpdate();
}
```

---

## 🧩 6. Notes / Best Practices

1. **Column names / aliases must match DTO constructor parameter order.**
    
    ```sql
    SELECT name AS name, email AS email FROM customer ...
    ```
    
2. Always use **`@Transactional`** for update/delete queries.
    
3. **DTO constructor** must exist — Spring cannot use setters for `ConstructorResult`.
    
4. Works well for **complex joins**, **aggregate queries**, or **partial selection**.
    

---

## 🧩 7. Advantages

- Type-safe mapping of **native query results** to **DTOs**.
    
- Avoids **manual Object[] mapping**.
    
- Can select **partial fields**, aggregates, or joins.
    
- Reusable through **named queries**.
    

---

✅ **Summary Table**

|Feature|Use Case|Benefit|
|---|---|---|
|`@NamedNativeQuery`|Predefined native SQL|Reusable and clean|
|`@SqlResultSetMapping`|Map query result to DTO/entity|Type-safe, avoids Object[]|
|`@ConstructorResult`|DTO constructor mapping|Clean mapping to DTOs|
|`@ColumnResult`|Column alias|Maps SQL column to DTO parameter|

---

If you want, I can create a **full example with JOIN, partial fields, aggregation**, using `@NamedNativeQuery` + `@SqlResultSetMapping` so you can see **real-life production usage**.

Do you want me to do that?