---
notion_page_id: 3f5db6aa-17a8-81ea-804a-db607be5eac1
---
Perfect 👍 Let’s walk through **step by step** how to use a `record` for binding a list of properties in a Spring Boot application, and how to configure everything properly.

---

## 1. Enable `@ConfigurationProperties` scanning

In Spring Boot **3.x**, if your `record` is annotated with `@ConfigurationProperties`, you must also enable scanning.

### Option A: On your main class

```java
@SpringBootApplication
@EnableConfigurationProperties(AppProperties.class)  // Enable specific record
public class MyApp {
    public static void main(String[] args) {
        SpringApplication.run(MyApp.class, args);
    }
}
```

### Option B: Global scanning (recommended for multiple property classes)

```java
@SpringBootApplication
@ConfigurationPropertiesScan  // Automatically picks up @ConfigurationProperties
public class MyApp {
    public static void main(String[] args) {
        SpringApplication.run(MyApp.class, args);
    }
}
```

---

## 2. Define a `record` for list of properties

Example: Suppose you want to define multiple **servers** in your app config.

```java
import org.springframework.boot.context.properties.ConfigurationProperties;

import java.util.List;

@ConfigurationProperties(prefix = "app")
public record AppProperties(
        String name,
        List<Server> servers   // list of nested objects
) {
    public record Server(String host, int port) {}
}
```

- `AppProperties` holds general app configs.
    
- `servers` is a list of `Server` records (nested configuration).
    

---

## 3. Add properties in `application.yml` (preferred)

```yaml
app:
  name: MyApplication
  servers:
    - host: server1.example.com
      port: 8080
    - host: server2.example.com
      port: 9090
```

Or in `application.properties`:

```properties
app.name=MyApplication
app.servers[0].host=server1.example.com
app.servers[0].port=8080
app.servers[1].host=server2.example.com
app.servers[1].port=9090
```

---

## 4. Use the properties in your service

```java
import org.springframework.stereotype.Service;

@Service
public class ServerService {
    private final AppProperties appProperties;

    public ServerService(AppProperties appProperties) {
        this.appProperties = appProperties;
    }

    public void printServers() {
        System.out.println("App Name: " + appProperties.name());
        appProperties.servers().forEach(server ->
            System.out.println(server.host() + ":" + server.port())
        );
    }
}
```

---

## 5. Run & Verify

When you start your Spring Boot app, it will bind `application.yml` (or `.properties`) into the immutable `record`.

Sample console output:

```
App Name: MyApplication
server1.example.com:8080
server2.example.com:9090
```

---

✅ **Summary**

- Annotate your `record` with `@ConfigurationProperties(prefix = "...")`.
    
- Enable with `@EnableConfigurationProperties(...)` or `@ConfigurationPropertiesScan`.
    
- Define list properties in YAML/Properties using indexed arrays or lists.
    
- Inject your record anywhere via constructor injection.
    

---

Do you want me to also show you how to do the **same thing for a simple list of strings** (like supported currencies = [USD, INR, EUR]) instead of nested objects?

Great follow-up 👍

Here’s why **`record` is a great choice** for defining properties in a Spring Boot application:

---

## 🚀 Why `record` is a Great Choice

### 1. **Immutable by Design → Safer Config**

- Properties bound from `application.yml` or `.properties` don’t change at runtime.
    
- `record` fields are `final`, so once the application starts, your config stays stable and thread-safe.
    
- This avoids accidental reassignments like in a normal POJO.
    

---

### 2. **Less Boilerplate → Cleaner Code**

- No need to write getters, setters, `equals`, `hashCode`, `toString`.
    
- `record` generates all of these automatically.
    
- Your config class is just a few lines, very concise.
    

Example:

```java
@ConfigurationProperties(prefix = "app")
public record AppProperties(String name, int timeout) {}
```

That’s it. Compare with a POJO: 30+ lines of getters/setters/constructors.

---

### 3. **Perfect Fit for Constructor Binding**

- Spring Boot **recommends constructor binding** for `@ConfigurationProperties`.
    
- `record` enforces constructor initialization by default.
    
- You get **compile-time guarantees** that all required properties are set.
    

---

### 4. **Expresses Clear Intent**

- A `record` is a **data carrier only**.
    
- It communicates to other developers: _“this class only holds configuration values, no business logic.”_
    

---

### 5. **Easy Testing**

- You can instantiate test configs with one line.
    
- No setters needed.
    

```java
AppProperties props = new AppProperties("MyApp", 30);
assertEquals(30, props.timeout());
```

---

### 6. **Better for Lists & Nested Properties**

- Records handle nested configs and lists cleanly with nested `record`s.
    
- Immutable objects are safer for collections too.
    

```java
public record AppProperties(String name, List<Server> servers) {
    public record Server(String host, int port) {}
}
```

---

### 7. **Modern Java Feature**

- `record` is a Java 16+ feature, fully supported in Java 17 LTS (which Spring Boot 3 uses).
    
- Using it makes your code **modern, concise, and maintainable**.
    

---

### ⚠️ When NOT to use `record`

- If you need **mutable properties** (rare in config).
    
- If you’re stuck on **Java < 16**.
    
- If you need methods/logic beyond just holding values.
    

---

✅ **In short**:  
`record` is **immutable, concise, safe, test-friendly, and recommended** by Spring Boot’s constructor binding model. That makes it an **excellent choice** for defining application properties.

---

Would you like me to create a **side-by-side comparison (POJO vs record)** so you can see exactly how much cleaner `record` makes Spring Boot property classes?