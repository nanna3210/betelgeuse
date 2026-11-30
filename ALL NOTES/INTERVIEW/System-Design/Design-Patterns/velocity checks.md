---
notion_page_id: 3f5db6aa-17a8-8130-8ad5-eee918172c66
---
Implementing **velocity checks** in your system means building rules that measure the _rate of user actions_ and flagging or blocking suspiciously fast activity. You can do this either inside your **Spring Boot microservice** or at the **API Gateway layer (KrakenD)**. Let’s break down both approaches:

---

## 🛠️ Implementation in Spring Boot

### 1. Track User Actions

- Use an in-memory store (like **ConcurrentHashMap**) or distributed cache (**Redis**) to record timestamps of user actions.
- Key = user ID or session ID, Value = list of timestamps.

### 2. Apply Velocity Rules

- Example: No more than **5 transactions per minute**.
- Pseudocode:

```java
public boolean isAllowed(String userId) {
    List<Long> timestamps = redis.get(userId);
    long now = System.currentTimeMillis();

    // Keep only last 60 seconds
    timestamps.removeIf(ts -> ts < now - 60000);

    if (timestamps.size() >= 5) {
        return false; // velocity violation
    }

    timestamps.add(now);
    redis.set(userId, timestamps);
    return true;
}
```

### 3. Integrate with Filters

- Add a **Spring Boot filter/interceptor** that checks velocity before processing requests.
- If violation → return `429 Too Many Requests` or custom fraud error.

---

## 🛠️ Implementation in KrakenD (Gateway Level)

KrakenD supports **rate limiting and JWT validation** out of the box. You can configure velocity checks as part of its `extra_config`.

### Example `krakend.json`

```json
{
  "version": 3,
  "name": "Gateway",
  "port": 8080,
  "extra_config": {
    "qos/ratelimit": {
      "max_rate": 5,
      "client_max_rate": 3,
      "strategy": "ip",
      "every": "60s"
    }
  },
  "endpoints": [
    {
      "endpoint": "/api/payments",
      "backend": [
        { "url_pattern": "/payments", "host": ["http://localhost:8081"] }
      ]
    }
  ]
}
```

- **`max_rate`**: Global limit (e.g., 5 requests/min).
- **`client_max_rate`**: Per-client limit.
- **`strategy`**: Can be `ip` or `header` (e.g., user ID).
- **`every`**: Time window.

This way, KrakenD blocks suspiciously fast requests before they reach your Spring Boot service.

---

## 📊 Comparison

|Approach|Pros|Cons|
|---|---|---|
|**Spring Boot**|Fine-grained, custom rules|Adds complexity inside services|
|**KrakenD**|Centralized, easy config|Limited to gateway-level checks|

---

## ✅ Best Practice

- Use **KrakenD for coarse-grained velocity checks** (e.g., per IP, per token).
- Use **Spring Boot for fine-grained business rules** (e.g., per user account, per transaction type).
- Combine with **logging + monitoring** (ELK, Prometheus, OpenTelemetry) to detect patterns.

---

Would you like me to draft a **ready-to-use Spring Boot interceptor class** that enforces velocity checks (plug-and-play code), or a **KrakenD config template** for fraud detection at the gateway?