---
notion_page_id: 3f5db6aa-17a8-81e2-82a6-fc0b408b5032
---
Great question! Here's a clear breakdown:

---

### ❓ **Does having 100 pointcuts in Spring AOP cause latency?**

✅ **No significant performance impact at runtime** — **if** used **wisely** and you're using **Spring AOP (proxy-based AOP)**.

But let’s go deeper:

---

## 🔍 1. **Spring AOP (Proxy-based)**

Spring AOP uses **proxies**, and it **only applies pointcuts to Spring-managed beans**.

### ✅ Pros:

- Lightweight — only methods of proxied beans are intercepted.
    
- Pointcuts are matched **once during application startup**.
    
- Once matched, **proxy dispatch is fast**.
    

### ⚠️ Considerations:

- If you define **100+ pointcuts**, they are evaluated **at startup**, not per method call.
    
- If pointcut expressions are **complex (regex-heavy or deep packages)**, startup time may slightly increase.
    
- But **no meaningful runtime latency** unless you're doing heavy logic **inside the advice**.
    

---

## 🔍 2. **AspectJ (compile-time or load-time weaving)**

If you use full **AspectJ (not proxy-based)** — e.g., via `aspectj-maven-plugin` or LTW (load-time weaving) — **yes**, performance can degrade with many pointcuts due to class weaving overhead.

But Spring Boot doesn't use this by default.

---

## ✅ Best Practices

|Tip|Reason|
|---|---|
|Keep pointcut expressions **simple**|Faster startup, easier maintenance|
|Use `@Around`, `@Before` selectively|Advice logic adds more overhead than the pointcut itself|
|Avoid too many **redundant** or **overlapping pointcuts**|Cleaner logic, avoids conflict|
|Profile startup if you're seeing delays|Spring startup logs show bean creation time|

---

### 💡 TL;DR

- **100 pointcuts in Spring AOP ≠ latency issue** at runtime.
    
- Watch for **startup overhead**, **advice complexity**, and **overlapping pointcuts**.
    
- Only use **AspectJ** weaving when needed — it has higher overhead than proxy-based AOP.
    

Would you like me to show a benchmark comparison or give performance tuning tips for AOP-heavy projects?