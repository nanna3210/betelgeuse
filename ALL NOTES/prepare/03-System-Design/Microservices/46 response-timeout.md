---
notion_page_id: 3f5db6aa-17a8-8105-a16b-e468a3d2cacf
---
Great question 🚀

The `response-timeout` property shows up in **Spring Cloud Gateway** and also in **Feign/Resilience4j configs**, but they have different meanings depending on where you use it.

---

### 1️⃣ In **Spring Cloud Gateway**

If you configure it under `spring.cloud.gateway.httpclient`, e.g.:

```yaml
spring:
  cloud:
    gateway:
      httpclient:
        connect-timeout: 2000   # 2s to establish TCP connection
        response-timeout: 5s    # 5s to wait for response
```

- `connect-timeout` → how long to wait to **open a TCP connection**.
    
- `response-timeout` → how long to wait for the **first byte of response** from downstream service.
    
- If you set `response-timeout = -1`, it means **no timeout (wait indefinitely)**.
    

⚠️ This is dangerous in production — if the downstream service hangs, your gateway will also hang until connection breaks.

---

### 2️⃣ In **Feign / OpenFeign Client**

Feign timeout is not `response-timeout` directly — instead you configure:

```yaml
feign:
  client:
    config:
      default:
        connectTimeout: 2000
        readTimeout: 5000
```

Here:

- `connectTimeout` → wait time for **TCP handshake**.
    
- `readTimeout` → wait time for **server response**.
    
- Setting `readTimeout = -1` would mean **wait forever**.
    

---

### ✅ Best Practice

- For Gateway:
    
    ```yaml
    response-timeout: 5s
    ```
    
    (never use `-1` unless you’re debugging).
    
- For Feign:
    
    ```yaml
    readTimeout: 5000   # ms
    connectTimeout: 2000
    ```
    

That way your services fail fast and your **fallback (Resilience4j)** kicks in.

---

👉 Do you want me to show you how to combine this with **circuit breaker fallback** — so that if `response-timeout` is hit, it immediately switches to the Feign fallback?