---
notion_page_id: 3f5db6aa-17a8-819b-846a-dc47b5969d25
---
Yes, exactly! **Spring MVC** (and also **Spring Boot**) supports **content negotiation**, which allows the same endpoint to return different representations (e.g., **JSON**, **XML**, **HTML**, etc.) based on the `Accept` header provided by the client.

---

## ✅ **How Spring Content Negotiation Works**

1. **The Client sends an `Accept` header** in the HTTP request:
    
    - `Accept: application/json` → return JSON
        
    - `Accept: application/xml` → return XML
        
    - `Accept: text/html` → return HTML (if supported)
        
2. **Spring checks for available `HttpMessageConverters`**:
    
    - **Jackson** (`MappingJackson2HttpMessageConverter`) → JSON
        
    - **JAXB or Jackson XML** (`Jaxb2RootElementHttpMessageConverter` or `MappingJackson2XmlHttpMessageConverter`) → XML
        
3. **The Controller method stays the same**; Spring automatically serializes the response based on the `Accept` header.
    

---

## ✅ **Example**

### **1. Maven Dependencies**

Make sure you have these:

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-web</artifactId>
</dependency>

<!-- For XML support -->
<dependency>
    <groupId>com.fasterxml.jackson.dataformat</groupId>
    <artifactId>jackson-dataformat-xml</artifactId>
</dependency>
```

---

### **2. Model Class**

```java
import com.fasterxml.jackson.dataformat.xml.annotation.JacksonXmlRootElement;

@JacksonXmlRootElement(localName = "user")  // For XML root element
public class User {
    private String name;
    private int age;

    // Constructors, getters, setters
}
```

_(You can also use JAXB `@XmlRootElement` if you prefer.)_

---

### **3. Controller**

```java
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class UserController {

    @GetMapping("/user")
    public User getUser() {
        return new User("John Doe", 30);
    }
}
```

---

### **4. How to Test**

- **Request JSON:**
    

```http
GET /user HTTP/1.1
Host: localhost:8080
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

- **Request XML:**
    

```http
GET /user HTTP/1.1
Host: localhost:8080
Accept: application/xml
```

✅ Response:

```xml
<user>
  <name>John Doe</name>
  <age>30</age>
</user>
```

---

### ✅ **Setting a Default Format**

If the client does not specify an `Accept` header, Spring will:

- Default to JSON (if Jackson JSON is on the classpath)
    
- But you can change the default in `application.properties`:
    

```properties
spring.mvc.contentnegotiation.favor-parameter=true
spring.mvc.contentnegotiation.default-content-type=application/xml
```

This makes XML the default.

---

## 🔹 **Next Steps**

Do you also want me to show you:

✅ How to **force XML as default always** (even if no `Accept`)?  
✅ How to use **URL parameter-based content negotiation** (e.g., `/user?format=xml`)?  
✅ Or how to **produce both JSON & XML explicitly with `@RequestMapping(produces=...)`**?

Which one should I show?