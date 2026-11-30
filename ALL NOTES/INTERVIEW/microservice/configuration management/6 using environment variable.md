---
notion_page_id: 3f5db6aa-17a8-8142-85c5-d8b3c90f5051
---
Perfect 👌 — activating **Spring Boot profiles using environment variables** is the most common way in real deployments (Docker, Kubernetes, cloud, etc.).

Let’s break it down:

---

# 🌱 Activating Spring Boot Profile with Environment Variables

---

## 1. Default Variable: `SPRING_PROFILES_ACTIVE`

Spring Boot checks the environment for the variable:

```bash
SPRING_PROFILES_ACTIVE=prod
```

This is equivalent to setting:

```properties
spring.profiles.active=prod
```

👉 When the app starts, the **`prod`** profile is active.

---

## 2. Ways to Set Environment Variables

### 🖥️ On Linux / macOS

```bash
export SPRING_PROFILES_ACTIVE=prod
java -jar app.jar
```

### 🪟 On Windows (PowerShell)

```powershell
$env:SPRING_PROFILES_ACTIVE="prod"
java -jar app.jar
```

### 🐳 In Docker

```yaml
services:
  myapp:
    image: myapp:latest
    environment:
      - SPRING_PROFILES_ACTIVE=prod
```

### ☸️ In Kubernetes

```yaml
env:
  - name: SPRING_PROFILES_ACTIVE
    value: prod
```

---

## 3. Multiple Profiles

You can activate more than one profile at the same time:

```bash
export SPRING_PROFILES_ACTIVE=dev,debug
```

👉 Spring will merge them in order.

- Base (`application.properties`)
    
- `application-dev.properties`
    
- `application-debug.properties`
    

---

## 4. Alternative Variable: `SPRING_CONFIG_IMPORT`

Instead of setting profiles directly, you can **import profile-specific config**:

```bash
SPRING_CONFIG_IMPORT=optional:classpath:application-prod.yml
```

This works with Spring Boot 2.4+.

---

## 5. Overriding via Command-Line Args

Environment variables can be overridden with command-line args:

```bash
java -jar app.jar --spring.profiles.active=test
```

👉 Command-line args take precedence over environment variables.

---

## 6. Verification

You can check which profile is active at runtime:

```java
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

@Component
public class ProfileLogger {
    public ProfileLogger(Environment env) {
        System.out.println("Active Profiles: " + String.join(", ", env.getActiveProfiles()));
    }
}
```

---

## 7. Diagram: Profile Activation with Env Variables

```
 ┌───────────────┐
 │ application.* │  (base config)
 └───────┬───────┘
         │
   Env Var: SPRING_PROFILES_ACTIVE
         │
 ┌───────▼────────┐
 │ Profile Files  │ (application-dev.yml, application-prod.yml)
 └───────┬────────┘
         │
 ┌───────▼──────────┐
 │ Effective Config │ (merged final settings)
 └──────────────────┘
```

---

✅ **Summary**

- Use `SPRING_PROFILES_ACTIVE` environment variable to activate a profile.
    
- Supports multiple profiles (`dev,test`).
    
- Works across Linux, Windows, Docker, Kubernetes.
    
- Overrides possible via command-line args.
    

---

Do you want me to also show you a **real example with `SPRING_PROFILES_ACTIVE` in Docker + Kubernetes** so you see how it looks in actual deployments?