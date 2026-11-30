---
notion_page_id: 3f5db6aa-17a8-8162-a19a-eeaf6a733872
---
Alright Nanna — let’s go step-by-step into **`PartTree.java`** and **derived queries** in **Spring Data JPA**, since these are closely related and understanding one helps you master the other.

---

## 🧩 1. What is `PartTree.java`?

`PartTree` is an **internal class** in **Spring Data JPA (and Spring Data Commons)** that powers the **derived query mechanism** — i.e., when you write repository methods like:

```java
List<User> findByFirstNameAndAgeGreaterThan(String firstName, int age);
```

Spring doesn’t require you to write SQL or JPQL manually.  
Instead, it **parses** the method name (like `findByFirstNameAndAgeGreaterThan`) into **a query structure** using `PartTree`.

---

## ⚙️ 2. Where is `PartTree.java` located?

It lives here:

```
org.springframework.data.repository.query.parser.PartTree
```

It’s used by `QueryLookupStrategy` and the JPA `JpaQueryCreator` to build queries dynamically.

---

## 🧠 3. What does `PartTree` do?

It breaks down a repository method name into **Parts** — each representing a condition.

Example:

```java
findByFirstNameAndAgeGreaterThan
```

gets parsed into:

|Part|Property|Keyword|Type|
|---|---|---|---|
|1|firstName|EQUALS|SimpleProperty|
|2|age|GREATER_THAN|SimpleProperty|

This parsing process happens **automatically** when the repository interface is initialized.

---

## 🔍 4. The flow (simplified)

Here’s what happens internally when you call a derived query method:

1. **Repository proxy** intercepts your method call.
    
2. Spring checks if it’s a **derived query** (method name starts with `find`, `read`, `query`, `count`, etc.).
    
3. The method name is passed into `PartTree`.
    
    ```java
    PartTree tree = new PartTree("findByFirstNameAndAgeGreaterThan", User.class);
    ```
    
4. The tree is parsed into **subject** (`find` → type of query) and **predicate** (`FirstNameAndAgeGreaterThan` → conditions).
    
5. Then, a **JpaQueryCreator** (or equivalent for MongoDB, Cassandra, etc.) uses the parsed tree to **generate the JPQL/SQL query**.
    

---

## 💬 5. Supported Keywords

`PartTree` understands many keywords (case-insensitive).  
Some common ones are:

|Keyword|Example|JPQL Equivalent|
|---|---|---|
|`Is`, `Equals`|`findByName`|`WHERE name = ?1`|
|`Between`|`findByAgeBetween`|`WHERE age BETWEEN ?1 AND ?2`|
|`LessThan` / `GreaterThan`|`findByPriceGreaterThan`|`WHERE price > ?1`|
|`Like` / `Containing`|`findByNameContaining`|`WHERE name LIKE %?1%`|
|`In`|`findByIdIn`|`WHERE id IN (?1)`|
|`OrderBy`|`findByNameOrderByAgeDesc`|adds `ORDER BY age DESC`|
|`IgnoreCase`|`findByEmailIgnoreCase`|`LOWER(email) = LOWER(?1)`|
|`IsNull` / `IsNotNull`|`findByPhoneIsNull`|`WHERE phone IS NULL`|

---

## 🧩 6. Example Repository

Let’s take a real example:

```java
@Repository
public interface UserRepository extends JpaRepository<User, Long> {

    List<User> findByAgeGreaterThanAndCityIgnoreCaseOrderByFirstNameAsc(int age, String city);

    Optional<User> findByEmail(String email);

    long countByActiveTrue();

    boolean existsByUsername(String username);
}
```

👉 When Spring starts, it reads each method name and builds a `PartTree` for it.

- `findByAgeGreaterThanAndCityIgnoreCaseOrderByFirstNameAsc`
    
    - **Predicate:** age > ? AND LOWER(city) = LOWER(?)
        
    - **Order:** firstName ASC
        

All that is translated to a JPQL query **without you writing it**.

---

## 🧰 7. Inside `PartTree.java` (simplified snippet)

Here’s a simplified version of what `PartTree` does internally:

```java
public class PartTree {
    private final Subject subject;
    private final Predicate predicate;

    public PartTree(String source, Class<?> domainClass) {
        // e.g., "findByAgeGreaterThanAndCity"
        this.subject = new Subject(source);
        this.predicate = new Predicate(source.substring(subject.getEndIndex()), domainClass);
    }

    public Predicate getPredicate() { return predicate; }

    public Subject getSubject() { return subject; }
}
```

Each `Predicate` contains multiple **Parts**, like:

```java
class Predicate {
    private final List<Part> parts;

    public Predicate(String source, Class<?> domainClass) {
        // Splits "AgeGreaterThanAndCity" into parts
        parts = parse(source, domainClass);
    }
}
```

Each `Part` contains metadata about one segment of your query.

---

## 🔮 8. Customizing derived queries

If the derived method name gets too long, you can use the `@Query` annotation instead:

```java
@Query("SELECT u FROM User u WHERE u.age > :age AND LOWER(u.city) = LOWER(:city)")
List<User> getUsersByAgeAndCity(@Param("age") int age, @Param("city") String city);
```

Or you can mix both — keep simple ones derived, and complex ones annotated.

---

## 🧭 9. Summary

|Concept|Role|
|---|---|
|**PartTree**|Parses the repository method name into query parts.|
|**Part**|Represents a single condition like `ageGreaterThan`.|
|**Predicate**|A collection of parts (conditions).|
|**Subject**|The main operation (find, count, delete, etc.).|
|**JpaQueryCreator**|Converts the `PartTree` into actual JPQL/SQL.|

---

## 📚 10. Recommended reading

- [Spring Data JPA Reference (Derived Queries)](https://docs.spring.io/spring-data/jpa/docs/current/reference/html/#repositories.query-methods.query-creation)
    
- [PartTree Source Code on GitHub](https://github.com/spring-projects/spring-data-commons/blob/main/src/main/java/org/springframework/data/repository/query/parser/PartTree.java)
    

---

Would you like me to show you **a visual diagram of how Spring parses `findBy...` using `PartTree`** (from method name → JPQL query)?  
That will make it crystal clear.