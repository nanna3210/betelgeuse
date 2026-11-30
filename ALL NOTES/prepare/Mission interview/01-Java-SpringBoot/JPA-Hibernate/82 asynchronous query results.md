---
notion_page_id: 3f5db6aa-17a8-81dc-9a3c-cc76d2f0a2c6
---
Nice — **asynchronous query results** are another place where people _think_ Spring Data JPA is magic and then hit weird bugs.  
Let’s go **exactly how async works, what is allowed, what is NOT, and why**.

No specs. Pure **Spring Data JPA + Spring async model**.

---

# 🧩 What Is an Asynchronous Query Result?

> An async repository method executes the database query in a **separate thread** and returns a **future-like handle** instead of blocking the caller.

Spring Data JPA supports async **RESULT DELIVERY**, **not async JDBC I/O**.

That distinction matters a lot.

---

# 1️⃣ Supported Async Return Types

Spring Data JPA allows **ONLY these**:

```text
Future<T>
CompletableFuture<T>
ListenableFuture<T> (legacy)
```

❌ NOT supported:

- `Stream<T>` (very dangerous)
    
- Reactive types (`Mono`, `Flux`) — that’s R2DBC, not JPA
    

---

# 2️⃣ Repository Method (Async)

## 📄 `UserRepository.java`

```java
@Repository
public interface UserRepository extends JpaRepository<User, Long> {

    @Async
    CompletableFuture<List<User>> findByStatus(String status);
}
```

⚠️ Key points:

- `@Async` is **mandatory**
    
- Return type must be `Future` / `CompletableFuture`
    

---

# 3️⃣ Enable Async Support (MANDATORY)

## 📄 `Application.java`

```java
@EnableAsync
@SpringBootApplication
public class DemoApplication {
}
```

Without this → method runs **synchronously**.

---

# 4️⃣ Service Usage (Correct)

## 📄 `UserService.java`

```java
@Service
public class UserService {

    private final UserRepository userRepository;

    public UserService(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    public void loadUsersAsync() {

        CompletableFuture<List<User>> future =
            userRepository.findByStatus("ACTIVE");

        future.thenAccept(users ->
            users.forEach(u -> System.out.println(u.getEmail()))
        );
    }
}
```

✔ Caller thread is not blocked  
✔ Query runs in async executor thread  
✔ Result delivered later

---

# 🧠 What Actually Happens Internally

```mermaid
flowchart TD
    A[Caller thread]
    B[Async proxy]
    C[Async executor thread]
    D[Transaction starts]
    E[JPA query executes]
    F[Result loaded into memory]
    G[Transaction commits]
    H[CompletableFuture completed]

    A --> B --> C
    C --> D --> E --> F --> G --> H
```

🚨 **Important**  
The **entire result is loaded into memory** before completing the future.

This is NOT streaming.

---

# 5️⃣ ❌ Common Misunderstanding (VERY IMPORTANT)

### People think this is async DB streaming ❌

```java
@Async
CompletableFuture<Stream<User>> findByStatus(String status); // ❌
```

### Why this is broken

- Transaction closes when method ends
    
- Stream escapes async boundary
    
- JDBC ResultSet closed
    
- 💥 Runtime failure
    

📌 **Rule**

> Async + JPA = async _delivery_, not async _streaming_

---

# 6️⃣ Async + `@Transactional` (Critical Rule)

### ❓ Do we need `@Transactional`?

➡️ **YES, but only inside the async thread**

Correct pattern:

```java
@Async
@Transactional(readOnly = true)
public CompletableFuture<List<User>> findActiveUsers() {
    return CompletableFuture.completedFuture(
        userRepository.findByStatus("ACTIVE")
    );
}
```

### Why?

- Transaction is **thread-bound**
    
- Caller thread transaction is NOT propagated
    
- Async thread needs its **own transaction**
    

---

# 7️⃣ What Happens Without Transaction?

```java
@Async
public CompletableFuture<List<User>> findActiveUsers() {
    return CompletableFuture.completedFuture(
        userRepository.findByStatus("ACTIVE")
    );
}
```

### Possible failures

- LazyInitializationException
    
- Partial loading
    
- Inconsistent reads
    

📌 Always assume **async = new transaction context**

---

# 8️⃣ Async + Exception Handling

### Repository exception → wrapped

```java
future.exceptionally(ex -> {
    System.out.println(ex.getMessage());
    return Collections.emptyList();
});
```

Spring wraps persistence exceptions into `CompletionException`.

---

# 9️⃣ Async vs Stream vs Pagination (Comparison)

|Feature|Async|Stream|Pagination|
|---|---|---|---|
|Non-blocking caller|✅|❌|❌|
|Low memory|❌|✅|❌|
|Requires transaction|✅|✅|❌|
|Cursor-based|❌|✅|❌|
|REST-friendly|⚠️|❌|✅|

---

# 🔴 BIG WARNING (Production Issue)

Async repository methods:

- Use **TaskExecutor thread pool**
    
- DB connections are held per async task
    
- Easy to exhaust connection pool
    

📌 Never fire **unbounded async DB queries**

---

# 🧠 Mental Model (Lock This In)

```text
Async JPA
= query runs in another thread
= full result loaded
≠ reactive
≠ streaming
```

---

# 🎯 Interview-Ready Answer

> Spring Data JPA supports asynchronous query results using `Future` or `CompletableFuture`. The query executes in a separate thread and the result is delivered asynchronously, but the entire result set is still loaded into memory within a transactional context. This is asynchronous delivery, not reactive or streaming I/O.

---

# 📌 Common & Tricky Interview Questions

### ❓ Is async JPA non-blocking at DB level?

➡️ ❌ No — JDBC is blocking.

### ❓ Can async return Stream?

➡️ ❌ Never.

### ❓ Does async inherit transaction?

➡️ ❌ New thread → new transaction.

### ❓ When should async JPA be used?

➡️ Background tasks, parallel queries, non-critical latency paths.

### ❓ Should async be used in REST controllers?

➡️ Rarely — prefer pagination.

---

## 🚀 What’s Next?

Natural next topics after async:

1️⃣ **Thread-bound transactions & propagation**  
2️⃣ **Connection pool exhaustion scenarios**  
3️⃣ **Reactive vs JPA (why they don’t mix)**

Say **`next + number`** and we go deeper 🔥