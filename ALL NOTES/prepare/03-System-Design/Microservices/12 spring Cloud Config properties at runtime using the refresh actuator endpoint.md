---
notion_page_id: 3f5db6aa-17a8-81b1-ba49-c6cfa2f3d7f7
---
Absolutely! Let’s go step by step to understand **refreshing Spring Cloud Config properties at runtime** using the **refresh actuator endpoint**. I’ll explain the concept, configuration, and workflow with a diagram.

---

## 1️⃣ Concept: Refreshing Config at Runtime

- **Spring Boot applications** usually load configuration properties at startup.
    
- **Spring Cloud Config Server** provides **centralized configuration**, often backed by Git, files, or a database.
    
- When a property in Config Server changes (e.g., a password, URL, or feature flag), you **don’t want to restart every service**.
    
- **Spring Cloud provides `@RefreshScope`**:
    
    - Beans annotated with `@RefreshScope` can **reload their configuration dynamically** when `/actuator/refresh` is triggered.
        

---

### 2️⃣ How It Works

1. Config Server serves configs to the client apps.
    
2. Client app has beans annotated with `@RefreshScope`.
    
3. When `/actuator/refresh` is called:
    
    - Spring Boot fetches the **latest properties from Config Server**.
        
    - Beans with `@RefreshScope` are **re-initialized** with updated values.
        
4. Properties are updated without restarting the app.
    

---

## 3️⃣ Steps to Enable Runtime Refresh

### Step 1: Add Actuator and Config dependencies

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-actuator</artifactId>
</dependency>
<dependency>
    <groupId>org.springframework.cloud</groupId>
    <artifactId>spring-cloud-starter-config</artifactId>
</dependency>
```

---

### Step 2: Enable Actuator Endpoints

`application.yml` in client (e.g., `accounts` service):

```yaml
management:
  endpoints:
    web:
      exposure:
        include: health,info,env,refresh
```

- `refresh` endpoint is **required** to trigger runtime refresh.
    
- You can include `beans` and `configprops` if you want to inspect refreshed beans.
    

---

### Step 3: Annotate Beans with `@RefreshScope`

```java
import org.springframework.beans.factory.annotation.Value;
import org.springframework.cloud.context.config.annotation.RefreshScope;
import org.springframework.stereotype.Service;

@RefreshScope
@Service
public class AccountService {

    @Value("${accounts.email}")
    private String email;

    @Value("${accounts.message}")
    private String message;

    public String getEmail() {
        return email;
    }

    public String getMessage() {
        return message;
    }
}
```

- Only beans annotated with `@RefreshScope` will pick up updated values after refresh.
    

---

### Step 4: Modify Config Server Property

Example: `accounts-prod.yml` in Config Server:

```yaml
accounts:
  message: "Welcome to EazyBank accounts prod APIs - UPDATED"
  email: "{cipher}ENCRYPTED_EMAIL_HERE"
```

- Commit and push to Git (or just update local file if using native mode).
    

---

### Step 5: Call Refresh Endpoint

Trigger refresh at runtime:

```bash
curl -X POST http://localhost:8080/actuator/refresh
```

Response:

```json
["accounts.message","accounts.email"]
```

- These are the properties that were refreshed.
    
- Beans with `@RefreshScope` are reloaded with **new values**.
    
- No restart is needed.
    

---

### Step 6: Verify

Call the service endpoint that returns the property:

```bash
curl http://localhost:8080/accounts/info
```

- Should now return the **updated message and email** from Config Server.
    

---

## 4️⃣ Workflow Diagram

```mermaid
flowchart TD
    A[Change property in Config Server] --> B[Client calls /actuator/refresh]
    B --> C[Spring Cloud fetches new config from Config Server]
    C --> D[@RefreshScope beans re-initialized]
    D --> E[Service now uses updated properties at runtime]
```

- **A:** Property in `accounts-prod.yml` or Git repo updated.
    
- **B:** Trigger refresh using `POST /actuator/refresh`.
    
- **C:** Config Client fetches the latest values.
    
- **D:** Beans annotated with `@RefreshScope` are reloaded with new values.
    
- **E:** Application now serves updated configuration without restart.
    

---

### 5️⃣ Important Notes

1. Only **beans annotated with `@RefreshScope`** will update dynamically.
    
2. Plain `@Value` or `@ConfigurationProperties` beans **without `@RefreshScope`** will not be refreshed.
    
3. If you have sensitive data (encrypted values), **Config Server decrypts them** before returning to the client, so refresh works with `{cipher}` properties too.
    
4. `POST` is required for `/refresh` — GET is **not allowed**.
    
5. In production, you can use **Spring Cloud Bus** to automatically trigger refresh across multiple services when a property changes.
    

---

✅ With this setup, you can **update email, password, API keys, or any property** in your `accounts-prod.yml` (or any environment), push to Config Server, and refresh the client service at runtime without restarting.

---

I can also make a **complete example showing encrypted email/password in Config Server + refresh at runtime in accounts service** with curl commands and expected JSON responses.

Do you want me to do that?

Ah — yes, this is an important subtlety! 😄

When you use **Java `record`s** for configuration properties in Spring Boot (`@ConfigurationProperties`), they **cannot be updated dynamically with `@RefreshScope`** in the way normal beans can. Here’s why:

---

## 1️⃣ Why `record` doesn’t work with refresh

- A `record` is **immutable** — all fields are `final` and set in the constructor.
    
- Spring Boot’s `@ConfigurationProperties` can bind to a record at startup. ✅
    
- But **`@RefreshScope` works by re-creating the bean and rebinding properties at runtime**.
    
    - Spring can rebind regular `@ConfigurationProperties` beans (classes with setters or mutable fields).
        
    - But it **cannot mutate a record**, because its fields are `final`.
        

So after `/actuator/refresh`, a record bean **will not update its values dynamically**.

---

## 2️⃣ Workarounds

1. **Use regular classes** with setters instead of records for refreshable config:
    

```java
@ConfigurationProperties(prefix = "accounts")
@RefreshScope
@Component
public class AccountsProperties {
    private String email;
    private String message;

    // getters & setters
}
```

2. **Use `@Value` with `@RefreshScope`**:
    

```java
@RefreshScope
@Component
public class AccountService {

    @Value("${accounts.email}")
    private String email;

    @Value("${accounts.message}")
    private String message;

    // getters
}
```

- Works for individual properties.
    

3. **Keep records for immutable startup-only config**, and **only use refreshable mutable classes for runtime-updatable config**.
    

---

### ✅ Key Takeaway

- `record` → fine for **read-once at startup**, **cannot refresh** at runtime.
    
- `@RefreshScope` → works only with **mutable beans or `@Value` fields**.
    

---

If you want, I can show a **working example of a refreshable accounts config using `@RefreshScope` and encrypted properties**, and explain how to handle immutable fields safely alongside records.

Do you want me to do that?