---
notion_page_id: 3f5db6aa-17a8-815e-aa38-c9ea458a2eb5
---
✅ **Now let’s implement profiling using **Maven Profiles** (Build-Time Profiling)**.  
This approach is used when you want to **build different artifacts (JARs or WARs) for dev, test, or prod environments**.

---

# ✅ **1. Why Maven Profiles?**

✔ Include/exclude dependencies based on environment.  
✔ Build **different configuration files** or pass **different Spring profiles** at build time.  
✔ Useful for CI/CD pipelines where you build a separate artifact for each environment.

---

# ✅ **2. Example Setup – Same Goal**

We’ll create two profiles:  
✅ **`dev` → H2 DB**  
✅ **`prod` → MySQL DB**

---

## ✅ **3. POM.XML Setup**

### **`pom.xml`**

```xml
<project>
    <modelVersion>4.0.0</modelVersion>
    <groupId>com.example</groupId>
    <artifactId>spring-boot-profiles-demo</artifactId>
    <version>1.0.0</version>
    <packaging>jar</packaging>

    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.2.5</version>
    </parent>

    <dependencies>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-data-jpa</artifactId>
        </dependency>
    </dependencies>

    <profiles>
        <!-- ✅ DEV Profile -->
        <profile>
            <id>dev</id>
            <activation>
                <activeByDefault>true</activeByDefault>
            </activation>
            <properties>
                <spring.profiles.active>dev</spring.profiles.active>
            </properties>
            <dependencies>
                <dependency>
                    <groupId>com.h2database</groupId>
                    <artifactId>h2</artifactId>
                    <scope>runtime</scope>
                </dependency>
            </dependencies>
        </profile>

        <!-- ✅ PROD Profile -->
        <profile>
            <id>prod</id>
            <properties>
                <spring.profiles.active>prod</spring.profiles.active>
            </properties>
            <dependencies>
                <dependency>
                    <groupId>mysql</groupId>
                    <artifactId>mysql-connector-java</artifactId>
                    <scope>runtime</scope>
                </dependency>
            </dependencies>
        </profile>
    </profiles>
</project>
```

---

# ✅ **4. Profile-Specific Property Files**

Already existing:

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

app:
  message: "✅ Running in DEV (H2)"
```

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

app:
  message: "✅ Running in PROD (MySQL)"
```

---

# ✅ **5. Controller to Verify Active Profile**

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
    public String getProfile() {
        return message;
    }
}
```

---

# ✅ **6. Building & Running with Maven Profiles**

### **(A) Build DEV JAR (Default)**

```bash
mvn clean package
```

Runs with **H2** because `dev` is `activeByDefault`.

Run the jar:

```bash
java -jar target/spring-boot-profiles-demo-1.0.0.jar
```

Check:

```bash
curl http://localhost:8080/profile
✅ Running in DEV (H2)
```

---

### **(B) Build PROD JAR**

```bash
mvn clean package -Pprod
```

Now the JAR includes MySQL dependency and sets `spring.profiles.active=prod`.

Run:

```bash
java -jar target/spring-boot-profiles-demo-1.0.0.jar
```

Check:

```bash
curl http://localhost:8080/profile
✅ Running in PROD (MySQL)
```

---

# ✅ **7. Key Takeaways**

✔ Maven profile **decides which dependencies & properties are packaged** in the final JAR.  
✔ You can also use Gradle in the same way with `bootRun { systemProperty "spring.profiles.active", "prod" }`.  
✔ This approach is **build-time**, unlike `@Profile` or `application.yml`, which are **runtime**.

---

🔥 **Next Step?**

✅ **Do you want me to now:**  
(A) **Summarize all profiling methods (Annotation, YML, Programmatic, Maven) in one DIAGRAM for interviews?**  
(B) Or move to **`@ConditionalOnProperty` profiling (feature toggles)?**  
(C) Or show **Resilience4j throttling with dev vs prod profile different limits?**

Which one?