---
notion_page_id: 3f5db6aa-17a8-81b6-a4f9-d60b5fc0cee0
---
Perfect 👍 — that’s a **very real-world expectation**, and interviewers + teammates love this clarity.

Below I’ll **rewrite the complex Spring Data JPA examples**, but this time I’ll **explicitly mention the file name** for **every piece of code**, exactly how it exists in a real project.

We’ll follow a **standard Spring Boot structure**.

---

# 📁 Project Structure (Context)

```text
com.example.demo
 ├── entity
 │    ├── User.java
 │    └── Role.java
 │
 ├── repository
 │    └── UserRepository.java
 │
 ├── service
 │    └── UserService.java
 │
 └── dto
      ├── UserSummary.java
      └── MonthlyUserStats.java
```

---

# 🧩 ENTITY FILES

## 📄 `User.java`

```java
package com.example.demo.entity;

import jakarta.persistence.*;
import java.time.LocalDate;

@Entity
public class User {

    @Id
    @GeneratedValue
    private Long id;

    private String name;
    private String email;
    private String status;
    private Integer age;
    private LocalDate createdAt;

    @ManyToOne
    private Role role;
}
```

---

## 📄 `Role.java`

```java
package com.example.demo.entity;

import jakarta.persistence.Entity;
import jakarta.persistence.Id;

@Entity
public class Role {

    @Id
    private Long id;

    private String roleName;
}
```

---

# 🧩 REPOSITORY FILE (MAIN FOCUS)

## 📄 `UserRepository.java`

```java
package com.example.demo.repository;

import com.example.demo.entity.User;
import com.example.demo.dto.UserSummary;
import com.example.demo.dto.MonthlyUserStats;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.List;

@Repository
public interface UserRepository extends JpaRepository<User, Long> {
```

---

### 🔥 1️⃣ Complex Derived Query

👉 **Active users older than given age, sorted by creation date**

```java
// UserRepository.java
List<User> findByStatusAndAgeGreaterThanOrderByCreatedAtDesc(
    String status,
    Integer age
);
```

---

### 🔥 2️⃣ OR + AND Logic (Operator Precedence)

```java
// UserRepository.java
List<User> findByRole_RoleNameOrStatusAndAgeGreaterThan(
    String roleName,
    String status,
    Integer age
);
```

⚠ Parsed as:

```text
(role = ?) OR (status = ? AND age > ?)
```

---

### 🔥 3️⃣ JPQL with JOIN

```java
// UserRepository.java
@Query("""
   SELECT u
   FROM User u
   JOIN u.role r
   WHERE r.roleName = :roleName
""")
List<User> findUsersByRole(@Param("roleName") String roleName);
```

---

### 🔥 4️⃣ JPQL FETCH JOIN (Solve N+1)

```java
// UserRepository.java
@Query("""
   SELECT u
   FROM User u
   JOIN FETCH u.role
   WHERE u.status = :status
""")
List<User> findActiveUsersWithRoles(@Param("status") String status);
```

---

### 🔥 5️⃣ Pagination + Sorting

```java
// UserRepository.java
@Query("""
   SELECT u
   FROM User u
   WHERE u.status = :status
""")
Page<User> findActiveUsers(
    @Param("status") String status,
    Pageable pageable
);
```

---

### 🔥 6️⃣ DTO Projection (JPQL Constructor Expression)

## 📄 `UserSummary.java`

```java
package com.example.demo.dto;

public record UserSummary(String name, String email) {}
```

```java
// UserRepository.java
@Query("""
   SELECT new com.example.demo.dto.UserSummary(u.name, u.email)
   FROM User u
   WHERE u.status = :status
""")
List<UserSummary> findUserSummaries(@Param("status") String status);
```

---

### 🔥 7️⃣ Native SQL Query (Report)

```java
// UserRepository.java
@Query(
   value = """
      SELECT MONTH(created_at) AS month,
             COUNT(*) AS total
      FROM users
      WHERE YEAR(created_at) = :year
      GROUP BY MONTH(created_at)
   """,
   nativeQuery = true
)
List<Object[]> getMonthlyUserStats(@Param("year") int year);
```

---

### 🔥 8️⃣ Native SQL → Interface Projection (Clean)

## 📄 `MonthlyUserStats.java`

```java
package com.example.demo.dto;

public interface MonthlyUserStats {
    Integer getMonth();
    Long getTotal();
}
```

```java
// UserRepository.java
@Query(
   value = """
      SELECT MONTH(created_at) AS month,
             COUNT(*) AS total
      FROM users
      GROUP BY MONTH(created_at)
   """,
   nativeQuery = true
)
List<MonthlyUserStats> getMonthlyStats();
```

---

### 🔥 9️⃣ Bulk UPDATE Query

```java
// UserRepository.java
@Modifying
@Query("""
   UPDATE User u
   SET u.status = 'INACTIVE'
   WHERE u.createdAt < :date
""")
int deactivateOldUsers(@Param("date") LocalDate date);
```

---

# 🧩 SERVICE LAYER (TRANSACTION HANDLING)

## 📄 `UserService.java`

```java
package com.example.demo.service;

import com.example.demo.repository.UserRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;

@Service
public class UserService {

    private final UserRepository userRepository;

    public UserService(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    @Transactional
    public void deactivateOldUsers() {
        userRepository.deactivateOldUsers(
            LocalDate.now().minusYears(1)
        );
    }
}
```

---

# 🧠 Mental Model (Very Important)

```text
Entity.java        → table mapping
Repository.java    → query definitions
Service.java       → transactions & business logic
DTO / Projection   → optimized reads
```

---

# 🎯 Interview-Ready One-Liner

> In Spring Data JPA, entities are defined in entity classes, queries are declared in repository interfaces, transactions are handled in the service layer, and DTOs or projections are used for optimized read operations.

---

# 📌 Common & Tricky Interview Questions

### ❓ Where should `@Transactional` be placed?

➡️ **Service layer**, not repository.

---

### ❓ Can repositories contain business logic?

➡️ ❌ No — only data access logic.

---

### ❓ Why split DTOs into a separate package?

➡️ Clear separation of concerns and performance optimization.

---

### ❓ Why bulk update must be transactional?

➡️ Because it bypasses persistence context.

---

## 🚀 Next (Recommended)

You’re now at **advanced Spring Data JPA** level.  
Perfect next topics:

1️⃣ **N+1 problem & EntityGraph**  
2️⃣ **Specifications (dynamic queries)**  
3️⃣ **@Transactional propagation & isolation**

Say **“next + number”** and we’ll go deeper 🔥