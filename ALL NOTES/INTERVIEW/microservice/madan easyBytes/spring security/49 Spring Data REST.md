---
notion_page_id: 3f5db6aa-17a8-81d0-9eb4-d420c6244c15
---

Perfect 😎 — here’s a **comprehensive, beginner-friendly tutorial on Spring Data REST** — written in a way that helps you understand _how it works, why it exists, and how to use it practically._

---

# 🧠 What Is Spring Data REST?

Spring Data REST is a **Spring project that automatically exposes your Spring Data repositories as RESTful web services** — _without writing a controller manually._

It works with:

- Spring Data JPA
    
- Spring Data MongoDB
    
- Spring Data Neo4j
    
- and others.
    

In short:

> 💬 You create an Entity and a Repository — and you automatically get a REST API for CRUD operations!

---

## 🏗️ 1. Add Dependencies

In your `pom.xml`:

```xml
<dependencies>
    <!-- Spring Web (optional, for debugging endpoints) -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-web</artifactId>
    </dependency>

    <!-- Spring Data JPA -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-data-jpa</artifactId>
    </dependency>

    <!-- Spring Data REST -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-data-rest</artifactId>
    </dependency>

    <!-- Database Driver -->
    <dependency>
        <groupId>com.mysql</groupId>
        <artifactId>mysql-connector-j</artifactId>
        <scope>runtime</scope>
    </dependency>
</dependencies>
```

---

## ⚙️ 2. Database Configuration

In `application.yml`:

```yaml
spring:
  datasource:
    url: jdbc:mysql://localhost:3306/rest_demo?createDatabaseIfNotExist=true&useSSL=false
    username: root
    password: nanna32100
    driver-class-name: com.mysql.cj.jdbc.Driver

  jpa:
    hibernate:
      ddl-auto: update
    show-sql: true
```

---

## 🧩 3. Create an Entity

```java
package com.example.demo.entity;

import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import lombok.Data;

@Entity
@Data
public class Product {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String name;
    private Double price;
    private String category;
}
```

---

## 🗂️ 4. Create a Repository

Here’s the magic part 👇  
You don’t write any controller.  
You just create a repository interface:

```java
package com.example.demo.repository;

import com.example.demo.entity.Product;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.rest.core.annotation.RepositoryRestResource;

@RepositoryRestResource(path = "products")
public interface ProductRepository extends JpaRepository<Product, Long> {
}
```

That’s it. 🚀

---

## 🌐 5. Run the Application

When you start your Spring Boot app, visit:

```
http://localhost:8080/
```

You’ll see a **HAL browser-style response** like this:

```json
{
  "_links": {
    "products": {
      "href": "http://localhost:8080/products"
    },
    "profile": {
      "href": "http://localhost:8080/profile"
    }
  }
}
```

---

## 🧭 6. Endpoints Automatically Exposed

|HTTP Method|Endpoint|Description|
|---|---|---|
|`GET`|`/products`|Get all products|
|`GET`|`/products/{id}`|Get product by ID|
|`POST`|`/products`|Create new product|
|`PUT`|`/products/{id}`|Replace entire product|
|`PATCH`|`/products/{id}`|Update partially|
|`DELETE`|`/products/{id}`|Delete product|

### Example `POST` Request

```json
{
  "name": "Laptop",
  "price": 75000,
  "category": "Electronics"
}
```

---

## ⚙️ 7. Customizing REST Behavior

You can customize Spring Data REST behavior:

### (a) Change Base Path

```yaml
spring:
  data:
    rest:
      base-path: /api
```

Now all endpoints will be under `/api`, e.g. `/api/products`.

---

### (b) Expose Specific Repository Methods

You can restrict which HTTP methods are allowed:

```java
@RepositoryRestResource(path = "products")
public interface ProductRepository extends JpaRepository<Product, Long> {

    @Override
    @RestResource(exported = true)
    List<Product> findAll();

    @Override
    @RestResource(exported = false)
    void deleteById(Long id);
}
```

Here, `deleteById` is disabled for external access.

---

### (c) Custom Queries

You can also define queries:

```java
List<Product> findByCategory(@Param("category") String category);
```

Accessible via:

```
GET /products/search/findByCategory?category=Electronics
```

---

## 🔒 8. Add Security (Optional)

Spring Data REST can work with Spring Security:

```java
@Configuration
@EnableWebSecurity
public class SecurityConfig {

    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
        http
            .authorizeHttpRequests(auth -> auth
                .requestMatchers(HttpMethod.GET, "/products/**").permitAll()
                .anyRequest().authenticated()
            )
            .httpBasic(Customizer.withDefaults());
        return http.build();
    }
}
```

---

## 🧱 9. Add a Custom Controller (If Needed)

If you want a custom endpoint alongside auto REST:

```java
@RestController
@RequestMapping("/custom")
public class ProductController {
    @GetMapping("/hello")
    public String sayHello() {
        return "Hello from custom controller!";
    }
}
```

Now both `/products` and `/custom/hello` exist in the same app.

---

## 🧾 10. Advantages of Spring Data REST

✅ No need to write controller/service manually  
✅ Auto-implements CRUD  
✅ Supports HAL/HATEOAS out of the box  
✅ Supports paging and sorting (`/products?page=0&size=5&sort=price,desc`)  
✅ Easy integration with frontends and microservices

---

## ⚠️ When _Not_ to Use It

❌ If you need **complex business logic**  
❌ If you need **custom validation or transformation**  
❌ If you want **fine-grained security**  
In such cases, use **Spring Web (Controller + Service)** instead.

---

Would you like me to show a **real working example project structure (with controller + data-rest + JPA)** next — so you can run it in IntelliJ or VS Code directly?