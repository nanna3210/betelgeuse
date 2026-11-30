---
notion_page_id: 3f5db6aa-17a8-8187-827b-faa900b4e3de
---
Perfect 👍 You’ve got the **15-Factor App methodology** (an extension of the 12-Factor App, adapted for **cloud-native** applications). Let’s go step by step.

---

# 🌐 **15-Factor App – Explanation**

### 1. **One Codebase, One Application**

- A single codebase tracked in version control.
    
- Multiple deploys (dev, staging, prod).
    

### 2. **API First**

- Design APIs before implementation.
    
- Ensures integration readiness and contract clarity.
    

### 3. **Dependency Management**

- Explicitly declare and isolate dependencies.
    
- Example: `package.json`, `pom.xml`, `requirements.txt`.
    

### 4. **Design, Build, Release, Run**

- Separate stages → reproducible artifacts.
    
- Build (compile/package) → Release (config + build) → Run (execution).
    

### 5. **Configuration, Credentials & Code**

- Store config in environment, not in code.
    
- Keep credentials (secrets) separate & secure.
    

### 6. **Logs**

- Treat logs as event streams.
    
- Send logs to central log management (ELK, Loki).
    

### 7. **Disposability**

- Fast startup, graceful shutdown.
    
- Enables elasticity in cloud environments.
    

### 8. **Backing Services**

- Treat databases, queues, caches, APIs as attached resources.
    
- Swappable without code changes.
    

### 9. **Environment Parity**

- Keep dev, staging, and production as similar as possible.
    
- Reduces surprises when deploying.
    

### 10. **Administrative Processes**

- Run management tasks (migrations, scripts) as one-off processes.
    

### 11. **Port Binding**

- Self-contained app exposing services via a port.
    
- No dependency on external web servers.
    

### 12. **Stateless Processes**

- Processes should be stateless and share nothing.
    
- State goes into backing services (DB, cache).
    

### 13. **Concurrency**

- Scale out by running multiple process instances.
    
- Horizontal scaling via Kubernetes/Docker.
    

### 14. **Telemetry**

- Collect metrics, monitoring, tracing.
    
- Observability is key for cloud-native systems.
    

### 15. **Authentication & Authorization**

- Secure the app with proper access control.
    
- Implement RBAC, OAuth2, JWT.
    

---

# 📊 **Mermaid Diagram – 15 Factors**

```mermaid
flowchart TD
    subgraph "15-Factor App"
        F1[One Codebase, One Application]
        F2[API First]
        F3[Dependency Management]
        F4[Design, Build, Release, Run]
        F5[Config, Credentials & Code]
        F6[Logs]
        F7[Disposability]
        F8[Backing Services]
        F9[Environment Parity]
        F10[Administrative Processes]
        F11[Port Binding]
        F12[Stateless Processes]
        F13[Concurrency]
        F14[Telemetry]
        F15[Authentication & Authorization]
    end

    F1 --> F2 --> F3 --> F4 --> F5 --> F6 --> F7 --> F8 --> F9 --> F10 --> F11 --> F12 --> F13 --> F14 --> F15

```

---

✅ **Summary:**

- The **12-Factor App** is the **foundation**.
    
- The **15-Factor App** adds **API First, Telemetry, and Security (Auth)** → making it truly **cloud-native**.
    

---

Would you like me to also prepare a **side-by-side comparison diagram (12 vs 15)** so you can see exactly what’s **added in the extended model**?