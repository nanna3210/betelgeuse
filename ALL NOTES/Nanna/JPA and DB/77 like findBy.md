---
notion_page_id: 3f5db6aa-17a8-8113-9676-df091cd8c3e8
---
Yes — Spring Data JPA supports **derived query methods** beyond `findBy...`. You can use `countBy...`, `existsBy...`, `deleteBy...`, and more, all following the same naming conventions.

### Examples

**Count queries**

```java
// Counts how many users have a given status
long countByStatus(String status);

// Counts users with a given first name and active flag
long countByFirstNameAndActive(String firstName, boolean active);
```

**Exists queries**

```java
// Checks if a user exists with a given email
boolean existsByEmail(String email);

// Checks if any active user has a given role
boolean existsByRoleAndActive(String role, boolean active);
```

**Delete queries**

```java
// Deletes all users with a given status
void deleteByStatus(String status);
```

---

### How they work

- Spring Data parses the method name and generates the query automatically.
- `countBy...` returns a `long` with the number of matching rows.
- `existsBy...` returns a `boolean` indicating whether at least one row matches.
- They are **derived queries**, so you don’t need to write JPQL or SQL manually.

---

### Enterprise usage

- `findBy...` is the most common for retrieving data.
- `countBy...` is often used for reporting, pagination, or validation.
- `existsBy...` is widely used for **existence checks** (e.g., before inserting a new record to avoid duplicates).
- `deleteBy...` is used for bulk deletes without loading entities.

---

So yes, you can use `countBy` and `existsBy` just like `findBy`. They’re part of the same **query derivation mechanism** in Spring Data JPA.

Would you like me to put together a **mini demo project** showing `findBy`, `countBy`, and `existsBy` all in action on the same `UserRepository`? That way you’ll see them side by side in real code.
Spring Data JPA’s **query derivation** mechanism supports quite a few prefixes beyond just `findBy`, `countBy`, and `existsBy`. The method name tells Spring what kind of query to generate.

### Commonly used prefixes

|Prefix|Return type|Purpose|
|---|---|---|
|`findBy...`|Entity or list|Retrieve entities matching conditions|
|`readBy...`|Entity or list|Same as `findBy` (alias)|
|`getBy...`|Entity or list|Same as `findBy` (alias)|
|`queryBy...`|Entity or list|Same as `findBy` (alias)|
|`countBy...`|`long`|Count rows matching conditions|
|`existsBy...`|`boolean`|Check if at least one row matches|
|`deleteBy...`|`void` or `long`|Delete rows matching conditions|
|`removeBy...`|`void` or `long`|Same as `deleteBy` (alias)|

---

### Extended keywords for conditions

You can also use keywords inside the method name to express conditions:

- **Comparison**: `findByAgeGreaterThan`, `findBySalaryBetween`
- **Null checks**: `findByEmailIsNull`, `findByEmailIsNotNull`
- **String matching**: `findByNameLike`, `findByNameContaining`, `findByNameStartingWith`, `findByNameEndingWith`
- **Boolean checks**: `findByActiveTrue`, `findByActiveFalse`
- **Ordering**: `findByStatusOrderByCreatedDateDesc`
- **Distinct**: `findDistinctByRole`
- **Top/First**: `findTop3ByOrderByCreatedDateDesc`, `findFirstByEmail`

---

### Example repository

```java
public interface UserRepository extends JpaRepository<User, Long> {

    List<User> findByStatus(String status);

    long countByActiveTrue();

    boolean existsByEmail(String email);

    void deleteByStatus(String status);

    List<User> findTop5ByOrderByCreatedDateDesc();

    List<User> findByAgeBetween(int min, int max);

    List<User> findDistinctByRole(String role);
}
```

---

### Enterprise usage

- **`findBy`** is the workhorse for most queries.
- **`countBy`** and **`existsBy`** are common for validation, reporting, and checks.
- **`deleteBy`** is used for bulk deletes without loading entities.
- Aliases like `readBy`, `getBy`, `queryBy`, `removeBy` exist but are less commonly used — most teams stick to `findBy`, `countBy`, `existsBy`, `deleteBy`.

---

Would you like me to prepare a **cheat sheet table** of all supported keywords (like `GreaterThan`, `Between`, `Containing`, `OrderBy`, etc.) so you can quickly reference them when writing repository methods? That’s super handy when building complex queries without JPQL.
Here’s a **cheat sheet of Spring Data JPA derived query keywords** you can use in repository method names. These keywords let you express conditions without writing JPQL or SQL.

---

## Core Prefixes

- `findBy`, `readBy`, `getBy`, `queryBy` → Retrieve entities
- `countBy` → Return count (`long`)
- `existsBy` → Return existence (`boolean`)
- `deleteBy`, `removeBy` → Bulk delete

---

## Conditional Keywords

|Keyword|Meaning|Example|
|---|---|---|
|`Is`, `Equals`|Equality|`findByStatusEquals(String status)`|
|`Not`|Negation|`findByStatusNot(String status)`|
|`IsNull`|Null check|`findByEmailIsNull()`|
|`IsNotNull`|Not null|`findByEmailIsNotNull()`|
|`True`, `False`|Boolean check|`findByActiveTrue()`|
|`GreaterThan`, `LessThan`|Comparison|`findByAgeGreaterThan(int age)`|
|`GreaterThanEqual`, `LessThanEqual`|Inclusive comparison|`findByAgeGreaterThanEqual(int age)`|
|`Between`|Range|`findByAgeBetween(int min, int max)`|
|`Like`|SQL LIKE|`findByNameLike(String pattern)`|
|`Containing`|`LIKE %value%`|`findByNameContaining(String name)`|
|`StartingWith`|`LIKE value%`|`findByNameStartingWith(String prefix)`|
|`EndingWith`|`LIKE %value`|`findByNameEndingWith(String suffix)`|
|`In`|Collection membership|`findByRoleIn(List<String> roles)`|
|`NotIn`|Not in collection|`findByRoleNotIn(List<String> roles)`|
|`OrderBy`|Sorting|`findByStatusOrderByCreatedDateDesc()`|
|`Distinct`|Remove duplicates|`findDistinctByRole(String role)`|

---

## Limiting Results

- `Top` / `First` → Limit results
    - `findTop3ByOrderByCreatedDateDesc()`
    - `findFirstByEmail(String email)`

---

## Combining Conditions

- `And`, `Or` → Logical operators
    - `findByFirstNameAndLastName(String f, String l)`
    - `findByStatusOrRole(String status, String role)`

---

### Example Repository

```java
public interface UserRepository extends JpaRepository<User, Long> {

    List<User> findByStatus(String status);

    long countByActiveTrue();

    boolean existsByEmail(String email);

    void deleteByStatus(String status);

    List<User> findTop5ByOrderByCreatedDateDesc();

    List<User> findByAgeBetween(int min, int max);

    List<User> findDistinctByRole(String role);

    List<User> findByFirstNameAndLastName(String first, String last);
}
```

---

This covers the **most commonly used keywords** in enterprise applications.

Would you like me to also show you a **visual diagram of how Spring parses these method names into query parts** (prefix → property → keyword → condition)? That makes it easier to see the “grammar” behind these derived queries.