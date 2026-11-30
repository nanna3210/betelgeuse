---
notion_page_id: 3f5db6aa-17a8-81d0-9c48-cc272892213b
---
### ✅ **What is `@JsonProperty` in Jackson (Spring Boot)?**

`@JsonProperty` is a **Jackson annotation** (from the `com.fasterxml.jackson.annotation` package) used to **customize JSON property names** when serializing (Java → JSON) or deserializing (JSON → Java).

---

## ✅ **1. Basic Use**

### **Example Without `@JsonProperty`**

```java
public class User {
    private String firstName;
    private String lastName;

    // getters and setters
}
```

**JSON Output (Default):**

```json
{
  "firstName": "John",
  "lastName": "Doe"
}
```

---

### **Example With `@JsonProperty`**

```java
import com.fasterxml.jackson.annotation.JsonProperty;

public class User {

    @JsonProperty("first_name")
    private String firstName;

    @JsonProperty("last_name")
    private String lastName;

    // getters and setters
}
```

**JSON Output (Custom Property Names):**

```json
{
  "first_name": "John",
  "last_name": "Doe"
}
```

---

## ✅ **2. During Deserialization (JSON → Java)**

`@JsonProperty` also works **when reading JSON**:

Example JSON:

```json
{
  "first_name": "John",
  "last_name": "Doe"
}
```

This will correctly map to the Java object above because Jackson knows to match `"first_name"` → `firstName`.

---

## ✅ **3. Where Can You Put `@JsonProperty`?**

✔ **On Fields**

```java
@JsonProperty("user_name")
private String userName;
```

✔ **On Getters/Setters**

```java
@JsonProperty("user_name")
public String getUserName() {
    return userName;
}
```

✔ **On Constructor Parameters**

```java
public User(@JsonProperty("user_name") String userName) {
    this.userName = userName;
}
```

---

## ✅ **4. Other Features**

### 🔹 **Rename Only for Serialization or Deserialization**

By default, it works for both serialization & deserialization. But you can control it:

```java
@JsonProperty(value = "user_name", access = JsonProperty.Access.READ_ONLY)
private String userName;
```

- `READ_ONLY` → only for serialization (ignored during deserialization).
    
- `WRITE_ONLY` → only for deserialization (not included in JSON output).
    

Example:

```java
@JsonProperty(access = JsonProperty.Access.WRITE_ONLY)
private String password; // Can be accepted in JSON input, but not returned in output
```

---

## ✅ **5. When to Use It?**

✔ When your **Java field naming** (`camelCase`) differs from the **JSON naming** (`snake_case`).  
✔ When you want to **hide/write-only/read-only** a field (alternative to `@JsonIgnore`).  
✔ When working with **external APIs** that expect specific field names.

---

## ✅ **6. Related Annotations**

|Annotation|Purpose|
|---|---|
|**`@JsonIgnore`**|Excludes a field completely from JSON serialization/deserialization.|
|**`@JsonInclude`**|Controls when to include (e.g., only non-null).|
|**`@JsonAlias`**|Accept multiple JSON property names for deserialization.|
|**`@JsonFormat`**|Format dates/numbers.|

---

Would you like me to show you:  
✅ **a working Spring Boot REST API example using @JsonProperty, @JsonIgnore, @JsonInclude together?**  
✅ **or a comparison table of @JsonProperty vs @JsonAlias vs @JsonIgnore?**