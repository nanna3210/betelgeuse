---
notion_page_id: 3f5db6aa-17a8-810f-802a-f98d63975eb1
---
Perfect question. This is **core Spring + JPA thinking**, and interviewers expect a **clear “what breaks without it” answer**, not theory.

We’ll go **problem → code → what actually happens → fix**, using **JPQL + Spring Data JPA**, no Specifications.

---

# 🔥 Why `@Transactional` Is Needed

## One-line truth

> **`@Transactional` defines the transaction boundary.  
> Without it, database changes are NOT guaranteed to be saved, consistent, or atomic.**

---

# 🧩 What Problem Does `@Transactional` Solve?

It solves **4 real problems**:

1. ❌ No commit → changes may not persist
    
2. ❌ Partial updates → data inconsistency
    
3. ❌ LazyInitializationException
    
4. ❌ Multiple SQLs not treated as ONE unit of work
    

Let’s see this with **code**, not theory.

---

# ❌ Case 1: UPDATE without `@Transactional`

## 📄 `UserService.java` (WRONG)

```java
@Service
public class UserService {

    private final UserRepository userRepository;

    public UserService(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    public void updateUserStatus(Long id) {
        User user = userRepository.findById(id).orElseThrow();
        user.setStatus("ACTIVE");
    }
}
```

### ❓ Will this update the database?

👉 **NO (most of the time)**

---

## 🔍 What Actually Happens Internally

```mermaid
flowchart TD
    A[Method starts]
    B[Entity loaded]
    C[Entity modified in memory]
    D[Method ends]
    E[No transaction]
    F[No commit]
    G[No UPDATE SQL]

    A --> B --> C --> D --> E --> F --> G
```

### Why?

- Entity becomes **managed**
    
- Dirty checking happens
    
- ❌ But **no transaction**
    
- ❌ No flush
    
- ❌ No commit
    
- ❌ UPDATE never hits DB
    

---

# ✅ Case 1 FIX: Add `@Transactional`

## 📄 `UserService.java` (CORRECT)

```java
@Transactional
public void updateUserStatus(Long id) {
    User user = userRepository.findById(id).orElseThrow();
    user.setStatus("ACTIVE");
}
```

### What changes?

```mermaid
flowchart TD
    A[Transaction begins]
    B[Entity loaded]
    C[Entity modified]
    D[Dirty checking]
    E[Flush]
    F[UPDATE SQL]
    G[Commit]

    A --> B --> C --> D --> E --> F --> G
```

✔ Update guaranteed  
✔ Clean  
✔ Correct

---

# ❌ Case 2: Multiple DB Operations without `@Transactional`

## 📄 `UserService.java` (WRONG)

```java
public void createUserAndRole(User user, Role role) {
    userRepository.save(user);
    roleRepository.save(role); // ❌ fails here
}
```

### ❌ What if second save fails?

- User is saved
    
- Role is NOT saved
    
- ❌ Database is inconsistent
    

---

# ✅ Case 2 FIX: Atomicity with `@Transactional`

```java
@Transactional
public void createUserAndRole(User user, Role role) {
    userRepository.save(user);
    roleRepository.save(role);
}
```

### Result

- Either **both succeed**
    
- Or **both rollback**
    

---

# ❌ Case 3: LazyInitializationException

## 📄 `UserService.java` (WRONG)

```java
public String getUserRoleName(Long id) {
    User user = userRepository.findById(id).orElseThrow();
    return user.getRole().getRoleName(); // 💥 exception
}
```

### Why this fails?

- `role` is `LAZY`
    
- Session closed
    
- No transaction
    

---

## ✅ FIX with `@Transactional`

```java
@Transactional(readOnly = true)
public String getUserRoleName(Long id) {
    User user = userRepository.findById(id).orElseThrow();
    return user.getRole().getRoleName(); // ✅ works
}
```

---

# ❌ Case 4: JPQL BULK UPDATE without Transaction

## 📄 `UserRepository.java`

```java
@Modifying
@Query("""
   UPDATE User u
   SET u.status = 'INACTIVE'
   WHERE u.createdAt < :date
""")
int deactivateOldUsers(@Param("date") LocalDate date);
```

## 📄 `UserService.java` (WRONG)

```java
public void deactivate() {
    userRepository.deactivateOldUsers(LocalDate.now().minusYears(1));
}
```

### ❌ Result

- Runtime exception
    
- Or query executes but not committed
    

---

## ✅ FIX

```java
@Transactional
public void deactivate() {
    userRepository.deactivateOldUsers(LocalDate.now().minusYears(1));
}
```

---

# 🧠 What `@Transactional` REALLY Does

|Feature|Without|With|
|---|---|---|
|Transaction started|❌|✅|
|Commit|❌|✅|
|Rollback on exception|❌|✅|
|Lazy loading|❌|✅|
|Multiple SQL atomic|❌|✅|

---

# 🎯 Interview-Ready Answer (Perfect)

> `@Transactional` is needed to define a transaction boundary. Without it, Hibernate cannot guarantee commit, rollback, or consistency. Updates may not be flushed to the database, lazy-loaded relationships may fail, and multiple database operations may leave the system in an inconsistent state.

---

# 📌 Common & Tricky Interview Questions

### ❓ Are repository methods transactional by default?

➡️ Yes, but **service-layer transactions are recommended**.

### ❓ Why put `@Transactional` on service, not repository?

➡️ Service defines **business boundary**, not data access.

### ❓ Does SELECT need `@Transactional`?

➡️ Only if **lazy loading** or consistency is required.

### ❓ Does `@Transactional` always open DB connection?

➡️ Yes, when needed.

### ❓ What happens on RuntimeException?

➡️ Transaction **rolls back automatically**.

---

## 🚀 What’s Next?

Natural next steps (JPQL focused):

1️⃣ **Transaction propagation (REQUIRED vs REQUIRES_NEW)**  
2️⃣ **Isolation levels with real examples**  
3️⃣ **Read-only transactions (performance impact)**

Say **`next + number`** and we continue 🔥
Great follow-up. This is the **why behind the failure**, not just _“add `@Transactional` and it works”_.  
I’ll explain **mechanically**, case by case, **what Spring + Hibernate are doing internally** and **exactly what is missing without `@Transactional`**.

No specs, only **Spring Data JPA + JPQL mindset**.

---

# 🔥 Core Reason All Those Cases Failed (One Sentence)

> **Without `@Transactional`, there is no active transaction → no guaranteed flush → no commit → no persistence context continuity.**

Everything that failed traces back to this.

---

## 🧠 First, One Mental Model (Lock This In)

Hibernate needs **THREE things** to write safely:

```text
1️⃣ Active transaction
2️⃣ Persistence context alive
3️⃣ Commit (or rollback)
```

❌ Without `@Transactional` → **#1 and #3 are missing**  
⚠ Sometimes #2 exists briefly, then disappears

---

# ❌ Case 1 — Entity Update Didn’t Persist

### Code (no `@Transactional`)

```java
public void updateUserStatus(Long id) {
    User user = userRepository.findById(id).orElseThrow();
    user.setStatus("ACTIVE");
}
```

---

## 🔍 What Hibernate Actually Did

```mermaid
flowchart TD
    A[Method starts]
    B[findById executes SELECT]
    C[User becomes managed]
    D[status changed in memory]
    E[Method ends]
    F[Persistence context closed]
    G[NO transaction]
    H[NO flush]
    I[NO commit]
```

### ❌ Why it failed

- Hibernate **detected the change**
    
- But **dirty checking only triggers SQL during FLUSH**
    
- FLUSH happens:
    
    - at `commit()`
        
    - or inside an active transaction
        
- ❌ No transaction → no flush → no UPDATE
    

📌 **Key rule**

> Hibernate NEVER writes outside a transaction.

---

# ❌ Case 2 — Partial Data Saved (No Atomicity)

### Code (no `@Transactional`)

```java
public void createUserAndRole(User user, Role role) {
    userRepository.save(user); // succeeds
    roleRepository.save(role); // fails
}
```

---

## 🔍 What Actually Happened

```mermaid
flowchart TD
    A[save user]
    B[Auto-commit TRUE]
    C[User INSERT committed]
    D[save role]
    E[Exception thrown]
    F[NO rollback possible]
```

### ❌ Why it failed

- Each repository call runs in **its own auto-commit**
    
- First INSERT committed immediately
    
- Second INSERT failed
    
- ❌ No surrounding transaction to rollback everything
    

📌 **Without `@Transactional`**

> Each DB call is independent → **no atomicity**

---

# ❌ Case 3 — `LazyInitializationException`

### Code (no `@Transactional`)

```java
public String getUserRoleName(Long id) {
    User user = userRepository.findById(id).orElseThrow();
    return user.getRole().getRoleName(); // 💥
}
```

---

## 🔍 Internal Timeline

```mermaid
flowchart TD
    A[findById]
    B[User loaded]
    C[Transaction ends immediately]
    D[Session closed]
    E[Access lazy role]
    F[Exception]
```

### ❌ Why it failed

- `role` is `LAZY`
    
- Hibernate loads lazy relations **only while session is open**
    
- Session is tied to transaction
    
- ❌ No transaction → session closed early
    

📌 **Key rule**

> Lazy loading requires an **open persistence context**, which usually means an active transaction.

---

# ❌ Case 4 — JPQL Bulk Update Didn’t Work

### Code

```java
@Modifying
@Query("""
 UPDATE User u SET u.status = 'INACTIVE'
 WHERE u.createdAt < :date
""")
int deactivateOldUsers(LocalDate date);
```

### Called without `@Transactional`

---

## 🔍 What Hibernate Tried

```mermaid
flowchart TD
    A[Bulk UPDATE JPQL]
    B[Requires transaction]
    C[No transaction present]
    D[Exception or no commit]
```

### ❌ Why it failed

- Bulk JPQL **bypasses persistence context**
    
- It talks **directly to DB**
    
- DB requires a transaction for UPDATE
    
- ❌ No transaction → illegal state or no commit
    

📌 **Bulk operations ALWAYS need `@Transactional`**

---

# ❌ Hidden Problem — Flush Never Happened

### Important detail most people miss 👇

Hibernate lifecycle:

```text
Entity change
   ↓
Dirty checking
   ↓
FLUSH (needs transaction)
   ↓
COMMIT
```

Without `@Transactional`:

```text
Entity change
   ↓
Dirty checking
   ❌ STOP (no flush)
```

---

# 🧠 What `@Transactional` ACTUALLY ADDS

When you add `@Transactional`, Spring does this:

```mermaid
flowchart TD
    A[Method enters]
    B[Transaction opened]
    C[Persistence context bound]
    D[Method executes]
    E[Flush triggered]
    F[Commit]
    G[Session closed]
```

That’s **everything Hibernate needs**.

---

# 🎯 Final Root Cause Summary (Interview-Perfect)

|Failure|Root Cause|
|---|---|
|Update not saved|No transaction → no flush|
|Partial save|No transaction → no rollback|
|LazyInitializationException|Session closed early|
|Bulk JPQL fails|DB requires transaction|
|Inconsistent data|No atomic boundary|

---

# 🧠 One Sentence You Should Remember Forever

> **`@Transactional` is not about annotations — it is about giving Hibernate permission to flush and commit safely.**

---

# 📌 Common & Tricky Interview Questions

### ❓ Why does Hibernate allow SELECT without transaction but not UPDATE?

➡️ Because reads don’t require commit; writes do.

### ❓ Can auto-commit replace `@Transactional`?

➡️ ❌ No — auto-commit breaks atomicity.

### ❓ Is `@Transactional` a Spring feature or JPA feature?

➡️ Spring feature controlling JPA transactions.

### ❓ Does `@Transactional` always open DB connection?

➡️ Yes, when DB interaction occurs.

---

## 🚀 What Next?

Now the **natural continuation** is:

1️⃣ **Transaction propagation (REQUIRED vs REQUIRES_NEW)**  
2️⃣ **Isolation levels with real anomalies (dirty read, phantom read)**

Say **`next 1`** or **`next 2`** 🔥

The issue comes down to **transaction boundaries and persistence context behavior** in JPA/Spring Data JPA.

### What happens in your code

```java
public void updateUserStatus(Long id) {
    User user = userRepository.findById(id).orElseThrow();
    user.setStatus("ACTIVE");
}
```

- You load the entity with `findById(...)`.
- You modify its state (`user.setStatus("ACTIVE")`).
- But you **never call `save(...)`**, and you also didn’t annotate the method with `@Transactional`.

Without a transaction, the persistence context is not active, so the entity is detached after retrieval. Changing its field does not trigger dirty checking, and nothing gets flushed to the database.

---

### Why `@Transactional` matters

- If you annotate the method with `@Transactional`, Spring opens a transaction and keeps the entity **managed** in the persistence context.
- When you change the field, JPA’s **dirty checking** mechanism detects the change.
- At transaction commit, Hibernate automatically flushes the update SQL to the database.
- Without `@Transactional`, the entity is detached, so changes are lost.

---

### Correct approaches

**Option 1: Use `@Transactional`**

```java
@Transactional
public void updateUserStatus(Long id) {
    User user = userRepository.findById(id).orElseThrow();
    user.setStatus("ACTIVE"); // dirty checking will persist this change
}
```

**Option 2: Explicitly call `save(...)`**

```java
public void updateUserStatus(Long id) {
    User user = userRepository.findById(id).orElseThrow();
    user.setStatus("ACTIVE");
    userRepository.save(user); // forces update without needing @Transactional
}
```

---

### Enterprise best practice

- For **service-layer methods**, prefer `@Transactional`. It keeps your code clean and leverages JPA’s dirty checking.
- Use `save(...)` explicitly when you want fine-grained control or when working outside a transactional boundary.

---

Would you like me to draw a **diagram of the persistence context lifecycle** (Managed → Detached → Dirty Checking → Flush) so you can visualize why the update fails without `@Transactional`? That tends to make this concept click.