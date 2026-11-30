---
notion_page_id: 3f5db6aa-17a8-810b-aa4c-f098de04fa67
---
Absolutely, Nanna 👍  
Let’s make **Specification API** super simple — like a friend explaining it to you over coffee ☕

---

## 🌱 What Is Specification API (in simple words)

When you want to **search** or **filter** data in your database, you can use:

1. **Derived queries** → work for fixed conditions  
    e.g. `findByNameAndCity(String name, String city)`
    
2. **JPQL / @Query** → works for custom static queries
    
3. **Specification API** → works for **dynamic filters**  
    (where conditions may change based on user input)
    

---

## 💡 Example Situation

Imagine you have a `Product` table:

|id|name|category|price|active|
|---|---|---|---|---|
|1|Laptop|Electronics|80000|true|
|2|Chair|Furniture|2000|true|
|3|Book|Stationery|300|false|

Now your API allows users to search products by:

- category
    
- minimum price
    
- active status
    

But not all filters will come every time.

---

### 🧱 Step 1 — Entity

```java
@Entity
public class Product {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String name;
    private String category;
    private Double price;
    private Boolean active;

    // getters & setters
}
```

---

### 📚 Step 2 — Repository

You must extend `JpaSpecificationExecutor` in your repository:

```java
public interface ProductRepository
        extends JpaRepository<Product, Long>, JpaSpecificationExecutor<Product> {
}
```

This gives you methods like:

```java
findAll(Specification<Product> spec)
```

---

### ⚙️ Step 3 — Write Small Specifications

Each specification represents **one condition** (like one part of WHERE clause).

```java
public class ProductSpecs {

    public static Specification<Product> hasCategory(String category) {
        return (root, query, cb) -> cb.equal(root.get("category"), category);
    }

    public static Specification<Product> priceGreaterThan(Double price) {
        return (root, query, cb) -> cb.greaterThan(root.get("price"), price);
    }

    public static Specification<Product> isActive() {
        return (root, query, cb) -> cb.isTrue(root.get("active"));
    }
}
```

✅ Each one returns a **Predicate** (a condition for filtering).

---

### 🧠 Step 4 — Combine Them Dynamically

In your **service** class:

```java
@Service
public class ProductService {

    @Autowired
    private ProductRepository productRepository;

    public List<Product> search(String category, Double minPrice, Boolean active) {
        Specification<Product> spec = Specification.where(null);

        if (category != null)
            spec = spec.and(ProductSpecs.hasCategory(category));

        if (minPrice != null)
            spec = spec.and(ProductSpecs.priceGreaterThan(minPrice));

        if (active != null && active)
            spec = spec.and(ProductSpecs.isActive());

        return productRepository.findAll(spec);
    }
}
```

✅ This will:

- Add filters only if user provides them
    
- Build one dynamic query internally
    

---

### 🔍 Example Use

```java
// 1️⃣ Only category filter
search("Electronics", null, null);

// 2️⃣ Category + price filter
search("Electronics", 5000.0, null);

// 3️⃣ All filters
search("Electronics", 5000.0, true);
```

---

### 🧾 What Happens Internally

Spring Data JPA converts your `Specification` objects into a SQL query like:

```sql
SELECT * FROM product
WHERE category = 'Electronics'
  AND price > 5000
  AND active = true;
```

---

### ⚡ Advantages

✅ Build queries dynamically (only what you need)  
✅ No need to write multiple repository methods  
✅ Works with sorting & pagination  
✅ Easy to reuse filters

---

### ⚠️ Disadvantages

❌ More code compared to simple methods  
❌ Harder to read if many filters  
❌ A bit advanced to understand at first (but you just did 💪)

---

### 📦 Optional: Pagination Example

```java
Pageable pageable = PageRequest.of(0, 5, Sort.by("price").descending());
Page<Product> result = productRepository.findAll(spec, pageable);
```

✅ This gives **sorted + paginated** results.

---

## 🧭 In Short

|Concept|Simple Meaning|
|---|---|
|Specification|A dynamic condition (WHERE clause)|
|Predicate|A single filter like `price > 100`|
|Combining|You can `.and()` or `.or()` multiple filters|
|Result|A dynamic SQL query|

---

Would you like me to show a **real controller + service + repository** mini example (like `/search` API that uses Specification)?  
It’ll make it crystal clear how everything fits together.