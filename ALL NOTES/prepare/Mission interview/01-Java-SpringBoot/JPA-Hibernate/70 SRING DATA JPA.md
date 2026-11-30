---
notion_page_id: 3f5db6aa-17a8-81a1-9592-ed1f12ab95b0
---
Got it 👍  
Let’s do **SPRING DATA JPA** **properly, from ground zero to interview-ready**, and connect it to everything you already learned (JPA, Hibernate, queries, transactions).

We are talking about **Spring Data JPA**, built on  
**Jakarta Persistence API**, implemented by  
**Hibernate**, inside **Spring Framework**.

---

# 🧩 What EXACTLY is Spring Data JPA?

> **Spring Data JPA is NOT JPA**  
> **Spring Data JPA is NOT Hibernate**

👉 It is a **repository abstraction layer** that sits **on top of JPA** and **uses Hibernate internally**.

### In one line:

> Spring Data JPA eliminates boilerplate by generating repository implementations at runtime.

---

## 🔄 Big Picture Architecture (Very Important)

```mermaid
flowchart TD
    A[Controller / Service Layer]
    B[Spring Data JPA Repository]
    C[EntityManager]
    D[Hibernate]
    E[Database]

    A --> B
    B --> C
    C --> D
    D --> E
```

👉 **EntityManager still exists**  
👉 You just don’t touch it directly most of the time

---

## 1️⃣ Why Spring Data JPA Exists (The Pain It Solves)

### Without Spring Data JPA

You had to:

- Write DAO classes
    
- Inject EntityManager
    
- Write CRUD JPQL
    
- Handle pagination manually
    

### With Spring Data JPA

You just write:

```java
public interface UserRepository extends JpaRepository<User, Long> {
}
```

💥 Done.

---

## 2️⃣ Core Repository Interfaces (Must Memorize)

|Interface|Purpose|
|---|---|
|Repository|Marker|
|CrudRepository|Basic CRUD|
|PagingAndSortingRepository|Pagination + sorting|
|**JpaRepository**|Everything (MOST USED)|

👉 **Always extend `JpaRepository` in real projects**

---

## 3️⃣ Basic Example (Entity + Repository)

### Entity (Jakarta)

```java
@Entity
public class User {

    @Id
    @GeneratedValue
    private Long id;

    private String name;
    private String email;
    private String status;
}
```

### Repository

```java
public interface UserRepository
        extends JpaRepository<User, Long> {
}
```

### What you get for FREE

```java
userRepository.save(user);
userRepository.findById(1L);
userRepository.findAll();
userRepository.deleteById(1L);
```

❌ No implementation  
❌ No SQL  
❌ No JPQL

---

## 4️⃣ Derived Query Methods (THE CORE FEATURE)

Spring Data JPA **parses method names** and generates queries.

### Example

```java
List<User> findByStatus(String status);
```

Generated JPQL:

```sql
SELECT u FROM User u WHERE u.status = :status
```

---

### More Real Examples

```java
User findByEmail(String email);

List<User> findByStatusAndName(String status, String name);

List<User> findByNameContaining(String keyword);

List<User> findByIdGreaterThan(Long id);

List<User> findByStatusIn(List<String> statuses);
```

---

## 5️⃣ Method Name Keywords (Interview Gold)

|Keyword|Meaning|
|---|---|
|And / Or|Logical|
|Between|Range|
|LessThan / GreaterThan|Comparison|
|Like / Containing|LIKE|
|In|IN|
|OrderBy|Sorting|
|IsNull / NotNull|NULL checks|

---

## 6️⃣ Custom JPQL with `@Query`

When method names become ugly or insufficient.

```java
@Query("SELECT u FROM User u WHERE u.status = :status")
List<User> findActiveUsers(@Param("status") String status);
```

✔ JPQL  
✔ Readable  
✔ Controlled query

---

## 7️⃣ Native SQL in Spring Data JPA

```java
@Query(
    value = "SELECT * FROM users WHERE status = 'ACTIVE'",
    nativeQuery = true
)
List<User> findActiveUsersNative();
```

👉 Internally still uses **EntityManager.createNativeQuery**

---

## 8️⃣ Pagination & Sorting (REAL WORLD)

### Pagination

```java
Page<User> page =
    userRepository.findAll(PageRequest.of(0, 10));
```

### Sorting

```java
List<User> users =
    userRepository.findAll(
        Sort.by("name").descending()
    );
```

---

## 9️⃣ Transactions in Spring Data JPA (Preview)

- Repository methods are **transactional by default**
    
- `save`, `delete` → write transaction
    
- `find*` → read-only transaction
    

👉 You normally put `@Transactional` on **service layer**, not repository.

---

## 🔟 Spring Data JPA vs EntityManager

|Aspect|EntityManager|Spring Data JPA|
|---|---|---|
|Boilerplate|High|Very low|
|CRUD|Manual|Auto|
|Query reuse|Manual|Repository|
|Control|Full|High (not absolute)|
|Learning curve|Steep|Easier|

👉 Spring Data JPA is a **productivity layer**, not a replacement.

---

## 🧠 Mental Model (Lock This In)

```text
Spring Data JPA
   ↓
EntityManager
   ↓
Hibernate
   ↓
Database
```

---

## 🎯 Interview-Ready Answer (Perfect)

> Spring Data JPA is a Spring module that simplifies JPA-based data access by providing repository abstractions. It eliminates boilerplate CRUD code, supports derived query methods, custom JPQL and native queries, pagination, and sorting, while internally using EntityManager and Hibernate.

---

# 📌 Common & Tricky Interview Questions

### ❓ Does Spring Data JPA replace Hibernate?

➡️ ❌ No. Hibernate is still the JPA provider.

---

### ❓ Where is EntityManager in Spring Data JPA?

➡️ Used internally by repository implementations.

---

### ❓ Can we still use EntityManager with Spring Data JPA?

➡️ ✅ Yes (custom repository implementations).

---

### ❓ Are repository methods transactional?

➡️ ✅ Yes, by default.

---

### ❓ When should you NOT use Spring Data JPA?

➡️ For heavy reporting, analytics, or very complex SQL.

---

## 🧭 What Should We Do Next?

Best next steps (choose one):

1️⃣ **@Transactional in Spring Data JPA (deep dive)**  
2️⃣ **Custom repository with EntityManager**  
3️⃣ **N+1 problem & fetch joins in Spring Data JPA**  
4️⃣ **Derived query method edge cases**

Say **“next + number”** and we’ll continue 🚀