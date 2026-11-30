---
notion_page_id: 3f5db6aa-17a8-818e-83af-e5baff2e0c35
---
Love this — now we’re getting into **transaction behavior in tests** 🔥  
`@Rollback` and `@Commit` are used with Spring test transactions in **Spring Framework / Spring Boot**.

---

# 🧠 Default Behavior in Spring Tests

When you use:

```java
@SpringBootTest
@Transactional
class UserServiceTest { ... }
```

👉 Each test runs inside a **transaction**  
👉 By default, Spring **ROLLS BACK** after the test ends

So the database stays clean 🧼

---

# 🔄 1️⃣ `@Rollback`

This tells Spring:

> “After the test finishes, undo all DB changes.”

### ✅ This is the DEFAULT behavior

### Example

```java
@SpringBootTest
@Transactional
class UserServiceTest {

    @Autowired
    private UserRepository userRepository;

    @Test
    @Rollback
    void testCreateUser() {
        User user = new User("Nanna");
        userRepository.save(user);

        assertEquals(1, userRepository.count());
    }
}
```

### What happens?

✔ User is inserted  
✔ Assertion passes  
❌ After test ends → INSERT is rolled back  
✔ Database is clean

---

# 💾 2️⃣ `@Commit`

This tells Spring:

> “After the test finishes, KEEP the DB changes.”

### Example

```java
@SpringBootTest
@Transactional
class UserServiceTest {

    @Autowired
    private UserRepository userRepository;

    @Test
    @Commit
    void testCreateUser() {
        User user = new User("Nanna");
        userRepository.save(user);

        assertEquals(1, userRepository.count());
    }
}
```

### What happens?

✔ User is inserted  
✔ Test passes  
✔ Transaction COMMITTED  
✔ Data remains in DB after test

---

# 🧪 Why Would You Use `@Commit`?

Normally tests should not leave data behind.  
But `@Commit` is useful when:

🔹 You want to inspect DB manually after test  
🔹 Preparing data for another test (not recommended design though)  
🔹 Debugging issues  
🔹 Verifying DB triggers or constraints

---

# ⚖️ Summary Table

|Annotation|DB Changes After Test|
|---|---|
|_(Default)_|Rolled back|
|`@Rollback`|Rolled back|
|`@Commit`|Saved permanently|

---

# 🚨 Important Note

These work **only when the test is transactional**:

```java
@Transactional
```

Without `@Transactional`, each save is auto-committed immediately — rollback/commit annotations won’t matter.

---

# 🎯 Interview Answer

> “In Spring tests, transactions are rolled back by default to keep the database clean. `@Rollback` explicitly ensures changes are undone after the test, while `@Commit` persists the changes, which is mainly used for debugging or verifying database behavior.”

---

Want next?

👉 Difference between **`@Transactional` on tests vs on service methods**  
👉 How transactions behave with **Testcontainers**

***example***
Perfect — this is a great way to understand **test transactions + execution order together**.  
We’ll use:

- `@Transactional`
    
- `@Rollback`
    
- `@Commit`
    
- `@Order`
    

All in one example using **Spring Boot** tests.

---

# 🧱 Scenario: Testing DB Changes Across Ordered Tests

### Entity

```java
@Entity
public class User {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String name;

    // constructors, getters, setters
}
```

---

### Repository

```java
public interface UserRepository extends JpaRepository<User, Long> {
}
```

---

# 🧪 Test Class Demonstrating Transactions

```java
@SpringBootTest
@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
@Transactional
class UserTransactionTest {

    @Autowired
    private UserRepository userRepository;

    // 1️⃣ This test will COMMIT data
    @Test
    @Order(1)
    @Commit
    void testInsertUser_commit() {
        userRepository.save(new User("Nanna"));
        System.out.println("Users after insert: " + userRepository.count());
    }

    // 2️⃣ This test will ROLLBACK changes
    @Test
    @Order(2)
    @Rollback
    void testInsertUser_rollback() {
        userRepository.save(new User("Temp User"));
        System.out.println("Users during test: " + userRepository.count());
    }

    // 3️⃣ This test checks final DB state
    @Test
    @Order(3)
    void testCheckFinalCount() {
        long count = userRepository.count();
        System.out.println("Final users in DB: " + count);
    }
}
```

---

# 🔍 What Happens Step-by-Step

## ▶ Test 1 (`@Commit`)

```java
@Order(1)
@Commit
```

✔ Inserts **Nanna**  
✔ Transaction is committed  
✔ Data stays in DB

DB now contains:

```
ID | NAME
1  | Nanna
```

---

## ▶ Test 2 (`@Rollback`)

```java
@Order(2)
@Rollback
```

✔ Inserts **Temp User**  
✔ During test → count = 2  
❌ After test → transaction rolled back

DB returns to:

```
ID | NAME
1  | Nanna
```

---

## ▶ Test 3 (Default Rollback Behavior)

```java
@Order(3)
```

✔ No insert  
✔ Reads DB  
✔ Count = **1** (only Nanna remains)

---

# 📊 Console Output (What You’d See)

```
Users after insert: 1
Users during test: 2
Final users in DB: 1
```

---

# 🧠 Key Learnings

|Annotation|Effect|
|---|---|
|`@Transactional`|Each test runs in a transaction|
|`@Commit`|Saves DB changes after test|
|`@Rollback`|Discards DB changes after test|
|`@Order`|Controls test execution sequence|

---

# 🚨 Important Interview Note

Using `@Order` in tests is generally discouraged because tests should be independent.  
But it's useful for **demonstrating transaction behavior**, like we did here.

---

# 🎯 Interview-Ready Explanation

> “In Spring Boot tests, each test runs in a transaction. By default, changes are rolled back. Using `@Commit` persists changes, while `@Rollback` discards them. Combined with `@Order`, we can demonstrate how committed data remains visible to later tests while rolled-back data does not.”

---

Want next?

👉 How `@Transactional` behaves differently in **tests vs production code**