---
notion_page_id: 3f5db6aa-17a8-81b5-b2e1-fbe107635877
---
✅ **Now let’s see how to use `@ActiveProfiles` for testing in Spring Boot.**

The **goal**:

- Use **H2 (in-memory DB)** when running tests (`test` profile).
    
- Use **MySQL** for `prod` or normal runtime.
    

This is very common in real projects where you don’t want to hit the real DB during tests.

---

# ✅ **1. Add Profile-Specific Properties**

We already have `application-prod.yml` for MySQL.  
Now we add **`application-test.yml`**.

---

### **`application-test.yml` (H2 for Testing)**

```yaml
spring:
  datasource:
    url: jdbc:h2:mem:testdb
    driver-class-name: org.h2.Driver
    username: sa
    password:
  jpa:
    hibernate:
      ddl-auto: create-drop
    show-sql: true

app:
  message: "✅ Running in TEST profile with H2"
```

---

# ✅ **2. Sample Entity & Repository**

_(Same as before)_

### **`User.java`**

```java
package com.example.demo.entity;

import jakarta.persistence.*;
import lombok.Data;

@Entity
@Data
public class User {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    private String name;
}
```

### **`UserRepository.java`**

```java
package com.example.demo.repository;

import com.example.demo.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;

public interface UserRepository extends JpaRepository<User, Long> {
}
```

---

# ✅ **3. Writing a Test Class with `@ActiveProfiles`**

### **`UserRepositoryTest.java`**

```java
package com.example.demo;

import com.example.demo.entity.User;
import com.example.demo.repository.UserRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;

import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
@ActiveProfiles("test") // ✅ Forces the test profile (uses H2)
public class UserRepositoryTest {

    @Autowired
    private UserRepository userRepository;

    @Test
    void testUserSaveAndFind() {
        // Save user in H2
        User user = new User();
        user.setName("John");
        userRepository.save(user);

        // Fetch users
        List<User> users = userRepository.findAll();
        assertThat(users).hasSize(1);
        assertThat(users.get(0).getName()).isEqualTo("John");

        System.out.println("✅ Test running in TEST profile with H2!");
    }
}
```

---

# ✅ **4. Running the Test**

Run:

```bash
mvn test
```

✅ **Expected Output:**

```
✅ Running in TEST profile with H2
✅ Test running in TEST profile with H2!
```

✔ No need to connect to MySQL.  
✔ Uses an in-memory H2 DB and is dropped after test execution.

---

# ✅ **5. Key Points About `@ActiveProfiles`**

✔ Forces a **specific Spring profile** only for that test class (ignores `spring.profiles.active` in `application.yml`).  
✔ You can use multiple profiles:

```java
@ActiveProfiles({"test", "featureX"})
```

✔ If omitted, Spring Boot uses whatever is set as `spring.profiles.active` by default.

---

🔥 **Next Step?**

Should we now move to **Maven Profiles (build-time, creating separate dev/prod/test JARs)?** Or should I **summarize all profiling methods in one diagram for interviews?**