---
notion_page_id: 3f5db6aa-17a8-8172-b006-c2e6f5c155bb
---
Perfect — let’s build a **small working demo** that uses **different values from different Spring profiles**.  
We’ll use **Spring Boot** and switch DB + custom properties.

---

# 📁 Project Structure

```
src/main/resources/
 ├── application.properties
 ├── application-local.properties
 ├── application-test.properties

src/main/java/com/example/demo/
 ├── DemoApplication.java
 ├── config/AppConfig.java
 ├── controller/InfoController.java
```

---

# 1️⃣ application.properties (Common Defaults)

```properties
app.name=Book Service
app.currency=INR
```

These apply to ALL profiles unless overridden.

---

# 2️⃣ application-local.properties (MySQL)

```properties
spring.datasource.url=jdbc:mysql://localhost:3306/bookdb
spring.datasource.username=root
spring.datasource.password=nanna32100

app.currency=INR
app.environment=LOCAL
```

---

# 3️⃣ application-test.properties (H2)

```properties
spring.datasource.url=jdbc:h2:mem:testdb
spring.datasource.driver-class-name=org.h2.Driver

app.currency=USD
app.environment=TEST
```

---

# 4️⃣ Main Application

```java
package com.example.demo;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class DemoApplication {
    public static void main(String[] args) {
        SpringApplication.run(DemoApplication.class, args);
    }
}
```

---

# 5️⃣ Config Class to Read Properties

Using `@ConfigurationProperties` (best practice)

```java
package com.example.demo.config;

import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.stereotype.Component;

@Component
@ConfigurationProperties(prefix = "app")
public class AppConfig {

    private String name;
    private String currency;
    private String environment;

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getCurrency() { return currency; }
    public void setCurrency(String currency) { this.currency = currency; }

    public String getEnvironment() { return environment; }
    public void setEnvironment(String environment) { this.environment = environment; }
}
```

---

# 6️⃣ Controller to Show Active Values

```java
package com.example.demo.controller;

import com.example.demo.config.AppConfig;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import javax.sql.DataSource;

@RestController
public class InfoController {

    @Autowired
    private AppConfig appConfig;

    @Autowired
    private DataSource dataSource;

    @GetMapping("/info")
    public String getInfo() {
        return "App Name: " + appConfig.getName() +
                ", Currency: " + appConfig.getCurrency() +
                ", Environment: " + appConfig.getEnvironment() +
                ", DB URL: " + getDbUrl();
    }

    private String getDbUrl() {
        try {
            return dataSource.getConnection().getMetaData().getURL();
        } catch (Exception e) {
            return "Cannot determine DB URL";
        }
    }
}
```

---

# ▶ Running With Different Profiles

## 🖥 Run with LOCAL (MySQL)

```bash
-Dspring.profiles.active=local
```

**Output at** `http://localhost:8080/info`

```
App Name: Book Service
Currency: INR
Environment: LOCAL
DB URL: jdbc:mysql://localhost:3306/bookdb
```

---

## 🧪 Run with TEST (H2)

```bash
-Dspring.profiles.active=test
```

Output:

```
App Name: Book Service
Currency: USD
Environment: TEST
DB URL: jdbc:h2:mem:testdb
```

---

# 🧠 What Just Happened

|Profile|DB Used|Currency|Environment|
|---|---|---|---|
|local|MySQL|INR|LOCAL|
|test|H2|USD|TEST|

Spring automatically switched values based on the active profile 🎯

---

# 🎯 Interview One-Liner

> “We use Spring profiles with `application-{profile}.properties` files to switch environment-specific values like database URLs, credentials, and feature flags without changing code.”

---

Want next?

👉 Same demo but using **YAML instead of properties**  
👉 How profiles work in **Docker/Kubernetes deployments**