---
notion_page_id: 3f5db6aa-17a8-816c-9f30-ecde67052d45
---
Great move, Nav — let’s master **cache monitoring & debugging**. This is what separates a developer who “uses caching” from one who can **operate caching fearlessly in production**.

---

## 🔍 Monitoring Tools

- **Spring Boot Actuator**
    
    - Exposes cache metrics via `/actuator/metrics`.
    - Key metrics: `cache.gets`, `cache.puts`, `cache.evictions`, `cache.hit.ratio`.
    - Example:
        
        ```
        GET /actuator/metrics/cache.gets?tag=cache=loanEligibility
        ```
        
        → Shows how many times the cache was accessed.
- **Redis CLI**
    
    - `INFO stats` → shows hits, misses, evictions.
    - `MONITOR` → live stream of Redis operations.
    - `KEYS loanEligibility*` → see cached entries.
- **Micrometer + Prometheus**
    
    - Export cache metrics to Prometheus.
    - Visualize hit/miss ratio in Grafana dashboards.

---

## 🛠️ Debugging Strategies

- **Enable cache logging**
    
    - Add `logging.level.org.springframework.cache=DEBUG` in `application.properties`.
    - See when cache is hit/missed/evicted.
- **Actuator health checks**
    
    - `/actuator/health` can include cache health indicators.
- **Manual inspection**
    
    - Inject `CacheManager` and inspect entries programmatically.

```java
@Autowired
private CacheManager cacheManager;

public void printCacheEntries() {
    Cache cache = cacheManager.getCache("loanEligibility");
    // Inspect cache entries (depends on provider)
}
```

---

## 🖼️ Mermaid Diagram: Monitoring Flow

```mermaid
flowchart TD
    A[Application Cache Layer] --> B[Spring Boot Actuator Metrics]
    A --> C[Redis CLI Stats]
    A --> D[Prometheus Exporter]
    B --> E[Developer checks /actuator/metrics]
    C --> F[Ops team monitors Redis hits/misses]
    D --> G[Grafana Dashboard visualizes cache performance]
```

---

## 🎯 Interview Angle

If asked _“How do you monitor and debug caching in production?”_, you can say:

> “I use Spring Boot Actuator to expose cache metrics like hits, misses, and evictions. For Redis, I monitor with `INFO stats` and Prometheus/Grafana dashboards. I also enable DEBUG logging for Spring’s cache abstraction to trace cache behavior. This gives me visibility into cache performance and helps debug stale or missing entries.”

---

## 🚀 Next Step

We’ve now covered **monitoring & debugging**. Next, we can move into **real‑world scenarios** — like caching **REST API responses** or **session/security data**.

👉 Shall I show you how to **apply caching to REST API responses in a banking/insurance system** next?