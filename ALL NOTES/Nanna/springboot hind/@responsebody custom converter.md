---
notion_page_id: 3f5db6aa-17a8-8198-9eb9-f9109b816b4d
---
Yes, absolutely! Spring MVC (and Spring Boot) allows you to **register custom `HttpMessageConverter` beans** if you want to support additional formats (beyond JSON/XML) or customize the existing serialization/deserialization process.

---

## ✅ **What is `HttpMessageConverter`?**

- It is the core component responsible for **converting Java objects to HTTP responses** (`@ResponseBody`) and **parsing HTTP request bodies to Java objects** (`@RequestBody`).
    
- Spring provides many built-in converters (e.g., JSON via Jackson, XML via JAXB or Jackson XML, Strings, byte arrays, etc.).
    
- You can add **custom converters** for new formats (e.g., CSV, YAML, Protobuf, etc.) or customize existing ones.
    

---

## ✅ **1. Registering a Custom Converter**

### **Example: Custom CSV Converter**

Imagine you want `/user` to return CSV when the client sends `Accept: text/csv`.

---

### **Step 1: Create a CSV `HttpMessageConverter`**

```java
import org.springframework.http.HttpInputMessage;
import org.springframework.http.HttpOutputMessage;
import org.springframework.http.MediaType;
import org.springframework.http.converter.AbstractHttpMessageConverter;

import java.io.IOException;
import java.nio.charset.StandardCharsets;

public class CsvHttpMessageConverter extends AbstractHttpMessageConverter<User> {

    public CsvHttpMessageConverter() {
        super(new MediaType("text", "csv", StandardCharsets.UTF_8));
    }

    @Override
    protected boolean supports(Class<?> clazz) {
        return User.class.isAssignableFrom(clazz);
    }

    @Override
    protected User readInternal(Class<? extends User> clazz, HttpInputMessage inputMessage)
            throws IOException {
        // Example: "John Doe,30"
        String body = new String(inputMessage.getBody().readAllBytes(), StandardCharsets.UTF_8);
        String[] parts = body.split(",");
        return new User(parts[0], Integer.parseInt(parts[1]));
    }

    @Override
    protected void writeInternal(User user, HttpOutputMessage outputMessage)
            throws IOException {
        String csv = user.getName() + "," + user.getAge();
        outputMessage.getBody().write(csv.getBytes(StandardCharsets.UTF_8));
    }
}
```

---

### **Step 2: Register the Converter**

#### **Option 1: Spring Boot (Preferred)**

Simply declare it as a bean in a `@Configuration` class:

```java
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.converter.HttpMessageConverter;

import java.util.List;

@Configuration
public class WebConfig {

    @Bean
    public HttpMessageConverter<User> csvHttpMessageConverter() {
        return new CsvHttpMessageConverter();
    }
}
```

✅ **Spring Boot automatically adds it to the message converters list.**

---

#### **Option 2: Full Spring MVC (manual registration)**

If you want full control:

```java
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;
import org.springframework.http.converter.HttpMessageConverter;

import java.util.List;

@Configuration
public class WebConfig implements WebMvcConfigurer {

    @Override
    public void extendMessageConverters(List<HttpMessageConverter<?>> converters) {
        converters.add(new CsvHttpMessageConverter());
    }
}
```

---

### **Step 3: Controller**

```java
@GetMapping(value = "/user", produces = {"application/json", "application/xml", "text/csv"})
public User getUser() {
    return new User("John Doe", 30);
}
```

---

### **Step 4: Testing**

#### **Request CSV**

```
GET /user
Accept: text/csv
```

✅ Response:

```
John Doe,30
```

---

## ✅ **2. When to Use Custom Converters?**

✔ If you need **CSV, YAML, Protocol Buffers, Avro**, etc.  
✔ If you want **custom serialization rules** beyond Jackson.  
✔ If you need **legacy formats** that are not JSON/XML.

---

## ✅ **3. Built-in Converters You Can Customize**

Spring already has many converters:

- `MappingJackson2HttpMessageConverter` → JSON
    
- `MappingJackson2XmlHttpMessageConverter` → XML
    
- `StringHttpMessageConverter` → Plain text
    
- `ResourceHttpMessageConverter` → File downloads
    
- `ByteArrayHttpMessageConverter` → Binary streams
    

You can replace or configure these if needed.

---

🔹 **Do you want me to show you how to:**

✅ **Replace the default Jackson JSON converter with Gson?**  
✅ **Add YAML support with SnakeYAML?**  
✅ **Force your custom converter to have the highest priority (e.g., CSV before JSON)?**

Which one should I explain next?