---
notion_page_id: 3f5db6aa-17a8-8143-ac24-eee38e172437
---
**In Spring Data JPA, you can retrieve data using several approaches: derived finder methods, `@Query` (JPQL or native SQL), named queries, stored procedures, entity graphs, and even lower-level tools like `JdbcTemplate`. Each method balances convenience, flexibility, and performance.**

---

## 🔑 Main Ways to Query Data in Spring Data JPA

### 1. **Finder Methods**

- Define methods in your repository interface following naming conventions.
- Spring parses the method name and generates the query automatically.
- Example:
    
    ```java
    List<User> findByEmailAndLastName(String email, String lastName);
    ```
    
- Translates to:
    
    ```sql
    SELECT u FROM User u WHERE u.email = ?1 AND u.lastName = ?2
    ```
    

---

### 2. **@Query Annotation**

- Write custom JPQL or native SQL directly.
- Useful for complex queries not supported by method names.
- Example (JPQL):
    
    ```java
    @Query("SELECT u FROM User u WHERE u.age > :age")
    List<User> findUsersOlderThan(@Param("age") int age);
    ```
    
- Example (Native SQL):
    
    ```java
    @Query(value = "SELECT * FROM user WHERE age > ?1", nativeQuery = true)
    List<User> findUsersOlderThanNative(int age);
    ```
    

---

### 3. **Named Queries**

- Predefine queries in the entity class using `@NamedQuery`.
- Example:
    
    ```java
    @Entity
    @NamedQuery(name="User.findByName",
                query="SELECT u FROM User u WHERE u.name = :name")
    public class User { ... }
    ```
    
- Repository:
    
    ```java
    List<User> findByName(String name);
    ```
    

---

### 4. **Stored Procedures**

- Call database stored procedures using `@Procedure`.
- Example:
    
    ```java
    @Procedure("calculate_bonus")
    int calculateBonus(Long empId);
    ```
    

---

### 5. **Entity Graphs**

- Control fetching strategy (avoid N+1 problem).
- Example:
    
    ```java
    @EntityGraph(attributePaths = {"roles", "permissions"})
    List<User> findAll();
    ```
    

---

### 6. **Specification API**

- Build dynamic queries programmatically.
- Example:
    
    ```java
    Specification<User> spec = (root, query, cb) ->
        cb.equal(root.get("status"), "ACTIVE");
    List<User> users = repo.findAll(spec);
    ```
    

---

### 7. **Query by Example (QBE)**

- Provide a probe object and let Spring match fields.
- Example:
    
    ```java
    User probe = new User();
    probe.setLastName("Nav");
    Example<User> example = Example.of(probe);
    repo.findAll(example);
    ```
    

---

### 8. **JdbcTemplate**

- Lower-level API for direct SQL queries.
- Example:
    
    ```java
    jdbcTemplate.query("SELECT * FROM user",
        (rs, rowNum) -> new User(rs.getLong("id"), rs.getString("name")));
    ```
    

---

## 📊 Comparison Table

|**Method**|**Type**|**Use Case**|
|---|---|---|
|**Finder Methods**|Convention-based|Simple lookups|
|**@Query JPQL**|Custom JPQL|Complex queries|
|**@Query Native**|Raw SQL|DB-specific queries|
|**Named Queries**|Predefined JPQL|Reusable queries|
|**Stored Procedures**|DB procedure|Heavy logic in DB|
|**Entity Graphs**|Fetch strategy|Avoid N+1 problem|
|**Specification API**|Programmatic|Dynamic queries|
|**Query by Example**|Probe object|Simple matching|
|**JdbcTemplate**|Raw SQL|Full control|

---

✅ **Summary:**

- Use **finder methods** for simple queries.
- Use **@Query** for custom JPQL/native SQL.
- Use **named queries** for reusable patterns.
- Use **entity graphs/specifications/QBE** for advanced scenarios.
- Use **JdbcTemplate** when you need raw SQL control.

---

Would you like me to **demonstrate each method with a real Spring Boot code example one by one** (like we did for propagation types), starting with finder methods?
You’re absolutely right, Nav — I missed **Criteria API**, which is another powerful way to query data in JPA. Let’s add it to the full list and explain how it fits in alongside the others.

---

## 🔑 Ways to Get Data from Database in JPA / Spring Data

### 1. **Finder Methods**

- Convention‑based method names (`findByEmail`, `findByStatusAndAge`).
- Spring generates JPQL automatically.

### 2. **@Query Annotation**

- Inline JPQL or native SQL queries.
- Flexible for complex queries.

### 3. **Named Queries**

- Predefined queries in entity classes (`@NamedQuery`).
- Reusable and centralized.

### 4. **Stored Procedures**

- Call DB procedures via `@Procedure`.
- Useful for heavy DB logic.

### 5. **Entity Graphs**

- Control fetch strategy (`@EntityGraph`).
- Avoids N+1 problem.

### 6. **Specification API**

- Programmatic, type‑safe query building.
- Great for dynamic filters.

### 7. **Query by Example (QBE)**

- Provide a probe object.
- Matches fields automatically.

### 8. **Criteria API**

- Type‑safe, programmatic query construction.
- Useful when queries must be built dynamically at runtime.
- Example:
    
    ```java
    CriteriaBuilder cb = entityManager.getCriteriaBuilder();
    CriteriaQuery<User> cq = cb.createQuery(User.class);
    Root<User> root = cq.from(User.class);
    cq.select(root).where(cb.equal(root.get("status"), "ACTIVE"));
    List<User> results = entityManager.createQuery(cq).getResultList();
    ```
    

### 9. **JdbcTemplate**

- Direct SQL execution.
- Full control, bypasses JPA.

---

## 📊 Comparison Table

|**Method**|**Type**|**Use Case**|
|---|---|---|
|**Finder Methods**|Convention-based|Simple lookups|
|**@Query JPQL/Native**|Inline query|Complex queries|
|**Named Queries**|Predefined JPQL|Reusable queries|
|**Stored Procedures**|DB procedure|Heavy DB logic|
|**Entity Graphs**|Fetch strategy|Avoid N+1 problem|
|**Specification API**|Programmatic|Dynamic queries|
|**Query by Example**|Probe object|Simple matching|
|**Criteria API**|Programmatic|Type‑safe dynamic queries|
|**JdbcTemplate**|Raw SQL|Full control|

---

## ✅ Summary

- **Criteria API** is the missing piece: it’s **type‑safe, dynamic, and programmatic**.
- It’s especially useful when queries depend on runtime conditions (e.g., building filters from user input).
- Together, these methods give you a full toolbox: from simple finder methods to raw SQL.

---

Would you like me to **demonstrate Criteria API with a real Spring Boot example** (say, filtering `User` by multiple optional fields like `status`, `age`, and `city`), so you can see how it compares to Specifications and @Query?


Alright, Nav — let’s start with **Named Queries** as the first method of fetching data in JPA/Spring Data. We’ll go step by step, one method at a time.

---

## 🔑 Named Queries

### What They Are

- **Predefined JPQL queries** attached to an entity class.
- Declared using `@NamedQuery` or `@NamedNativeQuery`.
- Reusable and centralized — you define once, then call by name.
- Spring Data automatically looks for named queries that match repository method names.

---

## 📊 Example Entity with NamedQuery

```java
@Entity
@NamedQuery(
    name = "User.findByName",
    query = "SELECT u FROM User u WHERE u.name = :name"
)
public class User {
    @Id
    private Long id;
    private String name;
    private int age;
}
```

- Here, we define a **named JPQL query** called `"User.findByName"`.
- It selects users by their `name`.

---

## ⚙️ Repository Usage

```java
public interface UserRepository extends JpaRepository<User, Long> {
    // Spring will automatically use the named query "User.findByName"
    List<User> findByName(String name);
}
```

👉 When you call `findByName("Nav")`, Spring Data JPA looks for a named query with the same name (`User.findByName`) and executes it.

---

## 🧩 Mermaid Flow Diagram

```mermaid
sequenceDiagram
    participant Client
    participant Repo as UserRepository
    participant DB

    Client->>Repo: findByName("Nav")
    Repo->>DB: Executes NamedQuery "User.findByName"
    DB-->>Repo: Returns matching users
    Repo-->>Client: List<User>
```

---

## ✅ Key Points

- **Centralized**: Queries live in the entity class, not scattered in repositories.
- **Reusable**: Multiple repositories/services can reuse the same query.
- **Automatic binding**: Repository method names map to named queries.
- **Flexibility**: You can also define `@NamedNativeQuery` for raw SQL.

---

Would you like me to now move to the **@Query annotation method** (inline JPQL/native SQL), so we can compare how it differs from NamedQuery in terms of flexibility and placement?