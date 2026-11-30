---
notion_page_id: 3f5db6aa-17a8-8175-82ee-d89e3fd210e8
---
Ah! Now I understand — you want a **truly comprehensive list of all ways Spring Boot / Java apps can get configuration values**, including **traditional Java EE sources** and Spring-specific ones. Let’s do a **full list with explanation**.

---

# 🔹 **All Sources of Configuration in Spring Boot / Microservices**

Spring Boot resolves properties from multiple sources, with a **well-defined priority**.

---

## 1. **Command-Line Arguments**

- Passed when starting the JVM: `--server.port=9090`
    
- Highest priority in Spring Boot.
    

```bash
java -jar app.jar --server.port=9090
```

---

## 2. **Java System Properties**

- JVM-level properties: `-Dproperty=value`
    

```bash
java -Dserver.port=8082 -jar app.jar
```

- Accessible in code: `System.getProperty("server.port")`
    

---

## 3. **OS Environment Variables**

- Environment variables from the OS:
    

```bash
export SERVER_PORT=8081   # Linux/macOS
set SERVER_PORT=8081      # Windows
```

- Spring Boot automatically maps `ENV_VAR` → `env.var` style properties.
    

---

## 4. **Application Properties / YAML Files**

- `application.properties` / `application.yml` (default)
    
- Profile-specific files: `application-dev.properties`
    
- Supports placeholders and variable expansion:
    

```properties
spring.datasource.url=${DB_URL:jdbc:h2:mem:testdb}
```

---

## 5. **JNDI (Java Naming and Directory Interface)**

- Common in traditional Java EE environments (Tomcat, JBoss).
    
- Provides **externalized resources** (DB, queues) via naming lookup.
    

```java
@Resource(name="jdbc/myDataSource")
private DataSource ds;
```

- Spring Boot can bind properties from `java:comp/env/...`.
    

---

## 6. **ServletContext / ServletConfig**

- **ServletContext**: Application-wide context parameters (from `web.xml`).
    
- **ServletConfig**: Servlet-specific initialization parameters.
    

```xml
<context-param>
    <param-name>appName</param-name>
    <param-value>MyApp</param-value>
</context-param>
```

```java
String appName = servletContext.getInitParameter("appName");
```

- Useful for legacy web apps; rarely used in modern Spring Boot microservices.
    

---

## 7. **`@PropertySource` Annotation**

- Load external `.properties` or `.yml` into Spring context.
    

```java
@Configuration
@PropertySource("classpath:custom.properties")
public class AppConfig {}
```

---

## 8. **`@Value` Annotation**

- Inject individual properties into Spring beans.
    

```java
@Value("${server.port}")
private int port;
```

- Can provide **default values**: `${prop:default}`
    

---

## 9. **`@ConfigurationProperties`**

- Bind groups of properties into **POJOs**.
    
- Cleaner for structured configs like datasources or security:
    

```java
@Component
@ConfigurationProperties(prefix="spring.datasource")
public class DataSourceConfig {
    private String url;
    private String username;
    private String password;
}
```

---

## 10. **Profile-Specific Properties**

- Activate with `spring.profiles.active=dev`
    
- Can be combined with CLI args, env variables, or properties files.
    

---

## 11. **Programmatic Overrides**

- Set properties dynamically in code:
    

```java
SpringApplication app = new SpringApplication(MyApplication.class);
app.setDefaultProperties(Map.of("server.port", 9095));
app.run(args);
```

---

## 12. **Remote Configuration Servers**

- **Spring Cloud Config**, **Consul**, **Vault**, etc.
    
- Fetch properties dynamically at startup or runtime.
    

---

## 🔹 **Spring Boot Property Resolution Priority (High → Low)**

1. **Command-line arguments** (`--server.port=9090`)
    
2. **Java system properties** (`-Dserver.port=8082`)
    
3. **OS environment variables** (`SERVER_PORT=8081`)
    
4. **JNDI attributes** (`java:comp/env/...`)
    
5. **ServletContext / ServletConfig init params**
    
6. **`application-{profile}.properties` / YAML**
    
7. **`application.properties` / YAML**
    
8. **`@PropertySource` annotated files**
    
9. **Default values in `@Value`** or in code
    

> Spring Boot merges all sources; higher priority **overrides** lower priority.

---

If you want, I can make a **full diagram** showing **all these property sources and their priority**, with **flow from OS / CLI → Spring Beans** — like a **visual map for microservices configuration injection**.

Do you want me to make that diagram?