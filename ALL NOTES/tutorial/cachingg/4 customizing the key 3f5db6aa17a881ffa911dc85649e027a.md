# 4 customizing the key

Alright Nav, let’s make Redis cache keys more **descriptive and human‑readable** so debugging in Redis CLI is easier. By default, Spring Boot uses the format `cacheName::key`. You can customize this with a **KeyGenerator** or by building your own key expressions.

---

## ⚙️ Option 1: Custom KeyGenerator Bean

**`RedisConfig.java`**

```java
@Configuration
public class RedisConfig {

    @Bean
    public KeyGenerator customKeyGenerator() {
        return (target, method, params) -> {
            // Example: products:Nav:1
            String className = target.getClass().getSimpleName();
            String methodName = method.getName();
            String paramString = Arrays.stream(params)
                                       .map(String::valueOf)
                                       .collect(Collectors.joining(":"));
            return className + ":" + methodName + ":" + paramString;
        };
    }
}
```

### Usage

```java
@Cacheable(value = "products", keyGenerator = "customKeyGenerator")
public Product getProduct(Long id) {
    return new Product(id, "Laptop", 75000.0);
}
```

👉 Redis key will look like:

```
products:UserServiceImpl:getProduct:1
```

---

## ⚙️ Option 2: SpEL Key Expressions

You can directly control the key with Spring Expression Language (SpEL):

```java
@Cacheable(value = "products", key = "'products:' + #id")
public Product getProduct(Long id) {
    return new Product(id, "Laptop", 75000.0);
}
```

👉 Redis key will look like:

```
products:1
```

Or more descriptive:

```java
@Cacheable(value = "products", key = "'products:' + #user.name + ':' + #id")
public Product getProduct(Long id, User user) { ... }
```

👉 Redis key will look like:

```
products:Nav:1
```

---

## 📊 Diagram

```mermaid
flowchart TD
    A[Spring Cache Abstraction] --> B[RedisCacheManager]
    B --> C[products:1]
    B --> D[customers:Nav:42]
    B --> E[orders:OrderService:getOrder:99]
```

---

## ✅ Benefits

- Easier debugging in Redis CLI (`keys *` shows meaningful names).
- Avoids collisions between different services.
- Lets you encode business context (like user name, tenant, or method).

---

Would you like me to show you a **real Redis CLI session** where we insert a product, then inspect the custom key (`products:Nav:1`) with `get` and `ttl`, so you can see the exact stored JSON value?