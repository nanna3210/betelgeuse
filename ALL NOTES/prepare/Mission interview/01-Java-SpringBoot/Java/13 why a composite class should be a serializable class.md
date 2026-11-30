---
notion_page_id: 3f5db6aa-17a8-8195-b077-f8da4a6be6fc
---

A **composite class** (in the context of JPA, Hibernate, or other ORM frameworks) should usually be **`Serializable`** because of the way **Java EE / Jakarta EE persistence and caching mechanisms work**.

Let me break it down clearly:

---

## 1. **Composite Class in JPA**

- In JPA, a composite class is often an **`@Embeddable`** class or a **composite primary key class** (annotated with `@Embeddable` or implementing `@IdClass`).
    
- Example:
    

```java
@Embeddable
public class EmployeeId {
    private String departmentId;
    private String employeeNumber;
}
```

---

## 2. **Why It Should Be Serializable**

Here are the key reasons:

### **a) Required by JPA Specification**

- The **JPA spec** says composite primary key classes must implement `Serializable`.  
    This ensures they can be:
    
    - Stored in distributed caches.
        
    - Sent over the network in cluster environments.
        
    - Saved in HTTP session attributes if needed.
        

From **JPA 2.2 Specification, Section 2.4.1**:

> "The primary key class must be public and must have a public no-arg constructor. The primary key class must be serializable."

---

### **b) Required for 2nd Level Cache & Clustering**

- ORM frameworks like **Hibernate** use **second-level caches** (e.g., Ehcache, Infinispan).
    
- If your app is deployed in a **cluster**, objects are sent between nodes (serialized).
    
- Without `Serializable`, your composite key or embedded object can’t be cached or transferred.
    

---

### **c) Required for Session Replication**

- In web applications with **session replication** (e.g., in Tomcat, WildFly, GlassFish clusters), all session attributes must be **Serializable**.
    
- If an entity (with a composite key) is stored in a session, its key must be serializable to avoid runtime errors.
    

---

### **d) Required for Hibernate Internal Mechanisms**

- Hibernate sometimes serializes identifiers for:
    
    - Lazy-loading proxies.
        
    - Detaching/attaching entities.
        
- If the composite key isn’t serializable, you might get exceptions like:
    

```
java.io.NotSerializableException: com.example.EmployeeId
```

---

## 3. **Best Practice**

- Always implement `Serializable` for:
    
    - **`@Embeddable` composite keys**
        
    - **`@IdClass` composite keys**
        
- Also **override `equals()` and `hashCode()`** for proper entity identity checks.
    

---

### **Example**

```java
@Embeddable
public class EmployeeId implements Serializable {

    private String departmentId;
    private String employeeNumber;

    public EmployeeId() {}

    public EmployeeId(String departmentId, String employeeNumber) {
        this.departmentId = departmentId;
        this.employeeNumber = employeeNumber;
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof EmployeeId)) return false;
        EmployeeId that = (EmployeeId) o;
        return Objects.equals(departmentId, that.departmentId) &&
               Objects.equals(employeeNumber, that.employeeNumber);
    }

    @Override
    public int hashCode() {
        return Objects.hash(departmentId, employeeNumber);
    }
}
```

---

✅ **In short**: A composite class should be `Serializable` so it can safely be used in distributed environments, cached, stored in sessions, and conform to JPA’s requirements for primary key classes.

---

If you want, I can also make you a **diagram showing the flow of how JPA serializes a composite key in caching and clustering** so it’s visually easier to remember. That would make the concept stick.