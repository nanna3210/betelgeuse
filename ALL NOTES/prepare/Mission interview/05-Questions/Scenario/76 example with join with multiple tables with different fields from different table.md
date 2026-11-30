---
notion_page_id: 3f5db6aa-17a8-81c1-9689-e7a71ee43c63
---
Perfect 👌 — let’s now dive deep into **JPA Criteria API with joins involving multiple tables**, selecting **different fields from each table**, and I’ll explain **each line** step by step.

---

## 🧠 Why We Use Criteria API (Quick Recap)

**Criteria API** lets you:

- Build queries **dynamically at runtime** (no hard-coded JPQL strings).
    
- Get **compile-time safety** — checked by the compiler instead of runtime.
    
- Handle **complex dynamic conditions** (filters, joins, etc.) easily.
    
- Avoid string concatenation issues or SQL injection risks.
    

**Disadvantages**:

- Verbose and hard to read.
    
- Not ideal for simple static queries (use JPQL or derived queries instead).
    

---

## 🧩 Example Scenario

Let’s say you have three tables:

```java
@Entity
public class Order {
    @Id
    private Long id;
    private Date orderDate;
    private Double totalAmount;

    @ManyToOne
    private Customer customer;

    @ManyToOne
    private Product product;
}
```

```java
@Entity
public class Customer {
    @Id
    private Long id;
    private String name;
    private String city;
}
```

```java
@Entity
public class Product {
    @Id
    private Long id;
    private String name;
    private Double price;
}
```

Now we want a **custom query** to get:

> Customer name, Product name, and Order total amount  
> where the product price is greater than `500`.

---

## ⚙️ Criteria API Implementation

```java
@Service
public class OrderService {

    @PersistenceContext
    private EntityManager entityManager;

    public List<Object[]> getCustomerProductOrderDetails(Double priceThreshold) {

        // 1️⃣ Create CriteriaBuilder
        CriteriaBuilder cb = entityManager.getCriteriaBuilder();

        // 2️⃣ Define return type — Object[] because we are selecting multiple fields
        CriteriaQuery<Object[]> query = cb.createQuery(Object[].class);

        // 3️⃣ Define root table — the main entity
        Root<Order> orderRoot = query.from(Order.class);

        // 4️⃣ Join Order with Customer and Product
        Join<Order, Customer> customerJoin = orderRoot.join("customer");
        Join<Order, Product> productJoin = orderRoot.join("product");

        // 5️⃣ Select specific fields (Customer name, Product name, Order total)
        query.multiselect(
            customerJoin.get("name"),
            productJoin.get("name"),
            orderRoot.get("totalAmount")
        );

        // 6️⃣ Add WHERE condition: product price > priceThreshold
        query.where(cb.gt(productJoin.get("price"), priceThreshold));

        // 7️⃣ Execute query
        TypedQuery<Object[]> typedQuery = entityManager.createQuery(query);

        // 8️⃣ Get results
        return typedQuery.getResultList();
    }
}
```

---

## 🧾 Step-by-Step Explanation

|Line|Description|
|---|---|
|`CriteriaBuilder cb = entityManager.getCriteriaBuilder();`|Gets a builder used to construct criteria queries (like a query factory).|
|`CriteriaQuery<Object[]> query = cb.createQuery(Object[].class);`|Defines the type of result the query will return — here, an array of objects since we’re selecting multiple columns.|
|`Root<Order> orderRoot = query.from(Order.class);`|Defines the root entity from which joins and selections will start (similar to the FROM clause in SQL).|
|`Join<Order, Customer> customerJoin = orderRoot.join("customer");`|Creates an **INNER JOIN** with the Customer table using the relationship field `customer`.|
|`Join<Order, Product> productJoin = orderRoot.join("product");`|Creates another **INNER JOIN** with Product.|
|`query.multiselect(...)`|Specifies the columns/fields to select — you can mix fields from different tables.|
|`query.where(cb.gt(productJoin.get("price"), priceThreshold));`|Adds a condition to the WHERE clause (product price > priceThreshold).|
|`TypedQuery<Object[]> typedQuery = entityManager.createQuery(query);`|Converts the CriteriaQuery into an executable JPA query.|
|`typedQuery.getResultList();`|Runs the query and returns a list of results (each row as an `Object[]`).|

---

## 📦 Using DTO Instead of Object[]

You can return a proper DTO instead of `Object[]` for readability.

```java
public class OrderSummaryDTO {
    private String customerName;
    private String productName;
    private Double totalAmount;

    public OrderSummaryDTO(String customerName, String productName, Double totalAmount) {
        this.customerName = customerName;
        this.productName = productName;
        this.totalAmount = totalAmount;
    }
}
```

Modify the query:

```java
CriteriaQuery<OrderSummaryDTO> query = cb.createQuery(OrderSummaryDTO.class);
Root<Order> orderRoot = query.from(Order.class);
Join<Order, Customer> customerJoin = orderRoot.join("customer");
Join<Order, Product> productJoin = orderRoot.join("product");

query.select(cb.construct(OrderSummaryDTO.class,
        customerJoin.get("name"),
        productJoin.get("name"),
        orderRoot.get("totalAmount")
));

query.where(cb.gt(productJoin.get("price"), priceThreshold));
```

✅ Now, the result will be a list of `OrderSummaryDTO` objects directly — no casting or manual mapping needed.

---

## ⚡ Advantages of Criteria API for Joins

- Safe and **compile-time checked**.
    
- Flexible for **dynamic filters** (add conditions based on input).
    
- Supports **joins**, **subqueries**, and **aggregations**.
    
- Can easily **map to DTOs**.
    

---

## ⚠️ Disadvantages

- Very **verbose** compared to JPQL.
    
- Harder to read and maintain for static queries.
    
- Slower to write compared to simple `@Query` annotations.
    

---

Would you like me to extend this example to include **dynamic filtering** (e.g., add conditions only if parameters are not null)? That’s where Criteria API really shines.
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

