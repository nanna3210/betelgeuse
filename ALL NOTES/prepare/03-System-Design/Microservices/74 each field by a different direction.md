---
notion_page_id: 3f5db6aa-17a8-810d-86a8-dc1aad6dc347
---
Beautiful follow-up, Nanna — and that’s a **pro-level question** 🌟

Yes, in **Spring Data JPA**, you can absolutely sort **each field by a different direction** (ASC/DESC) **in the same query**, whether it’s a derived query or a `@Query`.

Let’s go step-by-step 👇

---

## ⚙️ 1. Example scenario

Say you have this `Customer` entity:

```java
@Entity
public class Customer {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String city;
    private String name;
    private Integer age;
}
```

---

## 🧩 2. Derived query example

```java
public interface CustomerRepository extends JpaRepository<Customer, Long> {
    Page<Customer> findByCity(String city, Pageable pageable);
}
```

Spring automatically applies **pagination and sorting** from `Pageable`.

---

## 🧭 3. Sorting each field differently

Let’s say you want:

- `city` → ascending
    
- `name` → descending
    
- `age` → ascending
    

You can chain multiple `Sort.Order` objects like this 👇

```java
Sort sort = Sort.by(
    Sort.Order.asc("city"),
    Sort.Order.desc("name"),
    Sort.Order.asc("age")
);

Pageable pageable = PageRequest.of(page, size, sort);
Page<Customer> customers = customerRepository.findByCity("Bhubaneswar", pageable);
```

✅ **Spring will generate SQL like:**

```sql
SELECT * FROM customer
WHERE city = ?
ORDER BY city ASC, name DESC, age ASC
LIMIT ? OFFSET ?
```

---

## 🧩 4. Dynamic sorting (based on user input)

You can make it **fully dynamic**, like if your Angular frontend sends sorting info via query parameters.

### Example Controller:

```java
@RestController
@RequestMapping("/customers")
public class CustomerController {

    @Autowired
    private CustomerRepository customerRepository;

    @GetMapping
    public Page<Customer> getCustomers(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "5") int size,
            @RequestParam(defaultValue = "city,asc;name,desc;age,asc") String sort
    ) {
        // Parse sort string into multiple Sort.Order objects
        List<Sort.Order> orders = Arrays.stream(sort.split(";"))
            .map(orderStr -> {
                String[] parts = orderStr.split(",");
                return new Sort.Order(
                    parts[1].equalsIgnoreCase("asc") ? Sort.Direction.ASC : Sort.Direction.DESC,
                    parts[0]
                );
            })
            .toList();

        Pageable pageable = PageRequest.of(page, size, Sort.by(orders));
        return customerRepository.findAll(pageable);
    }
}
```

### Example Request:

```
GET /customers?page=0&size=5&sort=city,asc;name,desc;age,asc
```

✅ **Generated SQL:**

```sql
SELECT * FROM customer
ORDER BY city ASC, name DESC, age ASC
LIMIT 5 OFFSET 0
```

---

## 🧰 5. Alternative: Spring Boot auto-handling via `@SortDefault`

If you want to have **default multi-field sorting**, you can do this:

```java
@GetMapping("/paged")
public Page<Customer> getCustomersPaged(
    @SortDefault.SortDefaults({
        @SortDefault(sort = "city", direction = Sort.Direction.ASC),
        @SortDefault(sort = "name", direction = Sort.Direction.DESC)
    }) Pageable pageable
) {
    return customerRepository.findAll(pageable);
}
```

Then you can just call:

```
GET /customers/paged?page=0&size=10
```

and it will use those defaults automatically.

---

## 🧾 6. Sorting in Derived Queries + Pagination

It all works the same with **derived queries**:

```java
Page<Customer> findByCity(String city, Pageable pageable);
```

Then you can use:

```java
Sort sort = Sort.by(
    Sort.Order.asc("city"),
    Sort.Order.desc("name")
);
Pageable pageable = PageRequest.of(0, 10, sort);
```

✅ **Generated JPQL:**

```sql
SELECT c FROM Customer c
WHERE c.city = :city
ORDER BY c.city ASC, c.name DESC
```

---

## 🧠 Summary

|Goal|Approach|Example|
|---|---|---|
|Sort one field|`Sort.by("name").ascending()`|✅|
|Sort multiple fields same direction|`Sort.by("name", "city")`|✅|
|Sort each field differently|`Sort.by(Order.asc("name"), Order.desc("age"))`|✅|
|Dynamic from frontend|Parse into multiple `Sort.Order`s|✅|
|Works with derived queries|✅|`findByCity(String, Pageable)`|

---

### ⚡ Pro Tip:

If you’re using Angular or React tables, you can send sorting preferences like:

```
sort=name,desc;age,asc
```

and parse them dynamically as shown above — this is a **production-grade approach** used in real APIs.

---

Would you like me to show you how to integrate this with **Angular’s Material Table (MatTable)** so that sort clicks on each column automatically trigger this backend pagination + multi-sort API?