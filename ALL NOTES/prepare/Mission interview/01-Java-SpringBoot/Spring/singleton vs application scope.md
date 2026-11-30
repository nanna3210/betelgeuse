---
notion_page_id: 3f5db6aa-17a8-81ad-a892-c847150fd268
---
✅ **Great Question!**  
You are asking about the difference between **`singleton`** and **`application`** bean scopes in Spring.

Here’s the **clear explanation (with practical meaning):**

---

## ✅ **1. Singleton Scope (Default)**

✔ **Definition:**

- Spring creates **only ONE instance per Spring IoC container**.
    
- All requests for that bean **return the same instance**.
    
- **Default scope** in Spring.
    

✔ **Usage:**

- Stateless services, utility classes, configuration beans.
    

---

## ✅ **2. Application Scope**

✔ **Definition:**

- **Only available in Web-aware Spring Applications.**
    
- Creates **one bean instance per ServletContext (per web application)**.
    
- If you have multiple web applications running in the same server, **each gets its own instance**.
    

✔ **Equivalent To:**  
In a typical Spring Boot web app, **`application` scope ≈ singleton scope**, because there is **only one `ApplicationContext` per app**.

✔ **When Different?**  
If you are in a multi-web-app environment (e.g., deploying multiple WARs in the same container), `singleton` is per Spring container, while `application` is tied strictly to the **ServletContext**.

---

## ✅ **3. Comparison Table**

|Aspect|**Singleton Scope**|**Application Scope**|
|---|---|---|
|**Number of Instances**|One per Spring IoC container|One per web application (`ServletContext`)|
|**Default?**|✅ Yes|❌ No|
|**Available in Non-Web Apps?**|✅ Yes|❌ No (web only)|
|**Typical Use**|Service/DAO Beans|Shared app-wide objects in a web app|
|**Lifecycle**|Tied to Spring container|Tied to web application lifecycle|

---

## ✅ **4. Example**

```java
@Component
@Scope("singleton") // Default, can be omitted
public class MySingletonBean {}

@Component
@Scope("application") // Only works in web apps
public class MyApplicationBean {}
```

---

### ✅ **5. Quick Takeaway**

- **In Spring Boot (single web app):** `singleton` and `application` behave the same.
    
- **In large enterprise servers (multiple web apps in same JVM):**
    
    - `singleton` → per Spring container (you can have multiple containers per app).
        
    - `application` → strictly one per web application context.
        

---

🔥 **Do you want me to also explain _all 6 Spring bean scopes_ (singleton, prototype, request, session, application, websocket) in one crisp table?** Or should I show **a practical web example where request vs session vs application scopes behave differently?** Which one do you prefer?

[[usecase of applicatiopn scope]]