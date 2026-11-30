---
notion_page_id: 3f5db6aa-17a8-814b-890f-e4fddd5ac704
---
Perfect, Nanna 👍 — let’s take a **real, practical JPA Criteria API example** and go **line by line** to explain _exactly what each line does and why it’s needed_.

We’ll build a **dynamic query** that searches `Customer` records by `name`, `city`, and `minAge` — all optional filters.

---

## 🧩 Example Entity

```java
@Entity
public class Customer {
    @Id
    private Long id;
    private String name;
    private String city;
    private Integer age;

    // getters, setters
}
```

---

## 🧩 Full Criteria API Example

```java
@Autowired
private EntityManager em;

public List<Customer> searchCustomers(String name, String city, Integer minAge) {

    CriteriaBuilder cb = em.getCriteriaBuilder();
    CriteriaQuery<Customer> query = cb.createQuery(Customer.class);
    Root<Customer> root = query.from(Customer.class);

    List<Predicate> predicates = new ArrayList<>();

    if (name != null) {
        predicates.add(cb.like(root.get("name"), "%" + name + "%"));
    }
    if (city != null) {
        predicates.add(cb.equal(root.get("city"), city));
    }
    if (minAge != null) {
        predicates.add(cb.greaterThanOrEqualTo(root.get("age"), minAge));
    }

    query.select(root).where(cb.and(predicates.toArray(new Predicate[0])));

    return em.createQuery(query).getResultList();
}
```

---

Now let’s break this down **line by line** 🔍

---

### `CriteriaBuilder cb = em.getCriteriaBuilder();`

🧠 **What it does:**

- `EntityManager` gives you a `CriteriaBuilder`.
    
- Think of `CriteriaBuilder` as the **query factory**.
    
- It’s responsible for creating all other query components (Predicates, Expressions, etc.).
    

👉 It’s like saying:

> “Hey JPA, I want to start building a query dynamically. Give me the tools.”

---

### `CriteriaQuery<Customer> query = cb.createQuery(Customer.class);`

🧠 **What it does:**

- Creates a **query definition** that will return objects of type `Customer`.
    
- This is the **main query container** — like writing  
    `SELECT ... FROM ...` in JPQL.
    

👉 Think:

> “I’m creating a SELECT query that will return Customer objects.”

---

### `Root<Customer> root = query.from(Customer.class);`

🧠 **What it does:**

- Defines the **entity/table** the query is selecting **FROM**.
    
- `Root<Customer>` represents the **`customer` table alias** in SQL.
    

👉 Equivalent SQL idea:

```sql
FROM customer c
```

- You’ll use `root` to refer to columns, like `root.get("name")`, `root.get("city")`.
    

---

### `List<Predicate> predicates = new ArrayList<>();`

🧠 **What it does:**

- `Predicate` objects represent **WHERE conditions**.
    
- We create a list because the query will have **variable conditions** (optional filters).
    

👉 Think:

> “I’ll collect all WHERE clauses here, depending on what user filters are given.”

---

### `if (name != null) { predicates.add(cb.like(root.get("name"), "%" + name + "%")); }`

🧠 **What it does:**

- Checks if the `name` filter is provided.
    
- If yes → adds a condition like:
    
    ```sql
    WHERE name LIKE '%Nanna%'
    ```
    
- `cb.like()` means **“name column LIKE a pattern”**.
    
- `root.get("name")` means **the `name` field of the entity/table**.
    

---

### `if (city != null) { predicates.add(cb.equal(root.get("city"), city)); }`

🧠 **What it does:**

- If `city` is provided → adds a condition:
    
    ```sql
    AND city = 'Bhubaneswar'
    ```
    
- `cb.equal()` means **column equals a value**.
    

---

### `if (minAge != null) { predicates.add(cb.greaterThanOrEqualTo(root.get("age"), minAge)); }`

🧠 **What it does:**

- Adds a filter for minimum age:
    
    ```sql
    AND age >= 25
    ```
    
- `cb.greaterThanOrEqualTo()` compares numeric or date fields.
    

---

### `query.select(root).where(cb.and(predicates.toArray(new Predicate[0])));`

🧠 **What it does:**

1. `query.select(root)` → means
    
    ```sql
    SELECT c
    ```
    
    (selects the entire entity object).
    
2. `.where(cb.and(...))` → combines all predicates using logical **AND**.
    
    Example result:
    
    ```sql
    SELECT * FROM customer 
    WHERE name LIKE '%Nanna%' AND city = 'Bhubaneswar' AND age >= 25;
    ```
    

- `predicates.toArray(new Predicate[0])` converts the list into an array because `.where()` accepts varargs, not a list.
    

---

### `return em.createQuery(query).getResultList();`

🧠 **What it does:**

1. `em.createQuery(query)` → compiles the CriteriaQuery into a **TypedQuery** (a ready-to-execute query).
    
2. `.getResultList()` → executes the SQL against the database and returns a **List**.
    

👉 Equivalent SQL executed by JPA (automatically generated):

```sql
SELECT id, name, city, age FROM customer
WHERE name LIKE '%Nanna%' AND city = 'Bhubaneswar' AND age >= 25;
```

---

## 🧩 Complete Flow Summary

|Step|Code|Purpose|
|---|---|---|
|1|`em.getCriteriaBuilder()`|Get query factory|
|2|`cb.createQuery(Customer.class)`|Create a query for Customer|
|3|`query.from(Customer.class)`|Define which table/entity to query|
|4|`List<Predicate>`|Prepare WHERE clause conditions|
|5|`cb.like() / cb.equal()`|Create filter conditions|
|6|`query.select(root).where(...)`|Build full query|
|7|`em.createQuery(query).getResultList()`|Execute query and return results|

---

## 🧠 Output Example

If you call:

```java
searchCustomers("Nanna", "Bhubaneswar", 25);
```

Generated SQL (auto-generated by JPA):

```sql
select c.id, c.name, c.city, c.age 
from customer c 
where c.name like '%Nanna%' and c.city='Bhubaneswar' and c.age >= 25;
```

---

## 🧩 Advantages of This Approach

✅ Type-safe — compiler ensures field names exist.  
✅ Fully dynamic — you can add/remove conditions at runtime.  
✅ No string concatenation — safe from SQL injection.  
✅ Works across databases (portable).

---

## 🧩 Disadvantages

❌ Verbose — a lot of boilerplate for simple queries.  
❌ Harder to read compared to plain JPQL.  
❌ Debugging the generated SQL requires enabling Hibernate logging.

---

Would you like me to take this same query and show how it would look in **JPQL**, **Native SQL**, and **Criteria API (side-by-side)** — so you can visually compare their syntax and readability differences?  
That will make the contrast between all three super clear.