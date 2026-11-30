---
notion_page_id: 3f5db6aa-17a8-8177-a2ea-e07d7fe2e26d
---
Good question 👍 In Spring Boot (and Spring Cloud), properties can come from **many sources**. Spring Boot uses the _Spring Environment_ abstraction and follows a **well-defined precedence order**.

Here’s a complete list of ways you can define configuration for your application (from **highest** to **lowest** precedence):

---

### 🔝 High Precedence → Low Precedence 🔻

1. **Command line arguments**  
    Example:
    
    ```bash
    java -jar app.jar --server.port=9090
    ```
    
2. **Java System properties** (`-D` flags)  
    Example:
    
    ```bash
    java -Dserver.port=9090 -jar app.jar
    ```
    
3. **OS environment variables**  
    Example:
    
    ```bash
    export SERVER_PORT=9090
    ```
    
4. **JNDI attributes** (for Java EE containers)
    
5. **Servlet context parameters** (in `web.xml`)
    
6. **Servlet config parameters**
    
7. **Application `application.properties` or `application.yml`**
    
    - `application.yml`
        
    - `application.properties`  
        Located in:
        
    - `src/main/resources/` (inside JAR)
        
    - `config/` folder outside JAR
        
    
    Spring also supports **profile-specific files**:
    
    - `application-dev.yml`
        
    - `application-prod.properties`
        
    - Activated using `spring.profiles.active=dev`
        
8. **Profile-specific application files from config directory** (`/config/` folder has higher priority than root classpath).
    
9. **Config Server properties** (Spring Cloud Config)  
    Pulled dynamically from a remote repository like Git.
    
10. **@PropertySource annotations**  
    Example:
    
    ```java
    @PropertySource("classpath:custom.properties")
    ```
    
11. **Default `application.properties` inside the jar (classpath root)**
    
12. **Default values inside `@Value` annotations**  
    Example:
    
    ```java
    @Value("${server.port:8080}")
    private int port;
    ```
    
13. **Spring Boot defaults**  
    Example:
    
    - `server.port=8080` (default)
        
    - `spring.datasource.url=jdbc:h2:mem:testdb` (if H2 is on classpath)
        

---

📌 **Shortcut memory rule**:  
👉 **Command line > System properties > Environment variables > Config files > Defaults**

---

Do you want me to also give you a **visual diagram of this hierarchy** (like a pyramid from top to bottom precedence)?