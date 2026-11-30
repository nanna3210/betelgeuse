---
notion_page_id: 3f5db6aa-17a8-81d6-b440-f859fcea27d8
---

Absolutely! Let’s dive into **`@ConfigurationProperties`** in Spring Boot, which is one of the most powerful ways to manage configurations in microservices.

---

## 🔹 **What is `@ConfigurationProperties`?**

- `@ConfigurationProperties` is a **Spring Boot annotation** used to **bind external configuration properties** (from `application.properties` or `application.yml`) **to a Java POJO**.
    
- Ideal for **grouping related properties** rather than injecting individual values using `@Value`.
    
- Supports **type safety**, **nested properties**, and **relaxed binding**.
    

---

## 🔹 **Key Features**

1. **Type-safe configuration**
    
    - Properties are bound to Java types (`int`, `String`, `List`, `Map`, custom objects).
        
2. **Grouping**
    
    - All related properties can be grouped into a single class.
        
    - Example: database config, security config, mail server config.
        
3. **Relaxed binding**
    
    - Supports different naming conventions: `spring.datasource.url`, `spring.datasource-url`, `SPRING_DATASOURCE_URL`.
        
4. **Nested properties**
    
    - Can bind hierarchical configurations using nested POJOs.
        

---

## 🔹 **Basic Example**

### **application.properties**

```properties
app.name=MyApp
app.description=This is a Spring Boot app
app.server.port=8080
```

### **Java Class**

```java
@Component
@ConfigurationProperties(prefix = "app")
public class AppConfig {

    private String name;
    private String description;
    private Server server;

    // Nested class
    public static class Server {
        private int port;

        public int getPort() { return port; }
        public void setPort(int port) { this.port = port; }
    }

    // Getters and Setters
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    public Server getServer() { return server; }
    public void setServer(Server server) { this.server = server; }
}
```

### **Usage in Code**

```java
@Component
public class AppService {
    
    private final AppConfig appConfig;

    public AppService(AppConfig appConfig) {
        this.appConfig = appConfig;
    }

    public void printConfig() {
        System.out.println("App Name: " + appConfig.getName());
        System.out.println("App Port: " + appConfig.getServer().getPort());
    }
}
```

**Output:**

```
App Name: MyApp
App Port: 8080
```

---

## 🔹 **Using Lists or Maps**

### **application.yml**

```yaml
app:
  name: MyApp
  servers:
    - host: server1
      port: 8081
    - host: server2
      port: 8082
```

### **Java Class**

```java
@Component
@ConfigurationProperties(prefix = "app")
public class AppConfig {
    private String name;
    private List<Server> servers;

    public static class Server {
        private String host;
        private int port;
        // getters and setters
    }
    // getters and setters
}
```

- This allows **complex configurations** with multiple services in a type-safe way.
    

---

## 🔹 **Advantages over `@Value`**

|Feature|`@Value`|`@ConfigurationProperties`|
|---|---|---|
|Multiple properties|Inject one at a time|Inject groups at once|
|Type safety|Weak (manual conversion)|Strong (auto conversion)|
|Nested properties|Harder|Easy|
|Default values|Yes|Can set in class|
|Readability|Can get messy for many properties|Clean and structured|

---

## 🔹 **Additional Tips**

1. Annotate the class with `@Component` **or** use `@EnableConfigurationProperties(AppConfig.class)` in a configuration class.
    
2. Use **validation annotations** like `@NotNull`, `@Min`, `@Max` with `@Validated`.
    

```java
@Component
@ConfigurationProperties(prefix = "app")
@Validated
public class AppConfig {
    @NotNull
    private String name;
    // getters/setters
}
```

3. Works with **profiles** and **externalized configuration sources**.
    

---

If you want, I can make a **diagram showing the flow of properties → `@ConfigurationProperties` POJO → Bean injection → microservice usage**, including **nested properties, lists, and maps** for clarity.

Do you want me to do that?