---
notion_page_id: 3f5db6aa-17a8-81bb-a0e9-e5bae1b36d09
---

how can we create Immutable class


Creating an immutable class in Java involves designing the class so that once an instance is created, its state cannot be changed.

### Steps to Create an Immutable Class

1. **Declare the class as `final`** so it can't be subclassed.
2. **Make all fields `private` and `final`** to ensure they can only be set once.
3. **Provide a constructor** that initializes all fields.
4. **Don't provide "setter" methods** — only provide "getter" methods.
5. **Ensure that mutable objects referenced by fields are not modified or shared**. This often involves making defensive copies of mutable objects.
   
   **Key Features**:

- Declare the class as `final`.
- Make all fields `private` and `final`.
- Initialize fields through a constructor.
- Provide only getter methods, no setters.
- Ensure any mutable fields are deeply copied in the constructor and getters.






- **Scope**:
    
    - **Java SE**: General-purpose, suitable for desktop and basic server applications.
    - **Java EE**: Specialized for enterprise-level applications with additional features for web, business logic, and enterprise services.
- **APIs and Libraries**:
    
    - **Java SE**: Includes core libraries for standard programming needs.
    - **Java EE**: Extends Java SE with APIs for web services, component-based architecture, enterprise-level features, and advanced data access.
- **Application Type**:
    
    - **Java SE**: Ideal for single-tier applications and client-side applications.
    - **Java EE**: Designed for multi-tier, distributed, and large-scale enterprise applications.
- **Server**:
    
    - **Java SE**: Applications usually run on the client side or as standalone applications.
    - **Java EE**: Applications typically run on application servers (e.g., Apache Tomcat, WildFly, GlassFish) that provide an environment to manage components and resources.