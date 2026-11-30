---
notion_page_id: 3f5db6aa-17a8-81ca-88e6-e3d5d46627fc
---
Got it 👍 — you’re asking about **Eureka’s Self-Preservation Mode**. This is an important concept in Spring Cloud Netflix Eureka that affects how your service registry behaves when it experiences network issues or mass service deregistration.

---

### 🔹 What Self-Preservation Mode Is

Self-preservation mode is **a safety mechanism in Eureka Server** designed to prevent accidental mass deregistration of services when there’s a network issue or temporary heartbeat loss.

- By default, **Eureka expects each service instance to send a heartbeat every 30 seconds** (configurable).
    
- If the server stops receiving heartbeats from a large percentage of services at once, Eureka assumes there’s a **network partition** or problem — not that all instances actually went down.
    
- In this case, Eureka enters **Self-Preservation Mode** and **stops expiring instances from its registry**.
    
    - This keeps the registry “frozen” with the existing service instances, so clients can still try to use them.
        
    - When things recover, heartbeats resume and the registry corrects itself.
        

---

### 🔹 When It Triggers

By default, if **less than 85% of the expected heartbeats arrive** in a given time window, Eureka enables self-preservation.

- This threshold is configurable with:
    
    ```yaml
    eureka:
      server:
        renewalPercentThreshold: 0.85
    ```
    
    (This means <85% heartbeats triggers it.)
    

---

### 🔹 Pros & Cons

|**Pros**|**Cons**|
|---|---|
|Prevents mass eviction during temporary network issues.|Dead instances might remain “stale” in the registry, causing clients to call downed services.|
|Helps during cluster partitions.|You might need to manually clear instances if they’re truly gone.|

---

### 🔹 How to Disable It

If you prefer Eureka to **immediately remove** instances when heartbeats stop (no self-preservation), you can disable it:

```yaml
eureka:
  server:
    enable-self-preservation: false
```

⚠️ **Caution**: This can cause cascading failures if your network blips.

---

### 🔹 How to Check if It’s Active

The **Eureka Dashboard** ([http://localhost:8761](http://localhost:8761/) by default) shows:  
`(Self-preservation mode is ON)` in the top-right corner when it’s active.

---

### 🔹 Common Configurations

```yaml
eureka:
  server:
    enable-self-preservation: false        # Disable self-preservation
    renewal-percent-threshold: 0.5         # Change the threshold
    eviction-interval-timer-in-ms: 5000    # Check interval for evictions
```

---

Would you like me to also explain **how Eureka decides which instances to evict** when self-preservation is off? (It’s tied to the `leaseExpirationDurationInSeconds` & `eviction-interval-timer-in-ms` configs.)