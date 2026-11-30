---
notion_page_id: 3f5db6aa-17a8-816f-ad15-f873d57c3ce6
---
Spring Data JPA query methods can return a variety of types depending on what you need. The return type determines how Spring interprets the query result. Let’s go through them systematically:

---

## 🔎 Common Return Types

### 1. **Entity / Domain Object**

- If the query returns a single row, you can return the entity directly.

```java
User findByEmail(String email);
```

- Returns a `User` object (or `null` if not found).

---

### 2. **Collection / List**

- If the query returns multiple rows, you can return a collection.

```java
List<User> findByLastName(String lastName);
Set<User> findByAgeGreaterThan(int age);
```

- Spring automatically maps the result set into the collection type.

---

### 3. **Optional**

- For single results where the entity may or may not exist.

```java
Optional<User> findById(Long id);
```

- Avoids `null` checks, encourages functional style.

---

### 4. **Stream**

- For large result sets, you can stream results.

```java
Stream<User> findByActiveTrue();
```

- Useful for processing with Java Streams API.
- Requires transaction open until stream is consumed.

---

### 5. **Page / Slice**

- For pagination support.

```java
Page<User> findByLastName(String lastName, Pageable pageable);
Slice<User> findByAgeGreaterThan(int age, Pageable pageable);
```

- `Page` includes total count and page metadata.
- `Slice` is lighter, only knows if there’s a next slice.

---

### 6. **DTO / Projection**

- You can return custom objects instead of entities.

```java
interface UserSummary {
    String getName();
    String getEmail();
}

List<UserSummary> findByActiveTrue();
```

- Spring maps only selected fields into the projection.

---

### 7. **Primitive / Wrapper Types**

- For aggregate queries (count, sum, etc.).

```java
long countByActiveTrue();
int deleteByLastName(String lastName);
```

---

### 8. **Void**

- For modifying queries (update/delete).

```java
@Modifying
@Query("DELETE FROM User u WHERE u.active = false")
void deleteInactiveUsers();
```

---

## 📊 Summary Table

|Return Type|Example Method|Use Case|
|---|---|---|
|Entity|`User findByEmail(String email)`|Single entity|
|Collection|`List<User> findByLastName(String lastName)`|Multiple entities|
|Optional|`Optional<User> findById(Long id)`|Safe single result|
|Stream|`Stream<User> findByActiveTrue()`|Large datasets|
|Page|`Page<User> findByLastName(String lastName, Pageable p)`|Paginated results|
|Slice|`Slice<User> findByAgeGreaterThan(int age, Pageable p)`|Lightweight pagination|
|Projection|`List<UserSummary> findByActiveTrue()`|DTOs / partial fields|
|Primitive|`long countByActiveTrue()`|Aggregates|
|Void|`void deleteInactiveUsers()`|Modifying queries|

---

## ✅ Key Takeaways

- **Spring inspects the return type** and adapts the query execution accordingly.
- For **single results**, use entity or `Optional`.
- For **multiple results**, use `List`, `Set`, `Stream`, `Page`, or `Slice`.
- For **aggregates or projections**, use primitives or DTO interfaces.
- For **updates/deletes**, use `void` with `@Modifying`.

---

👉 Would you like me to show you **examples of complex queries with different return types** (like a `Page<User>` for pagination, a projection DTO, and an aggregate count) so you can see how they’re written in practice?


How Spring Data JPA Handles Return Types

Good question — what if a Spring Data JPA query method returns something outside the “usual suspects” (entity, list, optional, page, etc.)?

---

## 🔎 How Spring Data JPA Handles Return Types

Spring Data JPA has a **query execution engine** that inspects the declared return type of your repository method and adapts the query result accordingly.

- If the return type is **recognized** (entity, collection, optional, page, slice, stream, projection, primitive, void), Spring knows exactly how to map the result.
- If the return type is **different or unsupported**, Spring tries to:
    1. **Match it to a projection** (interface or DTO constructor).
    2. **Convert it** if possible (e.g., single column → primitive/wrapper).
    3. **Throw an exception** if it cannot map the result.

---

## 🧩 Examples of “Different” Return Types

### 1. **DTO Constructor Expressions**

```java
@Query("SELECT new com.example.UserDTO(u.name, u.email) FROM User u")
List<UserDTO> findAllUserDTOs();
```

- Return type: `List<UserDTO>` (not an entity).
- Spring maps query results into the DTO using the constructor.

---

### 2. **Interface‑based Projections**

```java
interface UserSummary {
    String getName();
    String getEmail();
}

List<UserSummary> findByActiveTrue();
```

- Return type: `List<UserSummary>` (interface).
- Spring generates a proxy that maps entity fields to the interface getters.

---

### 3. **Single Column Values**

```java
@Query("SELECT u.email FROM User u WHERE u.active = true")
List<String> findActiveUserEmails();
```

- Return type: `List<String>` (not entity).
- Spring maps the single column directly into the `String`.

---

### 4. **Custom Wrapper Types**

If you try something unusual, like:

```java
CustomResult findCustomStuff();
```

Spring will attempt to map the query result into `CustomResult`.

- If `CustomResult` has a matching constructor or is an interface projection, it works.
- If not, you’ll get a runtime error (`ConverterNotFoundException` or `IllegalStateException`).

---

## ⚡ What Happens If Return Type Is Unsupported

- Spring inspects the method signature.
- If it cannot map the query result to the declared type, it throws an exception at runtime.
- Example: Declaring `Map<String, Object>` as a return type without a proper projection → runtime error.

---

## ✅ Key Takeaways

- Spring Data JPA supports a wide range of return types: entities, collections, optionals, streams, pages, slices, primitives, void, DTOs, and projections.
- If you declare something unusual, Spring tries to interpret it as a projection or DTO.
- If it cannot, you’ll get a runtime error.
- To safely return “different” types, use **DTO constructor expressions** or **interface projections**.

---

👉 Would you like me to show you a **side‑by‑side example of the same query** returning:

1. An entity,
2. A DTO,
3. An interface projection,
4. A single column value — so you can see how Spring adapts the return type?

This is an important subtlety in Spring Data JPA: **what happens if your query returns multiple rows but your repository method declares a single entity as the return type.**

---

## 🔎 Behavior

- **Method declares a single entity**:
    
    ```java
    User findByLastName(String lastName);
    ```
    
- **Query result returns multiple rows** (e.g., several users with the same last name).

### What happens:

1. Spring Data JPA executes the derived query (`SELECT u FROM User u WHERE u.lastName = :lastName`).
2. The underlying JPA provider (Hibernate) sees multiple results.
3. JPA expects **exactly one result** for a single‑entity return type.
4. If multiple rows are found:
    - **Exception thrown**: `javax.persistence.NonUniqueResultException`.

---

## ⚡ Example

```java
// Repository method
User findByEmail(String email);

// DB has two users with the same email (bad data).
```

- Query returns 2 rows.
- JPA throws `NonUniqueResultException` because the method signature promised only one `User`.

---

## 🧩 How to Handle This

- If you expect multiple results, declare a collection:
    
    ```java
    List<User> findByLastName(String lastName);
    ```
    
- If you expect at most one result, but want to handle “no result” safely:
    
    ```java
    Optional<User> findByEmail(String email);
    ```
    
- If you want the **first match only** (even if multiple exist):
    
    ```java
    User findFirstByLastName(String lastName);
    User findTopByOrderByAgeDesc();
    ```
    
    Spring Data JPA adds `First`/`Top` keywords to limit results.

---

## ✅ Key Takeaways

- Declaring a **single entity return type** means: “I expect exactly one row.”
- If the query returns more than one row → `NonUniqueResultException`.
- If the query returns no rows → `null` (or `Optional.empty()` if using `Optional`).
- To avoid surprises:
    - Use `List<T>` if multiple results are possible.
    - Use `Optional<T>` if zero or one result is possible.
    - Use `findFirst...` or `findTop...` if you want only one row even when multiple exist.

---

👉 Would you like me to show you a **side‑by‑side demo** of the same query declared three ways (`User`, `Optional<User>`, `List<User>`) so you can see the different behaviors when the DB returns 0, 1, or many rows?