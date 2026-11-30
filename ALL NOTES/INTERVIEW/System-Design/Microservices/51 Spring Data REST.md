---
notion_page_id: 3f5db6aa-17a8-818c-a707-f01af02d4b4e
---
💯 Excellent question, Nanna — and this is _exactly_ where most developers hit the wall when using **Spring Data REST** for the first time.

Let’s go deep into this carefully 👇

---

## ⚙️ First — What Spring Data REST Is _Meant_ For

Spring Data REST is **designed to quickly expose CRUD APIs for your entities**  
— like a ready-made, auto-generated backend.

✅ It automatically creates:

- `/entities` endpoints
    
- GET / POST / PUT / PATCH / DELETE
    
- Pagination, sorting, and search
    
- HATEOAS hypermedia links
    

So for **simple data access** or **read/write APIs** — you can rely on it fully.  
But when you move toward **business logic**, **transactions**, **validation**, or **security**, things change.

---

## 🚫 Limitations: Why You _Can’t_ Do Everything in Spring Data REST

|Concern|Why It’s a Problem in Data REST|
|---|---|
|**Business Logic**|It bypasses the service layer. Repository methods are exposed directly — no space for custom logic.|
|**Validation**|Only basic validation (`@Valid`, `@NotNull`) works automatically. Complex validations (like “check stock before saving order”) need a service.|
|**Security / Authorization**|You can restrict endpoints, but not per-user business rules easily.|
|**Transactions Across Entities**|Since repositories work independently, you can’t coordinate multi-entity logic easily.|
|**Custom Responses**|You get HAL (HATEOAS) format only — no way to customize response body deeply.|
|**Custom Error Handling**|No built-in support for fine-grained error messages or exception translation.|

---

## 💡 So — What Can You Do?

There are **three approaches** you can use depending on your project size 👇

---

### 🟢 **Option 1: Use Spring Data REST Alone (Simple CRUD APIs)**

Use it for very basic CRUD needs like:

- Admin dashboards
    
- Internal microservices
    
- Data catalog APIs
    

Example:

```java
@RepositoryRestResource(path = "products")
public interface ProductRepository extends JpaRepository<Product, Long> {
}
```

No service layer — the repository itself acts as API.  
➡️ Fast, clean, automatic — but **limited** in control.

---

### 🟡 **Option 2: Extend Spring Data REST with Event Handlers (for business logic)**

You can hook into repository lifecycle events like `beforeSave`, `afterSave`, etc.

Example:

```java
@Component
@RepositoryEventHandler(Product.class)
public class ProductEventHandler {

    @HandleBeforeSave
    public void handleBeforeSave(Product product) {
        if (product.getPrice() < 0) {
            throw new IllegalArgumentException("Price cannot be negative!");
        }
        product.setUpdatedAt(LocalDateTime.now());
    }

    @HandleAfterCreate
    public void handleAfterCreate(Product product) {
        System.out.println("New product created: " + product.getName());
    }
}
```

👉 Register it with:

```java
@Configuration
public class RestConfig extends RepositoryRestConfigurerAdapter {
    @Override
    public void configureRepositoryRestConfiguration(RepositoryRestConfiguration config) {
        config.exposeIdsFor(Product.class);
    }
}
```

✅ You can now inject your service class inside `ProductEventHandler` to add logic indirectly.  
This is a **good compromise** between automation and control.

---

### 🔴 **Option 3: Use Traditional Service + Controller (Recommended for Real Projects)**

In most **production-grade applications**, developers **disable Spring Data REST** and expose their own REST controllers.

Because then you can:

- Add **business logic** in the `@Service` layer
    
- Implement **transactions** using `@Transactional`
    
- Do **custom validations**
    
- Return **custom DTOs** or **response formats**
    
- Apply **role-based access control**
    

Example:

```java
@Service
public class ProductService {
    private final ProductRepository productRepo;

    public ProductService(ProductRepository productRepo) {
        this.productRepo = productRepo;
    }

    public Product saveProduct(Product product) {
        if (product.getPrice() < 0) {
            throw new IllegalArgumentException("Invalid price!");
        }
        return productRepo.save(product);
    }
}

@RestController
@RequestMapping("/api/products")
public class ProductController {
    private final ProductService productService;

    public ProductController(ProductService productService) {
        this.productService = productService;
    }

    @PostMapping
    public ResponseEntity<Product> createProduct(@RequestBody Product product) {
        return ResponseEntity.ok(productService.saveProduct(product));
    }
}
```

➡️ You have **full control**, but you lose the auto-generated HATEOAS and auto discovery features.

---

## 🧠 Rule of Thumb

|Use Case|Best Approach|
|---|---|
|Rapid prototyping, CRUD admin panel|✅ Spring Data REST|
|Light logic (simple validation, side effects)|⚙️ Spring Data REST + EventHandlers|
|Real-world application with business rules|🧱 Spring MVC + Service Layer|

---

## 🚀 Bonus: You Can Mix Both!

Many developers use **Spring Data REST for some entities** (like `User`, `Category`, `Tag`)  
and **custom controllers for complex domains** (like `Order`, `Payment`, `Booking`).

This hybrid setup gives:

- ✅ Speed of auto endpoints
    
- ✅ Power of service logic
    
- ✅ Consistent API structure
    

---

## 💬 Summary

|Concept|Spring Data REST|Traditional REST (Controller + Service)|
|---|---|---|
|CRUD Endpoints|Auto-generated|Manual|
|Business Logic|Limited|Full control|
|Custom Response|Hard|Easy|
|Validation|Basic|Advanced|
|Transaction Management|No|Yes|
|When to Use|Quick internal tools, prototyping|Production-grade apps|

---

So, Nanna 🌷 —  
👉 if you’re building something like your **movie booking system or logistic app**,  
you **should not rely fully** on Spring Data REST.  
Use **Controller + Service**, but you can still learn Data REST for **internal admin APIs** or **microservice quick endpoints**.

---

Would you like me to show an example where **Spring Data REST and a custom Service class work together using event handlers** (so you can inject logic while keeping auto endpoints)?