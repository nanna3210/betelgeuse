---
notion_page_id: 3f5db6aa-17a8-810f-a6b2-ce129f2570e0
---
Perfect! Let’s go through **Factor 5: Build, Release, Run** in detail.

---

## 🔹 **Build, Release, Run (Factor 5)**

**Definition (12-Factor App):**

> “Strictly separate the **build**, **release**, and **run** stages of an application.”

This ensures **reproducibility, consistency, and safer deployments**.

---

### **Key Stages**

1. **Build Stage**
    
    - Converts your code into an **executable bundle**.
        
    - Includes compiling code, downloading dependencies, creating container images, etc.
        
    - Example:
        
        - Java: `mvn package` → `.jar` file
            
        - Node.js: `npm install` → `dist` folder
            
        - Containerized apps: `docker build -t myapp:1.0 .`
            
2. **Release Stage**
    
    - Combines the **build** with **environment-specific configuration** (like database URLs, API keys).
        
    - Generates a **release artifact** ready to be run in production.
        
    - Example:
        
        - Tag Docker image with version and environment variables
            
        - Helm chart deployment values for Kubernetes
            
3. **Run Stage**
    
    - The release artifact is **executed** as a process.
        
    - Runs in **production/staging environment**.
        
    - Example:
        
        - `docker run -e ENV=prod myapp:1.0`
            
        - Kubernetes Pod runs the container image
            

---

### **Why This Separation Matters**

|**Stage**|**Purpose / Benefit**|
|---|---|
|Build|Standardizes code + dependencies → reproducible artifact|
|Release|Combines build + config → ready to deploy safely|
|Run|Executes a predictable, tested artifact → reduces runtime errors|

**Without separation:**

- Developers might change config in production manually → unpredictable behavior
    
- Harder to reproduce bugs in dev/staging
    
- Risky deployments
    

---

### **Mermaid Diagram for Build → Release → Run**

```mermaid
flowchart LR
    Code[Source Code] --> Build[Build Stage: compile, package, containerize]
    Build --> Release[Release Stage: combine build + config for env]
    Release --> Run[Run Stage: execute in production / container / cloud]
```

✅ **Key Takeaway:**

- **Build = artifact**
    
- **Release = artifact + config**
    
- **Run = executing artifact**
    
- This separation makes apps **reproducible, consistent, and easier to deploy safely** — a core cloud-native practice.
    

---

If you want, I can continue with the **next factor: Processes (statelessness) with a diagram** so we go **factor by factor visually**.

Do you want me to do that next?