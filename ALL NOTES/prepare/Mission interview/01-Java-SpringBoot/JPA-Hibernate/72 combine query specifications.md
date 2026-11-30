---
notion_page_id: 3f5db6aa-17a8-81d5-9a4f-f537474855fb
---
Excellent 🔥 — **combining query Specifications** is _exactly_ where Spring Data JPA becomes **enterprise-grade**.

I’ll explain this **slowly, step-by-step**, with **real file names**, and show **how AND / OR combinations work in practice**.

We’re talking about **Spring Data JPA Specifications** (which internally use **Criteria API**).

---

# 🧩 What are Specifications (1-line definition)

> A **Specification** is a reusable, composable, type-safe query condition.

Think of it as:

```text
WHERE clause as Java code
```

---

# 📁 Project Structure (Relevant Files)

```text
com.example.demo
 ├── entity
 │    └── User.java
 │
 ├── repository
 │    └── UserRepository.java
 │
 ├── specification
 │    └── UserSpecifications.java
 │
 └── service
      └── UserService.java
```

---

# 🧩 1️⃣ Repository Setup (VERY IMPORTANT)

## 📄 `UserRepository.java`

To use Specifications, your repository **MUST extend `JpaSpecificationExecutor`**.

```java
// UserRepository.java
package com.example.demo.repository;

import com.example.demo.entity.User;
import org.springframework.data.jpa.repository.*;
import org.springframework.stereotype.Repository;

@Repository
public interface UserRepository
        extends JpaRepository<User, Long>,
                JpaSpecificationExecutor<User> {
}
```

⚠️ Without `JpaSpecificationExecutor`, Specifications **won’t work**.

---

# 🧩 2️⃣ Specification Class (WHERE Logic Lives Here)

## 📄 `UserSpecifications.java`

This is where **each filter is written once and reused forever**.

```java
// UserSpecifications.java
package com.example.demo.specification;

import com.example.demo.entity.User;
import org.springframework.data.jpa.domain.Specification;

public class UserSpecifications {

    public static Specification<User> hasStatus(String status) {
        return (root, query, cb) ->
            status == null ? null : cb.equal(root.get("status"), status);
    }

    public static Specification<User> ageGreaterThan(Integer age) {
        return (root, query, cb) ->
            age == null ? null : cb.greaterThan(root.get("age"), age);
    }

    public static Specification<User> nameContains(String name) {
        return (root, query, cb) ->
            name == null ? null :
            cb.like(root.get("name"), "%" + name + "%");
    }
}
```

### 🔑 Important rule

Returning `null` means:

```text
"Ignore this condition"
```

This is how **dynamic queries** work.

---

# 🧩 3️⃣ Combine Specifications (AND / OR)

## 📄 `UserService.java`

### ✅ AND combination

```java
// UserService.java
package com.example.demo.service;

import com.example.demo.entity.User;
import com.example.demo.repository.UserRepository;
import com.example.demo.specification.UserSpecifications;

import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class UserService {

    private final UserRepository userRepository;

    public UserService(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    public List<User> findUsers(String status, Integer age, String name) {

        Specification<User> spec =
            Specification
                .where(UserSpecifications.hasStatus(status))
                .and(UserSpecifications.ageGreaterThan(age))
                .and(UserSpecifications.nameContains(name));

        return userRepository.findAll(spec);
    }
}
```

### Generated SQL (conceptually)

```sql
WHERE status = ?
  AND age > ?
  AND name LIKE ?
```

---

# 🧩 4️⃣ OR Combination (VERY IMPORTANT)

### Requirement

👉 Users who are **ACTIVE OR age > 40**

```java
Specification<User> spec =
    Specification
        .where(UserSpecifications.hasStatus("ACTIVE"))
        .or(UserSpecifications.ageGreaterThan(40));
```

### Meaning

```text
(status = 'ACTIVE') OR (age > 40)
```

---

# 🧩 5️⃣ Mixing AND + OR (INTERVIEW FAVORITE)

### Requirement

👉 (ACTIVE AND age > 30) OR name contains "ann"

```java
Specification<User> spec =
    Specification
        .where(
            UserSpecifications.hasStatus("ACTIVE")
                .and(UserSpecifications.ageGreaterThan(30))
        )
        .or(UserSpecifications.nameContains("ann"));
```

### Logical grouping

```text
(status = 'ACTIVE' AND age > 30)
OR
(name LIKE '%ann%')
```

👉 **Parentheses matter** — interviewers check this.

---

# 🧩 6️⃣ Pagination + Specifications (REAL WORLD)

```java
Page<User> page =
    userRepository.findAll(
        spec,
        PageRequest.of(0, 10)
    );
```

✔ Dynamic filters  
✔ Pagination  
✔ Clean architecture

---

# 🧩 7️⃣ Sorting + Specifications

```java
List<User> users =
    userRepository.findAll(
        spec,
        Sort.by("createdAt").descending()
    );
```

---

# 🧠 Mental Model (Lock This In)

```text
Specification = reusable WHERE clause
AND / OR      = composition
Repository    = execution
Service       = orchestration
```

---

# 🎯 Interview-Ready Answer

> Spring Data JPA Specifications allow building dynamic, type-safe queries by composing reusable conditions using the Criteria API. Specifications can be combined using `and()` and `or()` to form complex queries, and are commonly used when filters are optional or dynamic.

---

# 📌 Common & Tricky Interview Questions

### ❓ Why return `null` in a Specification?

➡️ To ignore that condition dynamically.

---

### ❓ Where should Specifications be written?

➡️ In a separate specification class, not in repositories.

---

### ❓ Specifications vs JPQL — when to use?

➡️ Specifications for **dynamic queries**, JPQL for **static queries**.

---

### ❓ Do Specifications solve N+1 problem?

➡️ ❌ No — use fetch joins or entity graphs.

---

### ❓ Are Specifications type-safe?

➡️ ✅ Yes (Criteria API based).

---

## 🚀 What’s the Best Next Topic?

You are now **deep into Spring Data JPA**.  
Perfect next steps:

1️⃣ **Specifications + JOINs (multi-entity filters)**  
2️⃣ **EntityGraph vs Fetch Join**  
3️⃣ **@Transactional propagation & isolation (real cases)**

Say **“next + number”** and we go deeper 🔥