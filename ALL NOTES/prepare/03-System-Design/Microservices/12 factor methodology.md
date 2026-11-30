---
notion_page_id: 3f5db6aa-17a8-813c-817e-fcbc52e80a54
---
Great question 👍 Let’s go step by step.

---

## 🔹 The **12-Factor App Methodology**

The **12-Factor methodology** was introduced by developers at **Heroku**.  
It provides a set of **best practices** for building **modern, cloud-ready applications**.

### ✅ The 12 Factors

1. **Codebase** – One codebase tracked in version control, many deploys.
    
2. **Dependencies** – Explicitly declare and isolate dependencies.
    
3. **Config** – Store configuration in the environment, not in code.
    
4. **Backing services** – Treat backing services (DB, cache, queue) as attached resources.
    
5. **Build, release, run** – Strict separation between build, release, and run stages.
    
6. **Processes** – Run the app as stateless processes.
    
7. **Port binding** – Export services via port binding (not relying on a web server injection).
    
8. **Concurrency** – Scale out via the process model.
    
9. **Disposability** – Fast startup and graceful shutdown.
    
10. **Dev/prod parity** – Keep development, staging, and production as similar as possible.
    
11. **Logs** – Treat logs as event streams.
    
12. **Admin processes** – Run admin/management tasks as one-off processes.
    

---

## 🔹 The **15-Factor App Methodology**

The **15-Factor** is an **extension** of the 12-Factor methodology, adding new principles to address **modern cloud-native challenges** like **security, API management, and telemetry**.

### ✅ The Additional 3 Factors

13. **API First** – Design APIs as first-class citizens. Everything should be consumable via an API.
    
14. **Telemetry** – Build in monitoring, tracing, and metrics for observability.
    
15. **Security** – Apply security at every stage (code, data, pipeline, runtime).
    

---

## 🔹 Quick Comparison

|Aspect|12-Factor App|15-Factor App|
|---|---|---|
|Origin|Created by Heroku (2011)|Extended by the community (around 2017+)|
|Focus|Making apps cloud-ready (scalable, portable, simple)|Extends cloud-native principles with APIs, observability, and security|
|Factors|12 (config, logs, processes, etc.)|15 (adds API-first, Telemetry, Security)|
|Best for|SaaS & cloud-hosted apps|Modern cloud-native, microservices, Kubernetes apps|

---

👉 **In short:**

- The **12-Factor methodology** is the classic guideline for SaaS/cloud apps.
    
- The **15-Factor methodology** adapts it for today’s **cloud-native microservices world** with **API-first, observability, and security**.
    

---

Would you like me to also make a **Mermaid diagram showing 12 vs 15 factors** (like a grouped list with highlights on the extra 3)?