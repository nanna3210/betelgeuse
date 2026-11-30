---
notion_page_id: 3f5db6aa-17a8-81ab-8327-db4d0319da27
---
Got it 👍 Let’s go **deep** into **Spring Boot Profiles** with explanation, flow, and diagrams.

---

# 🌱 Spring Boot Profiles — Deep Dive

---

## 1. What are Profiles?

Spring Boot **profiles** allow you to define **different configurations for different environments** (e.g., `dev`, `test`, `prod`).

Instead of manually changing `application.properties` every time, you define **separate files** or sections and activate one (or multiple) profiles when starting the app.

---

## 2. Why Profiles?

👉 Typical environments:

- **Development (`dev`)** → local DB, debug logs, test API keys
    
- **Testing (`test`)** → in-memory DB, mock services
    
- **Production (`prod`)** → real DB, optimized logging, real API keys
    

Profiles make switching between these environments **automatic and clean**.

---

## 3. How Profiles Work in Spring Boot

Spring Boot looks for configuration in the following order:

1. **`application.properties` / `application.yml`** → base config (applies to all profiles).
    
2. **`application-{profile}.properties` / `application-{profile}.yml`** → profile-specific config.
    
3. Active profile(s) override default/base values.
    

---

## 4. Declaring Profiles in Properties/YAML

### Option 1: Properties Files

- `application.properties` → common configs
    
- `application-dev.properties` → dev configs
    
- `application-prod.properties` → prod configs
    

### Option 2: YAML

```yaml
spring:
  profiles:
    active: dev  # Activate profile

---
spring:
  config:
    activate:
      on-profile: dev
app:
  message: "Running in DEV mode"

---
spring:
  config:
    activate:
      on-profile: prod
app:
  message: "Running in PROD mode"
```

---

## 5. Activating Profiles

- In **`application.properties`**:
    
    ```properties
    spring.profiles.active=dev
    ```
    
- As a **command-line argument**:
    
    ```bash
    java -jar app.jar --spring.profiles.active=prod
    ```
    
- As an **environment variable**:
    
    ```bash
    export SPRING_PROFILES_ACTIVE=prod
    ```
    
- In **tests**:
    
    ```java
    @ActiveProfiles("test")
    public class MyServiceTest { ... }
    ```
    

---

## 6. Example

**application.properties**

```properties
app.name=MyApp
```

**application-dev.properties**

```properties
server.port=8081
app.datasource.url=jdbc:h2:mem:devdb
```

**application-prod.properties**

```properties
server.port=8080
app.datasource.url=jdbc:mysql://prod-db:3306/myapp
```

👉 If `dev` is active:

- App runs on `8081` with `H2 DB`.  
    👉 If `prod` is active:
    
- App runs on `8080` with `MySQL DB`.
    

---

## 7. Profile-Specific Beans

You can also load **beans conditionally** with `@Profile`.

```java
@Service
@Profile("dev")
public class DevDataService implements DataService { ... }

@Service
@Profile("prod")
public class ProdDataService implements DataService { ... }
```

- If `spring.profiles.active=dev`, only `DevDataService` bean loads.
    
- If `spring.profiles.active=prod`, only `ProdDataService` bean loads.
    

---

## 8. ⚙️ Profile Hierarchy & Precedence

Spring Boot merges configurations in this order:

1. `application.properties` (default)
    
2. Profile-specific file (overrides defaults)
    
3. Command-line args (highest priority)
    

So if the same property exists in multiple places → the **most specific source wins**.

---

## 9. Diagram

Here’s a conceptual flow of how Spring Boot loads profiles:

```
          ┌────────────────────────┐
          │ application.properties │  (base config, applies to all)
          └───────────┬────────────┘
                      │
      ┌───────────────┴─────────────────┐
      │ application-dev.properties       │
      │ application-test.properties      │
      │ application-prod.properties      │
      └───────┬─────────────┬────────────┘
              │             │
       ┌──────▼──────┐ ┌────▼──────┐
       │ DEV Profile │ │ PROD Prof │   (one or more active)
       └──────┬──────┘ └────┬──────┘
              │             │
              └──────┬──────┘
                     ▼
              Final Effective Config
```

---

## 10. Best Practices

- Always keep **common configs** in `application.properties`.
    
- Use profiles for **only what differs** (DB, ports, logging levels).
    
- Use **`application.yml` with profile sections** for cleaner organization.
    
- Never hardcode `spring.profiles.active` inside the app JAR — use environment variables or arguments in deployment.
    
- Prefer **`@Profile`** for environment-specific beans/services.
    

---

✅ **In summary**:  
Spring Boot profiles let you **switch environments easily**, keep configs **cleanly separated**, and control **which beans & properties load per environment**.

---

Do you want me to also show you a **real-world setup (Dev/Test/Prod with DB + logging configs)** so you see how a complete project looks with profiles?