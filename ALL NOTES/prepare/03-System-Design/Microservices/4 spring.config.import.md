---
notion_page_id: 3f5db6aa-17a8-8167-830f-eea23977ea66
---
Great question 👍 — this goes one step deeper into **Spring Boot’s configuration system**. Let’s break down **`spring.config.import`** and how it works with **profiles**.

---

# 🌱 `spring.config.import` and Profiles in Spring Boot

---

## 1. What is `spring.config.import`?

- Introduced in **Spring Boot 2.4+**.
    
- It allows you to **import external configuration sources** into your app.
    
- Useful for:
    
    - Splitting configs into multiple files.
        
    - Importing profile-specific configs.
        
    - Loading configs from **classpath, filesystem, or even remote sources** (like Spring Cloud Config, Vault, or Consul).
        

---

## 2. Syntax

```properties
spring.config.import=classpath:extra-config.yml
```

or in YAML:

```yaml
spring:
  config:
    import: "classpath:extra-config.yml"
```

---

## 3. Example with Profiles

### 🔹 Base `application.yml`

```yaml
spring:
  profiles:
    active: dev   # default profile
  config:
    import: optional:classpath:application-extra.yml
```

- `optional:` means: don’t fail if the file doesn’t exist.
    
- This will import properties from `application-extra.yml`.
    

---

### 🔹 `application-extra.yml` with Profiles

```yaml
---
spring:
  config:
    activate:
      on-profile: dev
app:
  message: "Hello from DEV extra config"

---
spring:
  config:
    activate:
      on-profile: prod
app:
  message: "Hello from PROD extra config"
```

---

## 4. Activation Flow

When you run the app with:

```bash
java -jar app.jar --spring.profiles.active=dev
```

👉 Spring Boot will:

1. Load `application.yml`.
    
2. See `spring.config.import=...` and import `application-extra.yml`.
    
3. Activate the `dev` profile section from the extra file.
    
4. Final effective property:
    
    ```yaml
    app.message=Hello from DEV extra config
    ```
    

---

## 5. Multiple Imports

You can import multiple configs:

```properties
spring.config.import=optional:classpath:db.yml,optional:classpath:logging.yml
```

- `db.yml` could contain DB settings.
    
- `logging.yml` could contain log level settings.
    

Profiles inside those files activate only when matched.

---

## 6. Profile-specific Imports

You can even make the import itself conditional on a profile:

```yaml
spring:
  config:
    import: optional:classpath:application-${spring.profiles.active}.yml
```

👉 If profile is `prod` → loads `application-prod.yml`.  
👉 If profile is `dev` → loads `application-dev.yml`.

---

## 7. Diagram — How Profiles + Imports Work

```
                   ┌───────────────────────────────┐
                   │ application.yml (base config) │
                   └─────────────┬─────────────────┘
                                 │
              ┌──────────────────┴───────────────────┐
              │ spring.config.import=...             │
              │ (extra files / remote configs)       │
              └─────────────┬────────────────────────┘
                            │
                 ┌──────────▼───────────┐
                 │ Profile Sections     │
                 │ (dev / test / prod)  │
                 └──────────┬───────────┘
                            │
                   ┌────────▼──────────┐
                   │ Effective Config  │
                   │ (merged + active) │
                   └───────────────────┘
```

---

## 8. Best Practices

- Use **`spring.config.import`** to keep configs modular.
    
- Use `optional:` when importing external configs (prevents startup failure if missing).
    
- Keep **sensitive configs (DB, secrets)** in separate files (or externalized config like Vault/Consul).
    
- Combine with profiles (`spring.config.activate.on-profile`) for **clean separation**.
    
- Avoid duplicating properties — keep common ones in `application.yml`, and override only what changes.
    

---

✅ **Summary**:

- `spring.config.import` lets you split and modularize configs.
    
- Profiles (`on-profile`) decide **which section to activate** in imported files.
    
- Together, they give you **flexible and powerful environment management**.
    

---

Would you like me to show you a **real-world setup** where configs are split into:

- `application.yml` (common)
    
- `db.yml` (dev/prod DB configs)
    
- `logging.yml` (profile-specific log levels)  
    — all managed via `spring.config.import`?