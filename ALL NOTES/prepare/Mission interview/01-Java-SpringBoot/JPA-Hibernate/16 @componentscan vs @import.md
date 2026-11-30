---
notion_page_id: 3f5db6aa-17a8-818d-b2a2-c8f7fce4c42d
---
**@ComponentScan is used to automatically discover and register beans in specified packages, while @Import is used to explicitly bring in configuration classes or beans into the Spring context.** In short: _use @ComponentScan for broad, package-level scanning; use @Import for precise, class-level inclusion._

---

## 🔑 Key Differences

|Feature|**@ComponentScan**|**@Import**|
|---|---|---|
|**Purpose**|Scans packages for Spring-managed components (`@Component`, `@Service`, `@Repository`, `@Controller`).|Imports specific configuration classes or beans into the context.|
|**Scope**|Broad – automatically detects all annotated classes in given packages.|Narrow – only loads explicitly listed classes/configurations.|
|**Usage**|Common in Spring Boot apps to auto-detect beans.|Useful when you want modular configuration or reuse across contexts.|
|**Flexibility**|Less control – may load unwanted beans if packages are large.|More control – you decide exactly which classes to import.|
|**Performance**|Can be slower if scanning large packages.|Faster since only selected classes are loaded.|
|**Example**|`@ComponentScan(basePackages = "com.example.app")`|`@Import({SecurityConfig.class, DataSourceConfig.class})`|

---

## 📘 Explanation

- **@ComponentScan**
    
    - Introduced to reduce boilerplate by automatically finding beans.
    - Before this, developers had to manually declare beans in XML or Java config.
    - Example:
        
        ```java
        @Configuration
        @ComponentScan(basePackages = "com.example.service")
        public class AppConfig {}
        ```
        
        This will scan the `com.example.service` package and register all annotated beans.
- **@Import**
    
    - Lets you explicitly import configuration classes into the current context.
    - Useful for modular applications where different modules have their own `@Configuration` classes.
    - Example:
        
        ```java
        @Configuration
        @Import({SecurityConfig.class, DataSourceConfig.class})
        public class AppConfig {}
        ```
        
        This will directly load beans defined in `SecurityConfig` and `DataSourceConfig`.

---

## 🏭 Real-Life Use Cases

- **@ComponentScan**:
    
    - In a large enterprise project, scanning `com.company.project` ensures all services, repositories, and controllers are auto-registered.
    - Ideal for microservices where each service has its own package structure.
- **@Import**:
    
    - In modular systems, you may have separate configuration classes for database, security, and messaging.
    - Instead of scanning everything, you import only the needed configs for a particular module.

---

## 📊 Mermaid Diagram (Conceptual Flow)

```mermaid
flowchart TD
    A[Spring Context] --> B[@ComponentScan]
    B --> C[Scans Packages]
    C --> D[Registers All Annotated Beans]

    A --> E[@Import]
    E --> F[Explicit Config Classes]
    F --> G[Registers Only Imported Beans]
```

---

## ✅ Best Practices

- Use **@ComponentScan** for general bean discovery in well-structured packages.
- Use **@Import** when you want **fine-grained control** over which configurations are loaded.
- In Spring Boot, **@SpringBootApplication** already includes `@ComponentScan`, so you often don’t need to declare it manually.

---

👉 In summary: **@ComponentScan = automatic discovery, @Import = explicit inclusion.**  
Would you like me to create a **combined example project** showing both annotations working together (e.g., scanning services but importing database/security configs)?