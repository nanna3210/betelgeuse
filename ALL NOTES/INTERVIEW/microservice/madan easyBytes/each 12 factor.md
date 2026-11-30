---
notion_page_id: 3f5db6aa-17a8-81f3-a694-e70f5112b646
---
Sure! Let’s dive deep into **Dependencies** in the context of **12-Factor / 15-Factor apps**.

---

## 🔹 **Dependencies (Factor 2)**

**Definition (from 12-Factor methodology):**

> “The application must **explicitly declare and isolate all dependencies**. It should never rely on implicit system-wide packages.”

In simpler words:

> Your app should know exactly what it needs to run, and nothing should be assumed to exist on the machine or container.

---

### **Key Points**

1. **Explicit Declaration**
    
    - Use a dependency manager (like **Maven, Gradle, npm, pip, Gemfile**).
        
    - Example (Node.js): `package.json` lists all required libraries.
        
2. **Isolation**
    
    - Dependencies should not rely on global/system packages.
        
    - Use **virtual environments** (Python: `venv`), **containers**, or **language-specific isolation tools**.
        
3. **Reproducibility**
    
    - Anyone can clone the repo, install dependencies, and the app should work **exactly the same way**.
        
    - Avoid relying on manual OS-level installations.
        
4. **Portability**
    
    - Since dependencies are isolated, the app can run anywhere (dev, staging, production, different OS, cloud).
        

---

### **Example: Node.js Application**

**Bad Practice (implicit dependencies):**

```bash
# Relies on system having lodash installed globally
node app.js
```

**Good Practice (explicit dependencies):**

```json
// package.json
{
  "dependencies": {
    "lodash": "^4.17.21",
    "express": "^4.18.2"
  }
}
```

```bash
npm install   # Installs dependencies in local node_modules folder
node app.js   # Works anywhere
```

---

### **In Cloud-Native Apps**

- Dependencies are **packaged inside containers**.
    
- Container images include everything the app needs (OS libraries, language runtime, and all packages).
    
- This ensures **consistency across dev, staging, and production environments**.
    

---

### **Mermaid Representation for Dependencies**

```mermaid
flowchart TD
    App[Application Code] --> Dep[Explicit Dependencies]
    Dep --> Runtime[Language Runtime / Container]
    Runtime --> OS[Operating System]
```

- Shows that the app **only works if its explicit dependencies are included**, not relying on random packages in the OS.
    

---

✅ **Summary:**

- Dependencies = all external libraries/packages the app needs.
    
- Must be **declared explicitly**, **isolated**, and **packaged** to ensure portability and reproducibility.
    
- Key for **cloud-native and 12-Factor apps**.
    

---

If you want, I can go through **each of the 12/15 factors one by one like this with diagrams**, so you get a **full visual guide to cloud-native best practices**.

Do you want me to do that?

