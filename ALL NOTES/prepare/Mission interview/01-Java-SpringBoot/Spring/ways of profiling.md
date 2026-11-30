---
notion_page_id: 3f5db6aa-17a8-8105-8649-d8d57984593d
---
✅ **Profiling in Spring Boot – Complete Explanation**

**Profiling** in Spring Boot means **running your application with different configurations depending on the environment (dev, test, prod, staging, etc.)**.  
Spring Boot provides multiple ways to handle profiles.

---

# ✅ **1. Using `@Profile` Annotation (Code Level Profiling)**

You can define beans that should load only in specific profiles.

### **Example:**

```java
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Service;

public interface PaymentService {
    String pay();
}

@Service
@Profile("dev")
class DevPaymentService implements PaymentService {
    public String pay() {
        return "✅ Dev Payment Service (mocked)";
    }
}

@Service
@Profile("prod")
class ProdPaymentService implements PaymentService {
    public String pay() {
        return "✅ Real Payment Service (live transaction)";
    }
}
```

### ✅ **Activating Profile**

1. **application.properties:**
    

```properties
spring.profiles.active=dev
```

2. **Command line:**
    

```bash
java -jar app.jar --spring.profiles.active=prod
```

3. **Environment Variable:**
    

```bash
export SPRING_PROFILES_ACTIVE=prod
```

---

# ✅ **2. Profile-Specific Properties Files**

You can maintain separate property files for each profile:

- **`application-dev.yml`**
    
- **`application-prod.yml`**
    
- **`application-test.yml`**
    

Example:

```yaml
# application-dev.yml
server:
  port: 8081
custom:
  message: "Running in DEV"

# application-prod.yml
server:
  port: 8080
custom:
  message: "Running in PROD"
```

Spring Boot automatically picks the file based on:

```properties
spring.profiles.active=dev
```

---

# ✅ **3. Programmatic Profile Activation**

You can programmatically set the active profile.

### **Example:**

```java
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class MyApp {
    public static void main(String[] args) {
        SpringApplication app = new SpringApplication(MyApp.class);
        app.setAdditionalProfiles("prod");  // Activates prod profile programmatically
        app.run(args);
    }
}
```

---

# ✅ **4. `@ActiveProfiles` for Testing**

When writing **JUnit tests**, you can activate a profile for test cases.

### **Example:**

```java
@SpringBootTest
@ActiveProfiles("test")
public class PaymentServiceTest {
    // Will load beans from @Profile("test") or application-test.yml
}
```

---

# ✅ **5. Using Maven/Gradle Profiles (Build-Time Profiling)**

You can also use **Maven profiles** to include/exclude dependencies or pass active profiles.

**Example (`pom.xml`):**

```xml
<profiles>
    <profile>
        <id>dev</id>
        <properties>
            <spring.profiles.active>dev</spring.profiles.active>
        </properties>
    </profile>
    <profile>
        <id>prod</id>
        <properties>
            <spring.profiles.active>prod</spring.profiles.active>
        </properties>
    </profile>
</profiles>
```

Run:

```bash
mvn clean install -Pprod
```

---

# ✅ **6. Conditional Beans Without `@Profile`**

Instead of `@Profile`, you can use **`@ConditionalOnProperty`**:

```java
@Service
@ConditionalOnProperty(name = "payment.mode", havingValue = "mock")
class MockPaymentService implements PaymentService { ... }

@Service
@ConditionalOnProperty(name = "payment.mode", havingValue = "real")
class RealPaymentService implements PaymentService { ... }
```

And in `application.properties`:

```properties
payment.mode=mock
```

---

# ✅ **7. Combining Multiple Profiles**

You can activate multiple profiles at once:

```properties
spring.profiles.active=dev,featureX
```

Then you can have beans annotated as:

```java
@Profile({"dev", "featureX"})
```

---

# ✅ **Summary Table**

|Method|Usage|When to Use|
|---|---|---|
|**`@Profile` Annotation**|Bean-level activation|Different bean implementations for different environments|
|**Profile-Specific Properties (`application-dev.yml`)**|Config-level changes|Different DB URLs, ports, etc.|
|**Programmatic Activation**|`SpringApplication.setAdditionalProfiles()`|Dynamically switch based on runtime conditions|
|**`@ActiveProfiles`**|Testing|Unit/Integration tests with specific profiles|
|**Maven Profiles**|Build-time|Include/exclude dependencies or set profile at build time|
|**`@ConditionalOnProperty`**|Property-based beans|Feature toggles without separate profiles|

---

🔥 **Do you want me to:**  
✅ **(A)** Show a **real-time industry example combining all these profiling methods (like dev uses H2 DB, prod uses MySQL)?**  
✅ **(B)** Or a **diagram explaining profile resolution in Spring Boot for interviews?**  
Which one should I do?