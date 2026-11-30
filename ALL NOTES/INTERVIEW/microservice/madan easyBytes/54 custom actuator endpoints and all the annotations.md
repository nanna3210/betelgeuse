---
notion_page_id: 3f5db6aa-17a8-81d3-b428-ff73679a8394
---
Got it 👍 You want to **write your own custom Actuator endpoints** and understand all the annotations used in Spring Boot Actuator for that. Let’s go step by step.

---

# 🔹 Actuator Endpoint Annotations

Spring Boot Actuator provides a set of annotations to expose **custom endpoints** (in addition to built-in ones like `/actuator/health`, `/actuator/info`, etc.).

Here are the main annotations:

|Annotation|Description|
|---|---|
|`@Endpoint(id="name")`|Defines a custom endpoint. The `id` will be the URL path under `/actuator/{id}`|
|`@ReadOperation`|Exposes an HTTP `GET` operation (for reading data).|
|`@WriteOperation`|Exposes an HTTP `POST` operation (for modifying state).|
|`@DeleteOperation`|Exposes an HTTP `DELETE` operation (for deleting/resetting).|
|`@EndpointWebExtension`|Adds extra web-only behavior to an endpoint.|
|`@EndpointWebExtension(endpoint = MyEndpoint.class)`|Extends an existing endpoint with custom web ops.|

---

# 🔹 Example 1: Simple Custom Endpoint

```java
import org.springframework.boot.actuate.endpoint.annotation.Endpoint;
import org.springframework.boot.actuate.endpoint.annotation.ReadOperation;
import org.springframework.boot.actuate.endpoint.annotation.WriteOperation;
import org.springframework.stereotype.Component;

import java.util.HashMap;
import java.util.Map;

@Component
@Endpoint(id = "customInfo") // URL: /actuator/customInfo
public class CustomInfoEndpoint {

    private Map<String, Object> info = new HashMap<>();

    public CustomInfoEndpoint() {
        info.put("author", "Nanna");
        info.put("project", "Movie Ticket Booking System");
    }

    @ReadOperation  // GET /actuator/customInfo
    public Map<String, Object> customInfo() {
        return info;
    }

    @WriteOperation  // POST /actuator/customInfo
    public void updateInfo(String key, String value) {
        info.put(key, value);
    }
}
```

✅ How it works:

- `GET http://localhost:8080/actuator/customInfo` → returns the `info` map.
    
- `POST http://localhost:8080/actuator/customInfo?key=version&value=1.0` → updates the map.
    

---

# 🔹 Example 2: Endpoint with DELETE

```java
@Component
@Endpoint(id = "cacheManager")
public class CacheManagerEndpoint {

    private Map<String, String> cache = new HashMap<>();

    public CacheManagerEndpoint() {
        cache.put("session1", "active");
        cache.put("session2", "expired");
    }

    @ReadOperation
    public Map<String, String> getCache() {
        return cache;
    }

    @DeleteOperation // DELETE /actuator/cacheManager?key=session1
    public void clearCache(String key) {
        cache.remove(key);
    }
}
```

---

# 🔹 Example 3: Extending Existing Endpoint

If you want to **add extra behavior** to a built-in endpoint (like `health`), use `@EndpointWebExtension`.

```java
import org.springframework.boot.actuate.endpoint.annotation.EndpointWebExtension;
import org.springframework.boot.actuate.health.Health;
import org.springframework.boot.actuate.health.HealthEndpoint;
import org.springframework.web.bind.annotation.GetMapping;

@EndpointWebExtension(endpoint = HealthEndpoint.class)
public class CustomHealthWebExtension {

    private final HealthEndpoint delegate;

    public CustomHealthWebExtension(HealthEndpoint delegate) {
        this.delegate = delegate;
    }

    @ReadOperation
    public Health health() {
        Health health = delegate.health();
        return Health.status(health.getStatus())
                .withDetail("custom-check", "Everything is fine ✅")
                .build();
    }
}
```

✅ Adds custom details to `/actuator/health`.

---

# 🔹 Enable in `application.yml`

Make sure custom endpoints are exposed:

```yaml
management:
  endpoints:
    web:
      exposure:
        include: "*"   # or list: health, info, customInfo, cacheManager
```

---

# 🔹 Summary of Annotations

- `@Endpoint(id="...")` → define a new actuator endpoint.
    
- `@ReadOperation` → expose GET.
    
- `@WriteOperation` → expose POST/PUT.
    
- `@DeleteOperation` → expose DELETE.
    
- `@EndpointWebExtension(endpoint=...)` → extend existing endpoints.
    

---

👉 Do you want me to show an **advanced custom actuator endpoint** example where it integrates with your **Gateway routes** (like showing all registered routes dynamically)?