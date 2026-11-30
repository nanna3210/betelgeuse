---
notion_page_id: 3f5db6aa-17a8-8146-98c8-dbaf05ebb770
---
Excellent question again, Nanna 🔥 — this is where **Spring Data JPA** really shines.  
Let’s go step-by-step on how to do **pagination with sorting** — both in **derived queries** and **custom ones**.

---

## ⚙️ 1. The Building Block — `Pageable` and `Sort`

In Spring Data JPA, pagination + sorting are both handled by the `Pageable` interface.

You create it using:

```java
PageRequest.of(pageNumber, pageSize, Sort sort);
```

`Sort` can be ascending or descending, and can sort by one or multiple fields.

---

## 🧩 2. Example Entity

Let’s take a simple `Customer` entity:

```java
@Entity
public class Customer {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String name;
    private String city;
    private Integer age;
}
```

---

## 🧭 3. Derived Query Example with Pagination + Sorting

### Repository

```java
public interface CustomerRepository extends JpaRepository<Customer, Long> {

    Page<Customer> findByCity(String city, Pageable pageable);
}
```

### Service

```java
@Service
public class CustomerService {

    @Autowired
    private CustomerRepository customerRepository;

    public Page<Customer> getCustomersByCity(String city, int page, int size, String sortField, String sortDirection) {
        Sort sort = sortDirection.equalsIgnoreCase(Sort.Direction.ASC.name())
                ? Sort.by(sortField).ascending()
                : Sort.by(sortField).descending();

        Pageable pageable = PageRequest.of(page, size, sort);
        return customerRepository.findByCity(city, pageable);
    }
}
```

### Controller

```java
@RestController
@RequestMapping("/customers")
public class CustomerController {

    @Autowired
    private CustomerService customerService;

    @GetMapping
    public Page<Customer> getCustomers(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "5") int size,
            @RequestParam(defaultValue = "name") String sortField,
            @RequestParam(defaultValue = "asc") String sortDir,
            @RequestParam(defaultValue = "Bhubaneswar") String city
    ) {
        return customerService.getCustomersByCity(city, page, size, sortField, sortDir);
    }
}
```

---

## 🧾 Example API Request

```
GET /customers?page=0&size=3&sortField=age&sortDir=desc&city=Bhubaneswar
```

---

## 📦 Example JSON Response (Spring auto-formats it)

```json
{
  "content": [
    {
      "id": 5,
      "name": "Nanna Dash",
      "city": "Bhubaneswar",
      "age": 32
    },
    {
      "id": 3,
      "name": "Abhishek Sahoo",
      "city": "Bhubaneswar",
      "age": 29
    },
    {
      "id": 1,
      "name": "Ramesh",
      "city": "Bhubaneswar",
      "age": 25
    }
  ],
  "pageable": {
    "pageNumber": 0,
    "pageSize": 3,
    "sort": {
      "empty": false,
      "unsorted": false,
      "sorted": true
    }
  },
  "totalElements": 12,
  "totalPages": 4,
  "last": false,
  "size": 3,
  "number": 0,
  "first": true,
  "numberOfElements": 3
}
```

---

## 🔄 4. Sorting by Multiple Fields

You can sort by more than one column:

```java
Sort sort = Sort.by("city").ascending().and(Sort.by("name").descending());
Pageable pageable = PageRequest.of(0, 10, sort);
```

---

## 🧠 5. You Can Also Use Sorting Without Pagination

If you just need sorting (no paging):

```java
List<Customer> findByCity(String city, Sort sort);
```

Usage:

```java
customerRepository.findByCity("Bhubaneswar", Sort.by("age").descending());
```

---

## 🚀 6. Using @Query + Pageable (Custom JPQL)

```java
@Query("SELECT c FROM Customer c WHERE c.city = :city")
Page<Customer> findAllByCity(@Param("city") String city, Pageable pageable);
```

Still supports both pagination + sorting automatically.

---

## ⚡ 7. Summary

|Feature|Supported?|Example|
|---|---|---|
|Pagination only|✅|`PageRequest.of(page, size)`|
|Sorting only|✅|`Sort.by("field").ascending()`|
|Pagination + Sorting|✅|`PageRequest.of(page, size, Sort.by("field"))`|
|Multiple sort fields|✅|`Sort.by("field1").and(Sort.by("field2"))`|
|Works with Derived Queries|✅|`findByCity(String city, Pageable pageable)`|
|Works with `@Query`|✅|Yes, JPQL + Pageable|

---

### 🔮 Pro Tip:

If you’re building a **frontend table (like Angular)**,  
you can easily bind query params (`page`, `size`, `sortField`, `sortDir`) to this controller —  
and Spring will handle all pagination + sorting logic automatically in the backend.

---

Would you like me to show you **how to send this paginated + sorted API request from Angular (using HttpClient)** and display it in a table with next/prev buttons?