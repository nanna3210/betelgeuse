---
notion_page_id: 3f5db6aa-17a8-817e-81de-db137d4f1d6e
---
Great question! You’re asking about **ways to control which fields get exposed in Spring Boot responses (serialization)**.

Here’s a **complete list of options** (including `@InitBinder`, DTO, `@JsonIgnore`, `transient`, and more):

---

## ✅ **1. @JsonIgnore (Most Common)**

- **Annotation:** `@JsonIgnore`
    
- **Effect:** Jackson skips this field during JSON serialization (and deserialization).
    

```java
public class User {
    private String name;

    @JsonIgnore
    private String password; // Not exposed in JSON
}
```

✅ **Pros**: Simple, per-field control.  
❌ **Cons**: Static – can’t change per-request.

---

## ✅ **2. DTOs (Best Practice for APIs)**

- **Approach:** Create a **Data Transfer Object** with only the fields you want to expose.
    

```java
public class UserResponse {
    private String name;
    private String email; // No password field!
}
```

✅ **Pros**: Most secure, explicit, no risk of accidental exposure.  
❌ **Cons**: Requires additional classes and mapping.

---

## ✅ **3. @InitBinder (For Binding, Not Ideal for Output)**

- **`@InitBinder` with `setAllowedFields()`** can restrict which fields are bound **from the request**, not which fields are serialized in the response.
    

```java
@InitBinder
public void initBinder(WebDataBinder binder) {
    binder.setAllowedFields("name", "email");
}
```

✅ **Pros**: Good for **input security**, not for output.  
❌ **Cons**: Doesn’t control JSON output.

---

## ✅ **4. `transient` Keyword**

- **Java’s own transient modifier**: Jackson ignores `transient` fields by default.
    

```java
public class User {
    private String name;
    private transient String password; // Not serialized
}
```

✅ **Pros**: Works automatically with Jackson.  
❌ **Cons**: Also ignored for persistence (JPA won’t store it), which may not be desired.

---

## ✅ **5. @JsonIgnoreProperties**

- Class-level annotation to ignore multiple fields:
    

```java
@JsonIgnoreProperties({"password", "ssn"})
public class User {
    private String name;
    private String password;
    private String ssn;
}
```

✅ **Pros**: Cleaner if you have many fields to ignore.  
❌ **Cons**: Static, same issue as `@JsonIgnore`.

---

## ✅ **6. @JsonInclude**

- To exclude `null` or empty fields.
    

```java
@JsonInclude(JsonInclude.Include.NON_NULL)
public class User {
    private String name;
    private String email; // Will be ignored if null
}
```

✅ **Pros**: Useful to skip empty fields.  
❌ **Cons**: Not for sensitive-field hiding.

---

## ✅ **7. @JsonView (Dynamic Field Exposure)**

- **Best for exposing different fields in different scenarios**.
    

Define views:

```java
public class Views {
    public static class Public {}
    public static class Internal extends Public {}
}

public class User {
    @JsonView(Views.Public.class)
    private String name;

    @JsonView(Views.Internal.class)
    private String password;
}
```

Controller:

```java
@GetMapping("/user")
@JsonView(Views.Public.class)
public User getUser() {
    return new User("John", "secret");
}
```

✅ **Pros**: Dynamic control per endpoint.  
❌ **Cons**: Adds complexity.

---

## ✅ **8. @JsonFilter + MappingJacksonValue (Dynamic Filtering)**

- You can filter fields dynamically at runtime.
    

```java
@JsonFilter("userFilter")
public class User {
    private String name;
    private String email;
    private String password;
}
```

Controller:

```java
@GetMapping("/user")
public MappingJacksonValue getUser() {
    User user = new User("John", "john@mail.com", "secret");
    MappingJacksonValue wrapper = new MappingJacksonValue(user);

    SimpleBeanPropertyFilter filter =
        SimpleBeanPropertyFilter.filterOutAllExcept("name", "email");
    FilterProvider filters = new SimpleFilterProvider().addFilter("userFilter", filter);

    wrapper.setFilters(filters);
    return wrapper;
}
```

✅ **Pros**: Very flexible – dynamic per request.  
❌ **Cons**: More verbose.

---

## ✅ **9. Custom Serializers**

- Write a **custom Jackson serializer**:
    

```java
public class UserSerializer extends StdSerializer<User> {
    public void serialize(User user, JsonGenerator gen, SerializerProvider provider) throws IOException {
        gen.writeStartObject();
        gen.writeStringField("name", user.getName());
        gen.writeEndObject();
    }
}
```

Attach with `@JsonSerialize(using = UserSerializer.class)`.

✅ **Pros**: Full control.  
❌ **Cons**: More code.

---

## ✅ **10. Projections (If Using Spring Data JPA)**

If you’re fetching data from DB:

```java
public interface UserProjection {
    String getName();
    String getEmail();
}
```

Repository:

```java
List<UserProjection> findAllProjectedBy();
```

✅ **Pros**: Only selected fields fetched & returned.  
❌ **Cons**: Only works with Spring Data.

---

## ✅ **Summary Table**

|Approach|Dynamic?|Best For|
|---|---|---|
|`@JsonIgnore` / `transient`|❌ No|Simple static hiding|
|DTOs|❌ No|Best practice for APIs|
|@InitBinder|❌ No|Input binding only|
|`@JsonView`|✅ Yes|Different views per endpoint|
|`@JsonFilter` + `MappingJacksonValue`|✅ Yes|Runtime dynamic filtering|
|Custom Serializer|✅ Yes|Complex custom formatting|
|JPA Projections|❌ No|DB query optimization|

---

✅ **Recommended Best Practice Today:**

1. **DTOs** → for APIs (clean & secure).
    
2. **@JsonView** or **@JsonFilter** → if you need dynamic exposure per endpoint.
    
3. **@JsonIgnore** / `transient` → for quick one-off hiding.
    

---

🔥 **Do you want me to show you an example comparing:**  
✅ **`@JsonView` vs `@JsonFilter` (dynamic per endpoint)**,  
✅ or **how to mix DTO + @JsonView for ultimate flexibility**?  
Which one should I show?