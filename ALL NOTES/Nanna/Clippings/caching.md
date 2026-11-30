---
notion_page_id: 3f5db6aa-17a8-81bb-9764-e9cad82e35ae
---
## **🔹 Implementing Caching in Spring Boot**

Caching **improves performance** by storing frequently used data in memory, reducing database calls. In **Spring Boot**, caching can be implemented using:  
✅ **Spring Cache (with ConcurrentMap, Redis, Ehcache, Caffeine, etc.)**  
✅ **Hibernate Second-Level Cache**  
✅ **Custom caching solutions (e.g., Guava, Memcached, etc.)**

---

## **1️⃣ Using Spring Boot Cache (`@Cacheable`)**

Spring Boot provides built-in caching support with **`@Cacheable`**, **`@CachePut`**, and **`@CacheEvict`** annotations.

### **🛠️ Step 1: Enable Caching**

Add `@EnableCaching` in your main class.

```java
@SpringBootApplication
@EnableCaching
public class CacheExampleApplication {
    public static void main(String[] args) {
        SpringApplication.run(CacheExampleApplication.class, args);
    }
}
```

### **🛠️ Step 2: Add `@Cacheable` to a Method**

Use `@Cacheable` to store method results in cache.

```java
@Service
public class ProductService {

    @Cacheable(value = "products", key = "#id")
    public Product getProductById(Long id) {
        System.out.println("Fetching from DB...");
        return productRepository.findById(id).orElseThrow();
    }
}
```

**How it works?**

- First call: Fetches from DB and **caches the result**.
- Next call: Returns **cached data** (without hitting DB).

### **🛠️ Step 3: Clear Cache with `@CacheEvict`**

To remove an item from cache (e.g., after an update).

```java
@CacheEvict(value = "products", key = "#id")
public void updateProduct(Long id, Product newProduct) {
    productRepository.save(newProduct);
}
```

### **🛠️ Step 4: Force Cache Update with `@CachePut`**

If you want to **update** cache immediately.

```java
@CachePut(value = "products", key = "#product.id")
public Product updateProduct(Product product) {
    return productRepository.save(product);
}
```

---

## **2️⃣ Using Redis as a Cache Store**

**In-memory stores like Redis** are used for better performance and scalability.

### **🛠️ Step 1: Add Redis Dependency**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-redis</artifactId>
</dependency>
```

### **🛠️ Step 2: Configure Redis in `application.yml`**

```yaml
spring:
  cache:
    type: redis
  data:
    redis:
      host: localhost
      port: 6379
```

### **🛠️ Step 3: Use `@Cacheable` with Redis**

Redis will **store the cached values** instead of in-memory.

```java
@Cacheable(value = "products", key = "#id")
public Product getProductById(Long id) {
    return productRepository.findById(id).orElseThrow();
}
```

Now, Redis stores the cached product data, making retrieval faster.

---

## **3️⃣ Using Caffeine for High-Speed Local Caching**

Caffeine is a **high-performance Java caching library**.

### **🛠️ Step 1: Add Caffeine Dependency**

```xml
<dependency>
    <groupId>com.github.ben-manes.caffeine</groupId>
    <artifactId>caffeine</artifactId>
</dependency>
```

### **🛠️ Step 2: Configure Caffeine in `application.yml`**

```yaml
spring:
  cache:
    type: caffeine
    caffeine:
      spec: maximumSize=1000,expireAfterAccess=600s
```

### **🛠️ Step 3: Apply Caffeine Cache**

```java
@Cacheable(value = "products", key = "#id", cacheManager = "caffeineCacheManager")
public Product getProductById(Long id) {
    return productRepository.findById(id).orElseThrow();
}
```

---

## **4️⃣ Hibernate Second-Level Cache**

By default, Hibernate uses a **first-level cache** (session-based).  
To **enable a second-level cache**, configure **Ehcache or Redis**.

### **🛠️ Step 1: Add Hibernate Cache Dependency**

```xml
<dependency>
    <groupId>org.hibernate</groupId>
    <artifactId>hibernate-ehcache</artifactId>
</dependency>
```

### **🛠️ Step 2: Enable Hibernate Caching**

```java
@Entity
@Cache(usage = CacheConcurrencyStrategy.READ_WRITE)
public class Product {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    private String name;
}
```

Now, Hibernate caches entity data, reducing DB calls.

---

## **5️⃣ Comparing Different Caching Options**

|Caching Type|Use Case|Pros|Cons|
|---|---|---|---|
|**Spring Cache (`@Cacheable`)**|Simple caching for methods|Easy to use|In-memory (limited)|
|**Redis Cache**|Distributed caching|Scalable, fast|Requires Redis setup|
|**Caffeine Cache**|Fast local caching|Low latency|Not distributed|
|**Hibernate Second-Level Cache**|Database query caching|Reduces DB load|Complex setup|

---

## **🚀 Conclusion**

✅ **Use `@Cacheable`** for simple caching.  
✅ **Use Redis** for **distributed caching** (microservices).  
✅ **Use Caffeine** for **high-speed local caching**.  
✅ **Use Hibernate Second-Level Cache** for **JPA caching**.

Let me know if you need a **working example**! 🚀