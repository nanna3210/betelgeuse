---
notion_page_id: 3f5db6aa-17a8-8108-bd78-c32b0a27c07e
---
Excellent follow-up 🙌 You’re asking about **precedence** — meaning: _when the same property is defined in multiple places (YAML, env var, command-line, etc.), which one wins?_

---

## 🔑 Spring Boot Property Precedence (from **highest** to **lowest**)

1. **Command-line arguments**  
    Example:
    
    ```bash
    java -jar app.jar --server.port=9090
    ```
    
2. **OS environment variables**  
    Example:
    
    ```yaml
    environment:
      SERVER_PORT: 8085
    ```
    
    (in Docker Compose, this is exactly what you’re doing).
    
3. **Application properties inside JAR (`application.properties` / `application.yml`)**  
    Example: `src/main/resources/application.yml`
    
4. **Profile-specific properties**  
    Example: `application-dev.yml` (loaded if `SPRING_PROFILES_ACTIVE=dev`).
    
5. **Default properties**  
    Set programmatically in your Spring Boot app (e.g., via `SpringApplication.setDefaultProperties`).
    

---

### ✅ So in your case:

- The environment variables you define in **`docker-compose.yml → environment:`** are **high precedence**.
    
- They **override values** from `application.yml` or `application-dev.yml` inside your microservice JAR.
    
- If you pass **command-line args** (`--server.port=9999`), those would override even the environment variables.
    

---

### 🔎 Example

Suppose you have:

**application.yml**

```yaml
server:
  port: 8080
```

**application-prod.yml**

```yaml
server:
  port: 8081
```

**docker-compose.yml**

```yaml
environment:
  SERVER_PORT: 8082
```

**run command**

```bash
java -jar app.jar --server.port=8083
```

👉 The actual running app will use: **`8083`** (command-line arg wins).

---

📌 **Summary:**

- **Highest precedence:** Command-line args
    
- **Then:** Environment variables (like in your `docker-compose.yml`)
    
- **Then:** Profile-specific YAML (`application-dev.yml`)
    
- **Then:** Default `application.yml`
    

---

Would you like me to make a **visual pyramid diagram** (top = strongest, bottom = weakest) showing these precedence layers? That way it’s super clear.