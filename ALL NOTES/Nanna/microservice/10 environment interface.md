---
notion_page_id: 3f5db6aa-17a8-8112-9551-c65088ef865f
---
Ah, good question! The **Spring `Environment` interface is read-only**, meaning:

- You **can retrieve properties** at runtime (`getProperty(...)`)
    
- **You cannot directly set or modify properties** in the `Environment` at runtime.
    

It’s designed to be a **centralized, immutable view of the application configuration**.

---

## 🔹 **Why `Environment` is read-only**

1. Spring loads properties from multiple sources (properties files, YAML, env variables, system properties, JNDI, etc.).
    
2. These sources are **immutable** at runtime.
    
3. `Environment` simply aggregates these sources for **lookup**, but does not allow modification.
    

---

## 🔹 **Workarounds to “change properties”**

If you want to **dynamically change configuration at runtime**, you can use one of these approaches:

### 1. **Use `@ConfigurationProperties` with refresh scope**

- Combine `@ConfigurationProperties` with **Spring Cloud Refresh Scope**.
    
- Changes in external configuration can be **reloaded dynamically** without restarting the app.
    

```java
@RefreshScope
@Component
@ConfigurationProperties(prefix="app")
public class AppConfig {
    private String name;
    // getters/setters
}
```

- Trigger refresh with `/actuator/refresh` endpoint.
    

---

### 2. **Programmatic PropertySource**

- You can **add a new `PropertySource`** to the environment programmatically:
    

```java
ConfigurableEnvironment env = (ConfigurableEnvironment) applicationContext.getEnvironment();
Map<String, Object> map = new HashMap<>();
map.put("dynamic.property", "newValue");
env.getPropertySources().addFirst(new MapPropertySource("dynamicProps", map));
```

- This **injects new properties at runtime**.
    
- Existing beans that have already injected values (via `@Value`) **won’t see changes** unless you use `@RefreshScope`.
    

---

### 3. **Use `System.setProperty`**

- Setting system properties dynamically can affect the environment for **future lookups**:
    

```java
System.setProperty("my.prop", "newValue");
String val = env.getProperty("my.prop"); // now returns "newValue"
```

- Works for `Environment` lookups **but not for already injected `@Value` fields**.
    

---

### ✅ **Summary**

|Action|Possible?|Notes|
|---|---|---|
|Get property (`env.getProperty()`)|✅ Yes|Normal usage|
|Set property (`env.setProperty()`)|❌ No|Environment is read-only|
|Change properties at runtime|⚡ Workarounds|Use `PropertySource`, `System.setProperty`, or `@RefreshScope` with Spring Cloud|

---

If you want, I can make a **diagram showing how `Environment` reads properties from multiple sources, and how programmatic PropertySources or system properties can override it**.

Do you want me to make that diagram?