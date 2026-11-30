---
notion_page_id: 3f5db6aa-17a8-81b5-ad73-da32039e3935
---
Perfect choice 👍  
**Next 2 = `Optional.orElse()` vs `Optional.orElseGet()`**  
This is a **classic hidden performance + correctness trap** in Spring Data JPA code.

I’ll explain **what they do, why they are different, when things break, and the correct rule to follow** — with **real repository + service examples**.

---

# 🔥 The Core Difference (One Line)

> **`orElse()` is EAGER** → executes immediately  
> **`orElseGet()` is LAZY** → executes only if value is absent

That one sentence explains **90% of bugs** here.

---

# 1️⃣ Setup: Repository Method

## 📄 `UserRepository.java`

```java
Optional<User> findByEmail(String email);
```

---

# 2️⃣ `orElse()` — EAGER Execution (⚠️ Dangerous)

## 📄 `UserService.java`

```java
public User getUser(String email) {
    return userRepository.findByEmail(email)
        .orElse(createDefaultUser());
}
```

---

## 🔍 What Actually Happens

```mermaid
flowchart TD
    A[Call orElse]
    B[Execute createDefaultUser]
    C[Check Optional value]
    D[Return Optional value OR default]

    A --> B --> C --> D
```

### 🚨 Key Problem

`createDefaultUser()` **ALWAYS executes**, even when:

- User **exists**
    
- Optional is **not empty**
    

---

## ❌ Why This Is Bad in JPA

### Example default method

```java
private User createDefaultUser() {
    return userRepository.save(new User("default@email.com"));
}
```

💥 **Side effects happen even when not needed**  
💥 Extra DB INSERT  
💥 Extra DB call  
💥 Unexpected data

---

# 3️⃣ `orElseGet()` — LAZY Execution (✅ Correct)

## 📄 `UserService.java`

```java
public User getUser(String email) {
    return userRepository.findByEmail(email)
        .orElseGet(this::createDefaultUser);
}
```

---

## 🔍 What Happens Now

```mermaid
flowchart TD
    A[Call orElseGet]
    B[Check Optional value]
    C{Value present?}
    D[Return value]
    E[Execute supplier]
    F[Return default]

    A --> B --> C
    C -->|Yes| D
    C -->|No| E --> F
```

✔ Default logic runs **only when Optional is empty**  
✔ No unnecessary DB calls  
✔ No side effects

---

# 4️⃣ Real Spring Data JPA Example (Critical)

## ❌ BAD (Very Common Bug)

```java
public User loadUser(String email) {
    return userRepository.findByEmail(email)
        .orElse(userRepository.save(new User(email)));
}
```

### Even if user EXISTS:

- `save()` executes
    
- Duplicate insert
    
- Constraint violation 💥
    

---

## ✅ CORRECT

```java
public User loadUser(String email) {
    return userRepository.findByEmail(email)
        .orElseGet(() -> userRepository.save(new User(email)));
}
```

---

# 5️⃣ `orElseThrow()` — Best for “Must Exist”

## 📄 `UserService.java`

```java
public User getRequiredUser(String email) {
    return userRepository.findByEmail(email)
        .orElseThrow(() -> new RuntimeException("User not found"));
}
```

### Behavior

- No side effects
    
- Clear intent
    
- Best for **read-only validation**
    

---

# 6️⃣ Performance Comparison (Important)

|Method|Execution|DB Impact|
|---|---|---|
|`orElse()`|Always|❌ Possibly heavy|
|`orElseGet()`|Only if empty|✅ Safe|
|`orElseThrow()`|Only if empty|✅ Safe|

📌 **Rule**

> If the default involves DB / API / IO → NEVER use `orElse()`

---

# 7️⃣ When Is `orElse()` Actually OK?

### Safe usage:

```java
optional.orElse("UNKNOWN");
optional.orElse(Collections.emptyList());
optional.orElse(0);
```

✔ No side effects  
✔ No DB  
✔ No computation

---

# 🧠 Mental Model (Memorize This)

```text
orElse     → value already computed
orElseGet  → value computed only if needed
orElseThrow→ fail fast
```

---

# 🎯 Interview-Ready Answer (Perfect)

> `Optional.orElse()` eagerly evaluates its argument, even when the Optional contains a value, which can cause unnecessary computation or database calls. `orElseGet()` is lazy and executes its supplier only when the Optional is empty, making it the correct choice for defaults involving expensive operations.

---

# 📌 Common & Tricky Interview Questions

### ❓ Why is `orElse()` dangerous in Spring Data JPA?

➡️ It can trigger unnecessary DB writes or reads.

### ❓ Which is preferred for repository results?

➡️ `orElseGet()` or `orElseThrow()`

### ❓ Does `orElseThrow()` execute eagerly?

➡️ ❌ No — only when Optional is empty.

### ❓ Can `orElse()` cause duplicate inserts?

➡️ ✅ Yes (very common bug).

---

## 🚀 What’s Next?

You’re now into **senior-level Spring JPA reasoning**.  
Perfect next topics:

3️⃣ **Optimistic locking (`@Version`) and concurrency issues**  
4️⃣ **Rollback rules (`rollbackFor`, `noRollbackFor`)**  
5️⃣ **Read-only transactions and performance**

Say **`next + number`** 🔥