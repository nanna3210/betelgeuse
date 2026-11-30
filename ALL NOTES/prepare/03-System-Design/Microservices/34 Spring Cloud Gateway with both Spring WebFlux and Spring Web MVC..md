---
notion_page_id: 3f5db6aa-17a8-8136-a25a-c5b78b597fcc
---
Nice one 👍 You’re asking **how Spring Cloud Gateway (or other Spring libraries)** can be compatible with **both Spring WebFlux and Spring Web MVC**.

---

### 🚦 First, the difference

- **Spring Web MVC** → traditional, Servlet-based, synchronous, blocking I/O (runs on Tomcat/Jetty/Undertow).
    
- **Spring WebFlux** → reactive, non-blocking I/O (runs on Netty, or servlet containers that support reactive adapters).
    

Both provide a **web stack**, but their programming models are different.

---

### ✅ How compatibility is achieved

1. **Abstraction Layers**
    
    - Spring Framework provides **common abstractions** (`HandlerMapping`, `HandlerAdapter`, `HandlerInterceptor`, etc.).
        
    - Both MVC and WebFlux have their own implementations, but the contract stays consistent.
        
    - Libraries like **Spring Security**, **Spring Cloud Gateway**, and **Spring Data** plug into these abstractions.
        
2. **Conditional Auto-Configuration (Spring Boot)**
    
    - When your app runs with `spring-boot-starter-web` (MVC) → Boot configures servlet-based beans.
        
    - When your app runs with `spring-boot-starter-webflux` → Boot configures reactive equivalents.
        
    - Same library JAR, but auto-configuration picks the right mode.
        
3. **Adapter Pattern**
    
    - Many cross-cutting concerns (logging, metrics, security, validation) are implemented in terms of interfaces, and Spring provides **adapters** for MVC and WebFlux separately.
        
    - Example: `WebFilter` (WebFlux) vs. `Filter` (MVC). Spring Security bridges both using adapters.
        
4. **Functional Endpoints**
    
    - In WebFlux, you can define routes with functional style (`RouterFunction`) instead of annotations.
        
    - But libraries still work because the **core DispatcherHandler/DispatcherServlet model** is abstracted.
        
5. **Shared Infrastructure Components**
    
    - Things like **Spring AOP, Spring Validation, Spring Messaging, Spring Context** are shared between MVC and WebFlux.
        
    - So logging, security, configuration management, property binding, etc., just work across both.
        

---

### 🔎 Example: Spring Security

- In **MVC**, it registers a `FilterChainProxy` in the Servlet filter chain.
    
- In **WebFlux**, it registers a `WebFilterChainProxy` in the reactive filter chain.
    
- **Your configuration (`http.authorizeRequests()`) looks the same**, but behind the scenes different adapters are active.
    

---

### 🚀 In summary

Spring makes components compatible with **both MVC and WebFlux** by:

- Using **common abstractions** in the core framework.
    
- Having **separate implementations** for servlet vs. reactive engines.
    
- Leveraging **auto-configuration** to wire the right beans at runtime.
    
- Applying **adapter patterns** for cross-cutting concerns.
    

---

⚡ Would you like me to also **draw a simple Mermaid diagram** showing how Spring routes requests differently in **MVC vs WebFlux**, but still plugs into the same cross-cutting layers (security, filters, etc.)?