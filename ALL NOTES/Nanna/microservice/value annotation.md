---
notion_page_id: 3f5db6aa-17a8-8174-a028-cc14c427b73a
---
Sure! Let’s break down **`@Value` in Spring** comprehensively — how it works, where it can be used, and some examples.

---

## 🔹 **What is `@Value`?**

- `@Value` is a Spring **annotation** used to **inject property values into fields, methods, or constructor parameters**.
    
- It is typically used to **read values from `application.properties` / `application.yml`, system properties, environment variables, or SpEL expressions**.
    
- Works at **runtime**, during bean initialization.
    

---

## 🔹 **Basic Syntax**

```java
@Value("${property.key}")
private String myProperty;
```

- `${property.key}` refers to a property in your config sources (`application.properties`, env vars, etc.).
    
- Spring will **resolve the value** and inject it into the field.
    

---

## 🔹 **Examples**

### 1. **Injecting a property from `application.properties`**

```properties
server.port=8080
app.name=MyApp
```

```java
@Component
public class AppConfig {
    
    @Value("${server.port}")
    private int serverPort;
    
    @Value("${app.name}")
    private String appName;
    
    @PostConstruct
    public void printConfig() {
        System.out.println("App Name: " + appName);
        System.out.println("Server Port: " + serverPort);
    }
}
```

**Output:**

```
App Name: MyApp
Server Port: 8080
```

---

### 2. **Using Default Values**

If a property is missing, you can provide a **default**:

```java
@Value("${app.description:Default App Description}")
private String appDescription;
```

- If `app.description` is not defined, `appDescription` will be `"Default App Description"`.
    

---

### 3. **Injecting Environment Variables**

Spring Boot maps environment variables automatically:

```bash
export DB_URL=jdbc:mysql://localhost:3306/mydb
```

```java
@Value("${DB_URL}")
private String dbUrl;
```

---

### 4. **Using Expressions (SpEL)**

You can use Spring Expression Language (SpEL) for calculations or bean references:

```java
@Value("#{2 * 3}")
private int result;

@Value("#{systemProperties['user.home']}")
private String userHome;

@Value("#{myBean.someProperty}")
private String fromAnotherBean;
```

---

### 5. **Injecting Lists or Arrays**

```properties
app.servers=server1,server2,server3
```

```java
@Value("${app.servers}")
private String[] servers;
```

- Injects `["server1", "server2", "server3"]`.
    

---

## 🔹 **Where `@Value` Can Be Used**

1. **Fields** (most common)
    

```java
@Value("${prop}")
private String prop;
```

2. **Constructor parameters**
    

```java
public MyService(@Value("${prop}") String prop) {
    this.prop = prop;
}
```

3. **Setter methods**
    

```java
@Value("${prop}")
public void setProp(String prop) {
    this.prop = prop;
}
```

---

## 🔹 **Notes / Best Practices**

- `@Value` is **good for simple single-value injection**, but for **grouped properties**, use `@ConfigurationProperties`.
    
- Works only on **Spring-managed beans** (`@Component`, `@Service`, `@Configuration`, etc.).
    
- Resolves values **at bean initialization** (not dynamic at runtime, unless using refresh scope in Spring Cloud).
    

---

If you want, I can make a **full diagram showing `@Value` in action**, with **all property sources → Spring → bean injection**, so you can visualize exactly how it works in microservices.

Do you want me to make that diagram?