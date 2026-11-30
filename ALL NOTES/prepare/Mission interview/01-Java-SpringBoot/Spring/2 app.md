---
notion_page_id: 3f5db6aa-17a8-81c4-8ea4-c92a001a2dcf
---
✅ **Great question!**  
If you have **two different Spring Boot applications** sharing a **common code base**, but you want **some beans to be created only for one application and not for the other**, you can achieve this in several ways.

---

# ✅ **1. Use `@Profile` (Recommended)**

### **Approach**

- Assign different **Spring profiles** for each application (`app1`, `app2`).
    
- Annotate beans with `@Profile`.
    

---

### **Example**

#### ✅ **Bean only for App1**

```java
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Service;

@Service
@Profile("app1")
public class App1SpecificService {
    public String serve() {
        return "✅ Running in App1";
    }
}
```

#### ✅ **Bean only for App2**

```java
@Service
@Profile("app2")
public class App2SpecificService {
    public String serve() {
        return "✅ Running in App2";
    }
}
```

#### ✅ **Run with correct profile**

- **For App1:**
    

```bash
java -jar app.jar --spring.profiles.active=app1
```

- **For App2:**
    

```bash
java -jar app.jar --spring.profiles.active=app2
```

✔ This way, beans for the other profile won’t even be created.

---

# ✅ **2. Use `@ConditionalOnProperty` (Feature-Flag Style)**

Instead of profiles, you can use a **property toggle**.

---

### **Example**

```java
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Service;

@Service
@ConditionalOnProperty(name = "app.name", havingValue = "app1")
public class App1SpecificService {
    public String serve() {
        return "✅ App1 Only Bean";
    }
}
```

### ✅ **application.yml for App1**

```yaml
app:
  name: app1
```

### ✅ **application.yml for App2**

```yaml
app:
  name: app2
```

✔ When running with `app.name=app2`, this bean won’t load.

---

# ✅ **3. Use Separate `@Configuration` Classes with Conditions**

If there are **multiple beans** for each app, group them into separate config classes:

```java
@Configuration
@Profile("app1")
public class App1Config {
    @Bean
    public Service1 service1() {
        return new Service1();
    }
}

@Configuration
@Profile("app2")
public class App2Config {
    @Bean
    public Service2 service2() {
        return new Service2();
    }
}
```

---

# ✅ **4. Use Separate Main Classes (If Two Different Executables)**

If you have **two separate Spring Boot main classes**, you can **exclude certain packages**.

---

### **App1 main class**

```java
@SpringBootApplication(scanBasePackages = {"com.common", "com.app1"})
public class App1Application {
    public static void main(String[] args) {
        SpringApplication.run(App1Application.class, args);
    }
}
```

### **App2 main class**

```java
@SpringBootApplication(scanBasePackages = {"com.common", "com.app2"})
public class App2Application {
    public static void main(String[] args) {
        SpringApplication.run(App2Application.class, args);
    }
}
```

✔ Beans in `com.app2` won’t load in App1 and vice versa.

---

# ✅ **5. Conditional Beans Programmatically**

For advanced cases, you can use **`@Conditional`** with your own custom condition.

```java
@Service
@Conditional(App1Condition.class)
public class App1SpecificService { ... }
```

Where `App1Condition` checks some environment variable or system property.

---

# ✅ **Which Is Best?**

|Approach|When to Use|
|---|---|
|**`@Profile`**|✅ Easiest and recommended if you can run each app with a different profile.|
|**`@ConditionalOnProperty`**|✅ Good when toggling beans with a property in a shared environment.|
|**`scanBasePackages`**|✅ Best if you have separate main classes and physically separate packages.|
|**`@Conditional`**|✅ Advanced, when conditions are complex.|

---

🔥 **Do you want me to now build a **real working example** with TWO Spring Boot applications (`App1` → H2, `App2` → MySQL) from the same code base using `@Profile`?** Or should I show you **how to achieve it with scanBasePackages (no profiles)?** Which one?