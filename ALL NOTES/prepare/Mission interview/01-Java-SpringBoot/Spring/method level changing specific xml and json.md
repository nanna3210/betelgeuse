---
notion_page_id: 3f5db6aa-17a8-8119-a1a9-da396095012e
---
Yes, exactly! In Spring MVC (and Spring Boot), you can explicitly declare which media types an endpoint **produces** (for responses) and **consumes** (for request bodies) using the `produces` and `consumes` parameters of `@RequestMapping`, `@GetMapping`, `@PostMapping`, etc.

---

## ✅ **1. What Are `produces` and `consumes`?**

### **`produces`**

- Declares what **media types** (MIME types) the method can return.
    
- Spring will check the client's `Accept` header to see if it matches.
    
- If the `Accept` header doesn’t match, Spring returns **406 Not Acceptable**.
    

### **`consumes`**

- Declares what **media types the method can accept in the request body** (`Content-Type`).
    
- If the client's `Content-Type` doesn’t match, Spring returns **415 Unsupported Media Type**.
    

---

## ✅ **2. Example**

### **Controller Example**

```java
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/user")
public class UserController {

    // JSON only
    @GetMapping(value = "/json", produces = "application/json")
    public User getUserAsJson() {
        return new User("John Doe", 30);
    }

    // XML only
    @GetMapping(value = "/xml", produces = "application/xml")
    public User getUserAsXml() {
        return new User("John Doe", 30);
    }

    // Accepts only JSON in the request body
    @PostMapping(value = "/create", consumes = "application/json", produces = "application/json")
    public User createUser(@RequestBody User user) {
        return user; // Just echoing back
    }
}
```

---

### **Testing**

1. **GET JSON**
    
    ```http
    GET /user/json
    Accept: application/json
    ```
    
    ✅ Returns JSON.  
    ❌ If you send `Accept: application/xml`, you get **406 Not Acceptable**.
    
2. **GET XML**
    
    ```http
    GET /user/xml
    Accept: application/xml
    ```
    
    ✅ Returns XML.  
    ❌ If you send `Accept: application/json`, you get **406 Not Acceptable**.
    
3. **POST JSON**
    
    ```http
    POST /user/create
    Content-Type: application/json
    Accept: application/json
    
    {
      "name": "Jane",
      "age": 25
    }
    ```
    
    ✅ Works.  
    ❌ If you send `Content-Type: application/xml`, you get **415 Unsupported Media Type**.
    

---

## ✅ **3. Do We Need `produces` and `consumes` If Spring Supports Content Negotiation?**

- **Not mandatory**: If you omit them, Spring will **auto-negotiate** based on the `Accept` and `Content-Type` headers.
    
- **Use when you want strict control** over which media types are supported.
    

For example:

- `/user` can return both JSON and XML if you don’t specify `produces`.
    
- `/user/xml` can be forced to always return XML using `produces = "application/xml"`.
    

---

## ✅ **4. Single Endpoint Supporting Both (Preferred Way)**

You don’t need two separate endpoints if you want to support both JSON & XML:

```java
@GetMapping(value = "/user", produces = {"application/json", "application/xml"})
public User getUser() {
    return new User("John Doe", 30);
}
```

✅ Now `/user` will return:

- JSON if `Accept: application/json`
    
- XML if `Accept: application/xml`
    

---

### 🔥 **Next**

Do you want me to show you **URL/parameter-based content negotiation** (e.g., `/user?format=xml`) or **how to make XML the default response without using produces**? Or should I show you **how Spring picks the best match when multiple `produces` are given**?