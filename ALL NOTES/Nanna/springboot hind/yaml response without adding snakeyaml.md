---
notion_page_id: 3f5db6aa-17a8-81a5-ad38-c25dfd00ff42
---
✅ **Great question!** Yes, you **can get YAML output using only Jackson**, without directly adding `snakeyaml` yourself — but **internally, Jackson YAML still uses SnakeYAML** under the hood.

---

## ✅ **1. Why You Don’t Need to Add SnakeYAML Explicitly**

- If you add the **Jackson YAML module** (`jackson-dataformat-yaml`), it already **includes SnakeYAML as a transitive dependency**.
    
- So you only need to add the Jackson YAML dependency, and it will pull SnakeYAML automatically.
    

---

## ✅ **2. Maven Dependency (Only Jackson YAML)**

```xml
<dependency>
    <groupId>com.fasterxml.jackson.dataformat</groupId>
    <artifactId>jackson-dataformat-yaml</artifactId>
</dependency>
```

✅ This will internally download SnakeYAML.

---

## ✅ **3. Spring Boot REST YAML Example (No Manual SnakeYAML)**

### **Controller**

```java
@GetMapping(value = "/user", produces = {"application/json", "application/x-yaml"})
public User getUser() {
    return new User("John Doe", 30);
}
```

---

### **Test Calls**

1. **Request JSON (default)**
    

```
GET /user
Accept: application/json
```

✅ Response:

```json
{
  "name": "John Doe",
  "age": 30
}
```

---

2. **Request YAML**
    

```
GET /user
Accept: application/x-yaml
```

✅ Response:

```yaml
name: John Doe
age: 30
```

---

## ✅ **4. How Does It Work?**

- `jackson-dataformat-yaml` provides `YAMLFactory`, which **wraps SnakeYAML** for parsing/writing YAML.
    
- Spring Boot automatically registers a `MappingJackson2YamlHttpMessageConverter` when it finds this dependency.
    

So you are **technically using SnakeYAML**, but you **don’t have to add or interact with it directly**.

---

## ✅ **5. What If You Remove `jackson-dataformat-yaml`?**

- Spring Boot will not output YAML.
    
- Even if SnakeYAML is in the classpath (because of Spring Boot configs), it's **only used for reading `.yml` configuration files**, not for REST serialization.
    

---

### 🔹 **So final answer:**

✔ You **only need Jackson YAML** (`jackson-dataformat-yaml`).  
✔ SnakeYAML will still be used internally, but you don’t have to add it manually.  
✔ You **cannot** get YAML output using pure Jackson core (`jackson-databind`) alone because YAML support is provided by the YAML module.

---

Would you like me to show you:

✅ **How to manually configure a `YAMLMapper` with Jackson (without Spring Boot auto-config)?**  
✅ Or **how to return YAML from the same endpoint with JSON as default**?