---
notion_page_id: 3f5db6aa-17a8-8198-b83c-ee7a44baa516
---
Yes, you can **replace the default Jackson JSON converter with Gson** in Spring Boot (or Spring MVC) if you prefer Gson for JSON serialization/deserialization.

---

## ✅ **1. Why Replace Jackson with Gson?**

- **Gson** might be preferred for:
    
    - Lightweight JSON processing
        
    - Specific serialization rules (e.g., custom naming strategies)
        
    - Projects already using Gson extensively
        

By default, **Spring Boot uses Jackson** via `MappingJackson2HttpMessageConverter`.

---

## ✅ **2. Steps to Replace Jackson with Gson**

---

### **Step 1: Remove Jackson (Optional but Recommended)**

If you don’t need Jackson at all, exclude it from the classpath
```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-web</artifactId>
    <exclusions>
        <exclusion>
            <groupId>com.fasterxml.jackson.core</groupId>
            <artifactId>jackson-databind</artifactId>
        </exclusion>
    </exclusions>
</dependency>

<!-- Add Gson -->
<dependency>
    <groupId>com.google.code.gson</groupId>
    <artifactId>gson</artifactId>
</dependency>


```