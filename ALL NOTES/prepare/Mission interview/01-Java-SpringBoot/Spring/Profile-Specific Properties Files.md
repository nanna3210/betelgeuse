---
notion_page_id: 3f5db6aa-17a8-8151-aaa9-faed1287a9b1
---

✅ **Great! Now let’s achieve the SAME GOAL (H2 in `dev`, MySQL in `prod`) but this time using ONLY **Profile-Specific Properties Files** (NO `@Profile` annotation).**

This is the most **Spring Boot recommended way**.

---

# ✅ **1. Project Setup**

Dependencies remain the same as before:

```xml
<dependencies>
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-data-jpa</artifactId>
    </dependency>

    <dependency>
        <groupId>com.h2database</groupId>
        <artifactId>h2</artifactId>
        <scope>runtime</scope>
    </dependency>

    <dependency>
        <groupId>mysql</groupId>
        <artifactId>mysql-connector-java</artifactId>
        <scope>runtime</scope>
    </dependency>
</dependencies>
```

---

# ✅ **2. Profile-Specific Properties Files**

### **`application-dev.yml` (H2 Database for DEV)**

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
    database-platform: org.hibernate.dialect.H2Dialect

# just for clarity
app:
  message: "✅ Running in DEV with H2"
```

---

### **`application-prod.yml` (MySQL for PROD)**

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
    database-platform: org.hibernate.dialect.MySQLDialect

app:
  message: "✅ Running in PROD with MySQL"
```

---

### **`application.yml` (Default)**

```yaml
spring:
  profiles:
    active: dev # default, can override via command line
```

---

# ✅ **3. No Need for @Profile Beans**

Since Spring Boot auto-configures `DataSource` based on `application-<profile>.yml`, **we don’t need to write `@Profile` or custom `DataSourceConfig`.**

You just keep your repository and entities as usual.

---

# ✅ **4. Sample Controller to Verify**

### **`ProfileController.java`**

```java
package com.example.demo.controller;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class ProfileController {

    @Value("${app.message}")
    private String message;

    @GetMapping("/profile")
    public String getActiveProfile() {
        return message;
    }
}
```

---

# ✅ **5. Running the Application**

### **(A) Run in DEV (Default)**

```bash
mvn spring-boot:run
```

or explicitly:

```bash
mvn spring-boot:run -Dspring-boot.run.profiles=dev
```

✅ Output:

```
✅ Running in DEV with H2
```

Check the endpoint:

```bash
curl http://localhost:8080/profile
```

---

### **(B) Run in PROD**

Override profile at runtime:

```bash
mvn spring-boot:run -Dspring-boot.run.profiles=prod
```

✅ Output:

```
✅ Running in PROD with MySQL
```

---

# ✅ **6. Summary: Profile-Specific Properties**

✔ No extra code — only **`application-<profile>.yml`** files.  
✔ Best for configuration-only changes (DB URLs, ports, secrets).  
✔ Spring Boot **automatically switches beans** based on profile.

---

🔥 **Next Step?**  
Do you want me to now show:

✅ **(A)** **Programmatic Profile Activation** (setting active profile in `main()` dynamically)?  
✅ **(B)** Move to **Maven Profiles (build-time profiles)** for the same goal?  
✅ **(C)** Or show you a **diagram explaining how Spring Boot chooses which profile to load**?

Which one should I do next?