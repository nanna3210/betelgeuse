---
notion_page_id: 3f5db6aa-17a8-8172-ae6c-dbaa8d1bd77d
---
✅ **Great! Let’s do it step by step: Using `@Profile` annotation to configure different database connections — H2 for TEST/DEV and MySQL for PROD.**

---

# ✅ **1. Project Setup**

### **Dependencies (`pom.xml`)**

```xml
<dependencies>
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-data-jpa</artifactId>
    </dependency>

    <!-- ✅ H2 (For test/dev) -->
    <dependency>
        <groupId>com.h2database</groupId>
        <artifactId>h2</artifactId>
        <scope>runtime</scope>
    </dependency>

    <!-- ✅ MySQL (For prod) -->
    <dependency>
        <groupId>mysql</groupId>
        <artifactId>mysql-connector-java</artifactId>
        <scope>runtime</scope>
    </dependency>
</dependencies>
```

---

# ✅ **2. Profile-Specific `application.yml`**

Create **two profile-specific files**:

### **`application-dev.yml`**

```yaml
spring:
  datasource:
    url: jdbc:h2:mem:testdb
    driver-class-name: org.h2.Driver
    username: sa
    password:
  jpa:
    hibernate:
      ddl-auto: update
    show-sql: true
  profiles:
    active: dev
```

---

### **`application-prod.yml`**

```yaml
spring:
  datasource:
    url: jdbc:mysql://localhost:3306/mydb
    driver-class-name: com.mysql.cj.jdbc.Driver
    username: root
    password: root
  jpa:
    hibernate:
      ddl-auto: update
    show-sql: false
```

---

# ✅ **3. Database Configuration Using `@Profile`**

Although the above `application.yml` is enough for Spring Boot autoconfiguration, let’s explicitly create **beans** to understand **`@Profile`**.

### **`DataSourceConfig.java`**

```java
package com.example.demo.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Profile;
import org.springframework.jdbc.datasource.DriverManagerDataSource;

import javax.sql.DataSource;

@Configuration
public class DataSourceConfig {

    @Bean
    @Profile("dev")
    public DataSource h2DataSource() {
        System.out.println("✅ H2 DataSource Loaded (DEV)");
        DriverManagerDataSource dataSource = new DriverManagerDataSource();
        dataSource.setDriverClassName("org.h2.Driver");
        dataSource.setUrl("jdbc:h2:mem:testdb");
        dataSource.setUsername("sa");
        dataSource.setPassword("");
        return dataSource;
    }

    @Bean
    @Profile("prod")
    public DataSource mysqlDataSource() {
        System.out.println("✅ MySQL DataSource Loaded (PROD)");
        DriverManagerDataSource dataSource = new DriverManagerDataSource();
        dataSource.setDriverClassName("com.mysql.cj.jdbc.Driver");
        dataSource.setUrl("jdbc:mysql://localhost:3306/mydb");
        dataSource.setUsername("root");
        dataSource.setPassword("root");
        return dataSource;
    }
}
```

---

# ✅ **4. Sample Repository & Entity**

### **`User.java`**

```java
package com.example.demo.entity;

import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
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

---

### **`UserRepository.java`**

```java
package com.example.demo.repository;

import com.example.demo.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;

public interface UserRepository extends JpaRepository<User, Long> {
}
```

---

# ✅ **5. Controller to Test**

### **`UserController.java`**

```java
package com.example.demo.controller;

import com.example.demo.entity.User;
import com.example.demo.repository.UserRepository;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/users")
public class UserController {

    private final UserRepository userRepository;

    public UserController(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    @PostMapping
    public User addUser(@RequestBody User user) {
        return userRepository.save(user);
    }

    @GetMapping
    public List<User> getUsers() {
        return userRepository.findAll();
    }
}
```

---

# ✅ **6. Running with Profiles**

### **(A) Run in DEV (H2)**

Set:

```properties
spring.profiles.active=dev
```

or run:

```bash
mvn spring-boot:run -Dspring-boot.run.profiles=dev
```

**Expected Output:**

```
✅ H2 DataSource Loaded (DEV)
```

You can open **H2 console** at `http://localhost:8080/h2-console`.

---

### **(B) Run in PROD (MySQL)**

Run:

```bash
mvn spring-boot:run -Dspring-boot.run.profiles=prod
```

**Expected Output:**

```
✅ MySQL DataSource Loaded (PROD)
```

---

# ✅ **7. Test APIs**

1. **Add User**
    

```bash
curl -X POST http://localhost:8080/users \
-H "Content-Type: application/json" \
-d '{"name":"John"}'
```

2. **Get Users**
    

```bash
curl http://localhost:8080/users
```

---

✅ **This is a complete working example of `@Profile` for different databases.**

---

🔥 **Do you want me to now move to the next profiling method? (Profile-Specific Properties without @Profile annotation)**  
Or should I first **draw a diagram explaining how Spring Boot decides which bean to load based on @Profile**?