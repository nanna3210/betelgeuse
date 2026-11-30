---
notion_page_id: 3f5db6aa-17a8-81e1-942a-fde5c8155dc5
---
Great question 👍, you’ve spotted an important nuance between `@Value` and `@ConfigurationProperties`.  
Both can pull values from `application.properties` / `application.yml`, but they serve **different purposes**.

---

## 🔹 `@Value`

- Injects a **single property** directly into a field, method, or constructor.
    
- **Simple and quick** for one-off values.
    

**Example:**

```java
@Component
public class MyBean {
    @Value("${app.title}")
    private String title;

    @Value("${app.max-users:50}")  // default value if missing
    private int maxUsers;
}
```

✅ Pros:

- Quick, easy, straightforward.
    
- Supports **SpEL expressions** (`@Value("#{2 * 3}"}`).
    

❌ Cons:

- Becomes messy if you have **many related properties** (lots of scattered `@Value`).
    
- Hard to validate and manage groups of configs.
    
- No built-in type safety beyond simple conversions.
    

---

## 🔹 `@ConfigurationProperties`

- Binds **a whole set of related properties** into a strongly typed **POJO**.
    
- Designed for **structured configuration** and **type safety**.
    
- Can be combined with **validation** (e.g., using `@Validated` and JSR-303 annotations).
    

**Example:**

```yaml
app:
  title: My Application
  max-users: 100
  security:
    enabled: true
    roles:
      - ADMIN
      - USER
```

```java
@Component
@ConfigurationProperties(prefix = "app")
@Validated
public class AppProperties {

    private String title;
    private int maxUsers;
    private Security security;

    public static class Security {
        private boolean enabled;
        private List<String> roles;
        // getters and setters
    }

    // getters and setters
}
```

✅ Pros:

- Cleanly maps **hierarchical configs**.
    
- Easier to manage large configuration sets.
    
- Supports **nested objects**, **lists**, and **maps**.
    
- Type-safe, can be validated.
    
- Encouraged by Spring Boot for application configs.
    

❌ Cons:

- Slightly more setup (need a POJO).
    
- Can’t use SpEL inside it.
    

---

## 🔎 So why do we need `@ConfigurationProperties` if `@Value` exists?

|Feature|`@Value` ✅|`@ConfigurationProperties` ✅|
|---|---|---|
|Inject single values|✔|✔ (but overkill)|
|Bind a group of related properties|❌|✔|
|Nested properties (objects, lists)|❌|✔|
|Type-safe binding|Limited|✔|
|Validation (`@NotNull`, `@Min`)|❌|✔|
|Supports SpEL|✔|❌|

---

## 🚀 Best Practice (Spring Boot recommendation)

- Use `@Value` for **one-off properties**.
    
- Use `@ConfigurationProperties` for **structured configuration** (grouped settings, like database, mail, or security configs).
    

---

👉 Example real-world:

- **`spring.datasource.*`** → bound via `DataSourceProperties` using `@ConfigurationProperties`.
    
- **A feature flag** (`@Value("${featureX.enabled}")`) → simple toggle, good use of `@Value`.
    

---

Would you like me to show you **how the same config looks with both approaches** side by side so you can see why `@ConfigurationProperties` is cleaner for grouped settings?