---
notion_page_id: 3f5db6aa-17a8-8174-9c4e-eece697572be
---
Perfect, Nanna! Let’s dive into **Native Queries that return only partial fields** — this is very common when you **don’t need the whole entity** and want **lightweight results**, often for APIs.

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

You want a **list of only `name` and `email`**, not the whole Customer entity.

---

## 🧩 2. Option A: Return `Object[]`

```java
public interface CustomerRepository extends JpaRepository<Customer, Long> {

    @Query(value = "SELECT name, email FROM customer WHERE city = :city", nativeQuery = true)
    List<Object[]> findNameAndEmailByCity(@Param("city") String city);
}
```

### Usage:

```java
List<Object[]> results = repo.findNameAndEmailByCity("Odisha");

for (Object[] row : results) {
    String name = (String) row[0];
    String email = (String) row[1];
    System.out.println(name + " | " + email);
}
```

✅ Works, but **not type-safe** and not very clean.

---

## 🧩 3. Option B: DTO Projection

### Step 1: Create DTO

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

### Step 2: Repository Method

Native query returns **Object[]**, then map to DTO:

```java
@Query(value = "SELECT name, email FROM customer WHERE city = :city", nativeQuery = true)
List<Object[]> findNameAndEmailObjectsByCity(@Param("city") String city);
```

### Step 3: Convert to DTO

```java
List<Object[]> results = repo.findNameAndEmailObjectsByCity("Odisha");

List<CustomerDTO> dtoList = results.stream()
    .map(r -> new CustomerDTO((String) r[0], (String) r[1]))
    .collect(Collectors.toList());
```

✅ Cleaner than raw `Object[]`.

---

## 🧩 4. Option C: Interface-based Projection (Spring Data)

Spring Data can automatically map **selected columns** to an interface.

### Step 1: Create Projection Interface

```java
public interface CustomerProjection {
    String getName();
    String getEmail();
}
```

### Step 2: Repository Method

```java
@Query(value = "SELECT name, email FROM customer WHERE city = :city", nativeQuery = true)
List<CustomerProjection> findCustomerProjectionByCity(@Param("city") String city);
```

### Step 3: Usage

```java
List<CustomerProjection> list = repo.findCustomerProjectionByCity("Odisha");

for (CustomerProjection c : list) {
    System.out.println(c.getName() + " | " + c.getEmail());
}
```

✅ No casting, type-safe, very clean.

---

## 🧩 5. Important Notes

1. **Column Names must match projection**
    
    - Interface getter names must match column names or aliases in SQL.
        

```java
@Query(value = "SELECT name AS name, email AS email FROM customer WHERE city = :city", nativeQuery = true)
List<CustomerProjection> findCustomerProjectionByCity(@Param("city") String city);
```

2. **Works with DTO**
    
    - For DTO mapping, you can use `@SqlResultSetMapping` if you want JPA to automatically map native query directly to DTO. But simple `Object[]` mapping is usually enough.
        
3. **Performance**
    
    - Returning only partial fields reduces memory overhead and improves query performance.
        

---

## 🧩 6. Summary of Approaches

|Approach|Type-safe|Clean|Notes|
|---|---|---|---|
|`Object[]`|❌|⚠️|Quick but requires casting|
|DTO mapping|✅|✅|Manual mapping required|
|Interface projection|✅|✅|Auto-mapping via Spring Data, very clean|

---

💡 **Pro Tip:**

- For **REST APIs**, always prefer **DTO or interface projection** over `Object[]` to avoid messy code.
    
- Use **column aliases** if DB column names differ from entity field names.
    

---

If you want, I can create a **full working example** with **Customer entity + native query + interface projection + DTO mapping** so you can see all three approaches together.

Do you want me to do that?