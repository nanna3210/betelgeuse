### Full Tutorial on Derived Query Methods in Spring Data JPA

Spring Data JPA provides a powerful feature called **query derivation** or **derived query methods**, where you can define methods in your repository interfaces using specific naming conventions. The framework automatically generates the corresponding JPQL (Java Persistence Query Language) queries based on the method name, without needing to write any SQL or JPQL manually. This simplifies data access and reduces boilerplate code in enterprise applications like banking systems.

In this tutorial, we'll cover everything from basics to advanced usage, including setup, examples, supported keywords, and best practices. We'll use a simple example of a `User` entity to demonstrate concepts. By the end, you'll be able to implement derived queries in your Spring Boot application.

#### Prerequisites
- Basic knowledge of Java, Spring Boot, and JPA.
- Tools: Java 8+, Maven or Gradle, an IDE like IntelliJ or Eclipse.
- Database: We'll use H2 (in-memory) for simplicity, but you can switch to MySQL/PostgreSQL.

#### Step 1: Setting Up a Spring Boot Project with Spring Data JPA
1. **Create a Spring Boot Project**:
   - Use Spring Initializr (https://start.spring.io) and add dependencies: **Spring Web**, **Spring Data JPA**, **H2 Database**, and **Lombok** (optional for boilerplate reduction).
   - Group: `com.example`, Artifact: `jpa-tutorial`.

2. **Configure `application.properties`** (or `application.yml`):
   ```properties
   spring.datasource.url=jdbc:h2:mem:testdb
   spring.datasource.driverClassName=org.h2.Driver
   spring.datasource.username=sa
   spring.datasource.password=
   spring.jpa.database-platform=org.hibernate.dialect.H2Dialect
   spring.jpa.hibernate.ddl-auto=update
   spring.jpa.show-sql=true  # To log generated queries
   ```

3. **Define the Entity**:
   Create a `User` entity in `com.example.entity` package:
   ```java
   import jakarta.persistence.Entity;
   import jakarta.persistence.GeneratedValue;
   import jakarta.persistence.Id;
   import lombok.Data;

   @Entity
   @Data
   public class User {
       @Id
       @GeneratedValue
       private Long id;
       private String firstName;
       private String lastName;
       private Integer age;
       private String email;
       private Boolean active;
       private Address address;  // Nested entity for later examples
   }
   ```

   For nested properties, add an `Address` entity:
   ```java
   import jakarta.persistence.Embeddable;
   import lombok.Data;

   @Embeddable
   @Data
   public class Address {
       private String street;
       private String city;
   }
   ```

4. **Define the Repository**:
   Create an interface extending `JpaRepository` in `com.example.repository`:
   ```java
   import com.example.entity.User;
   import org.springframework.data.jpa.repository.JpaRepository;

   public interface UserRepository extends JpaRepository<User, Long> {
       // Derived query methods will go here
   }
   ```

5. **Run the Application**:
   - Create a main class if not present.
   - Use `@SpringBootApplication` and run it. Spring Data JPA will auto-configure the repository.

#### Step 2: Basics of Derived Query Methods
- **How It Works**: The method name starts with a prefix like `findBy`, `existsBy`, or `countBy`, followed by property names and keywords. Spring Data parses this to build a query.
  - Example: `List<User> findByLastName(String lastName);` generates `SELECT u FROM User u WHERE u.lastName = ?1`.
- **Prefixes**: Common ones include:
  - `find...By`: Returns entities (single or list).
  - `read...By`, `get...By`, `query...By`: Aliases for `find...By`.
  - `exists...By`: Returns `boolean` for existence check.
  - `count...By`: Returns `long` for count.
  - `delete...By`, `remove...By`: Deletes matching entities and returns count or entities.
- **Return Types**: Can be `T` (single entity), `List<T>`, `Optional<T>`, `Stream<T>`, `Page<T>`, etc.
- **Null Handling**: If a parameter is `null`, some keywords like `IsNull` handle it; others treat it as `IS NULL` for equality checks.

**Example**:
```java
// In UserRepository
List<User> findByLastName(String lastName);  // Query: SELECT u FROM User u WHERE u.lastName = ?1
```

Usage in a service:
```java
@Autowired
private UserRepository userRepository;

public List<User> getUsersByLastName(String lastName) {
    return userRepository.findByLastName(lastName);
}
```

#### Step 3: Supported Keywords and Operators
Spring Data JPA supports various keywords for conditions. Here's a table of key ones with examples:

| Keyword | Example Method | Generated JPQL | Description |
|---------|----------------|-----------------|-------------|
| And | `findByFirstNameAndLastName(String first, String last)` | `WHERE u.firstName = ?1 AND u.lastName = ?2` | Combines conditions with AND. |
| Or | `findByFirstNameOrLastName(String first, String last)` | `WHERE u.firstName = ?1 OR u.lastName = ?2` | Combines with OR. |
| Between | `findByAgeBetween(int min, int max)` | `WHERE u.age BETWEEN ?1 AND ?2` | Range check. |
| LessThan / GreaterThan | `findByAgeLessThan(int age)` | `WHERE u.age < ?1` | Comparison operators. |
| IsNull / IsNotNull | `findByEmailIsNull()` | `WHERE u.email IS NULL` | Null checks. |
| Like / Containing | `findByFirstNameContaining(String substring)` | `WHERE u.firstName LIKE '%?1%'` | String matching (wildcards auto-added for Containing). |
| In / NotIn | `findByAgeIn(List<Integer> ages)` | `WHERE u.age IN ?1` | Collection-based checks. |
| True / False | `findByActiveTrue()` | `WHERE u.active = true` | Boolean checks. |
| IgnoreCase | `findByFirstNameIgnoreCase(String name)` | `WHERE UPPER(u.firstName) = UPPER(?1)` | Case-insensitive. |
| Not | `findByAgeNot(int age)` | `WHERE u.age <> ?1` | Negation. |

**Code Example**:
```java
// And + Between
List<User> findByAgeBetweenAndActiveTrue(int minAge, int maxAge);

// Like + IgnoreCase
List<User> findByEmailLikeIgnoreCase(String emailPattern);
```

#### Step 4: Property Expressions and Nested Properties
- **Property Expressions**: Method names reference entity properties (e.g., `firstName`). Properties must match entity field names (case-sensitive, camelCase).
- **Nested Properties**: Traverse associations or embedded objects using dots (e.g., `findByAddressCity(String city)` for nested `Address`).
  - Limitation: Only traverses readable properties; no writes.

**Example**:
```java
List<User> findByAddressCity(String city);  // Query: WHERE u.address.city = ?1
```

If `Address` is null, the query handles it safely.

#### Step 5: Sorting and Pagination
- **Sorting**: Add `OrderBy<Property>Asc/Desc` at the end.
  - Example: `List<User> findByLastNameOrderByFirstNameAsc(String lastName);`
- **Pagination**: Use `Pageable` or `Slice` as a parameter.
  - Requires `Page<User>` or `Slice<User>` return type.
  - Add `Top/First` + number for limiting results (e.g., `findFirst10ByLastName`).
- **Dynamic Sorting**: Pass `Sort` or `Pageable` as last parameter.

**Example**:
```java
Page<User> findByAgeGreaterThan(int age, Pageable pageable);  // Supports paging and sorting

// Usage
Pageable pageable = PageRequest.of(0, 10, Sort.by("firstName").ascending());
Page<User> users = userRepository.findByAgeGreaterThan(30, pageable);
```

#### Step 6: Special Return Types
- **Collections**: `List<T>`, `Set<T>`, `Collection<T>`.
- **Streams**: `Stream<T>` for lazy loading (close the stream after use to release resources).
  - Example: `Stream<User> findAllByActiveTrue();`
- **Optional**: For single results that might be absent.
- **Futures**: `@Async` with `CompletableFuture<T>` for asynchronous queries.

**Example**:
```java
Optional<User> findByEmail(String email);
```

#### Step 7: Limitations
- Complex queries (joins, subqueries, aggregations) aren't supported; use `@Query` for those.
- No support for dynamic projections or custom result types in derivation.
- Property names must match exactly; typos cause runtime errors.
- Limited to simple traversals; deep nesting might fail if not mapped properly.
- Performance: Generated queries might not be optimized for large datasets.

#### Step 8: Best Practices and Common Pitfalls
- **Best Practices**:
  - Use meaningful method names for readability.
  - Combine with `@Query` for complex cases.
  - Enable `spring.jpa.show-sql=true` to debug generated queries.
  - Test with real data to ensure uniqueness and performance.
  - Use pagination for large result sets to avoid memory issues.
  - For security, avoid exposing repositories directly; use services.

- **Common Pitfalls**:
  - Case sensitivity: `findByfirstname` won't work if field is `firstName`.
  - Null parameters: Use `IsNull` explicitly if needed.
  - Ambiguous methods: If multiple interpretations, it fails at startup.
  - Overuse: For very complex logic, prefer custom implementations.
  - Transactions: Ensure methods are wrapped in `@Transactional` if modifying data.

#### Step 9: Testing Your Derived Queries
Add a test class:
```java
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

@SpringBootTest
public class UserRepositoryTests {

    @Autowired
    private UserRepository userRepository;

    @Test
    public void testFindByLastName() {
        // Save a user first
        User user = new User();
        user.setLastName("Doe");
        userRepository.save(user);

        List<User> users = userRepository.findByLastName("Doe");
        assert !users.isEmpty();
    }
}
```

This covers a full tutorial on derived query methods. If you run into issues, check the logs for query generation details. For more advanced topics, explore Spring Data's projections or custom queries. If you need code for a specific scenario (e.g., in your banking system), let me know!