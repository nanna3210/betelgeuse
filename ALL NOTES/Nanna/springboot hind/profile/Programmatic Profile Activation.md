---
notion_page_id: 3f5db6aa-17a8-8135-9a72-cc9519c33275
---


✅ **Now let’s achieve the same goal (H2 in dev, MySQL in prod) using **Programmatic Profile Activation** in Spring Boot.**

This is useful when you want to dynamically decide which profile to activate based on some runtime logic (like environment variable, system property, or custom condition).

---

# ✅ **1. Keep the Same Profile-Specific YML Files**

We’ll reuse:

- **`application-dev.yml`** → H2 config
    
- **`application-prod.yml`** → MySQL config
    

No changes required.

---

# ✅ **2. Programmatic Activation in `main()`**

You can set the active profile **before** starting the application.

### **`SpringBootProfileDemoApplication.java`**

```java
package com.example.demo;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class SpringBootProfileDemoApplication {
    public static void main(String[] args) {

        SpringApplication app = new SpringApplication(SpringBootProfileDemoApplication.class);

        // ✅ Programmatically decide which profile to activate
        String env = System.getenv("APP_ENV"); // Example: reads from environment variable
        if ("prod".equalsIgnoreCase(env)) {
            app.setAdditionalProfiles("prod");
        } else {
            app.setAdditionalProfiles("dev"); // default
        }

        app.run(args);
    }
}
```

---

# ✅ **3. Running the App**

### **(A) Run in DEV (default)**

If no environment variable is set, the default is `dev`:

```bash
mvn spring-boot:run
```

✅ Output:

```
✅ Running in DEV with H2
```

---

### **(B) Run in PROD**

Set environment variable before running:

#### **Linux / Mac**

```bash
export APP_ENV=prod
mvn spring-boot:run
```

#### **Windows CMD**

```cmd
set APP_ENV=prod
mvn spring-boot:run
```

✅ Output:

```
✅ Running in PROD with MySQL
```

---

# ✅ **4. Alternative: Command-Line Logic**

Instead of env variables, you can inspect arguments:

```java
public static void main(String[] args) {
    SpringApplication app = new SpringApplication(SpringBootProfileDemoApplication.class);

    boolean prodMode = args.length > 0 && "prod".equalsIgnoreCase(args[0]);
    app.setAdditionalProfiles(prodMode ? "prod" : "dev");

    app.run(args);
}
```

Run:

```bash
mvn spring-boot:run -Dspring-boot.run.arguments=prod
```

---

# ✅ **5. Key Points**

✔ **Profiles are resolved BEFORE bean creation.**  
✔ You can combine programmatic activation with properties:

```java
app.setDefaultProperties(Map.of("spring.profiles.active", "dev"));
```

✔ Useful when deploying the **same JAR** across environments (you don’t rebuild for prod/dev).

---

🔥 **Next Step?**  
Should we now move to:

✅ **(A)** **Maven Profiles (build-time activation, different JAR per profile)?**  
✅ **(B)** A **diagram showing all 3 methods (annotation, properties, programmatic) for interviews?**  
✅ **(C)** Or shall I go to **Resilience4j throttling with profiles (dev vs prod different throttle limits)?**

Which one?