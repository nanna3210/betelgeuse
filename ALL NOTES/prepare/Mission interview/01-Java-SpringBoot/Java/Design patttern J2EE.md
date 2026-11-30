---
notion_page_id: 3f5db6aa-17a8-81bc-b55c-fc7d36ca5ca3
---
Great question 👍

Spring Boot already hides a lot of **old-school J2EE boilerplate**, but many **J2EE design patterns** are still highly relevant because Spring itself is built on them (just modernized).

Here’s a categorized list of the **most important J2EE design patterns** you should know as a modern Spring Boot developer, with how they map to Spring:

---

## 🔹 1. Presentation Layer Patterns

- **Front Controller Pattern**
    
    - Centralizes request handling in a single controller.
        
    - 👉 In Spring Boot: `DispatcherServlet` is the Front Controller.
        
- **Intercepting Filter Pattern**
    
    - Pre/post-processing of requests (logging, security, etc.).
        
    - 👉 In Spring Boot: `Filter`, `HandlerInterceptor`, and AOP.
        
- **View Helper Pattern**
    
    - Decouple presentation logic (helpers, formatters).
        
    - 👉 In Spring Boot: `@ControllerAdvice`, `ModelMapper`, `Thymeleaf fragments`.
        

---

## 🔹 2. Business Layer Patterns

- **Business Delegate Pattern**
    
    - A façade between presentation and business services.
        
    - 👉 In Spring Boot: `@Service` beans often act as business delegates.
        
- **Service Locator Pattern**
    
    - Central lookup for services.
        
    - 👉 In Spring Boot: `ApplicationContext` + Dependency Injection replaces manual lookup.
        
- **Session Façade Pattern**
    
    - Expose a unified interface for multiple business objects.
        
    - 👉 In Spring Boot: `@Service` class combining multiple repositories/services.
        

---

## 🔹 3. Integration/DAO Patterns

- **DAO (Data Access Object) Pattern**
    
    - Abstract persistence logic.
        
    - 👉 In Spring Boot: `JpaRepository`, `CrudRepository`, or custom `@Repository`.
        
- **Transfer Object (DTO) Pattern**
    
    - Reduce network calls by carrying data in one object.
        
    - 👉 In Spring Boot: DTOs are used between layers or with `@RestController`.
        
- **Data Mapper Pattern**
    
    - Separate DB schema from object model.
        
    - 👉 In Spring Boot: Hibernate / JPA is a Data Mapper.
        

---

## 🔹 4. Messaging & Distributed Patterns

- **Service Activator Pattern**
    
    - Asynchronously activate business logic on message arrival.
        
    - 👉 In Spring Boot: `@KafkaListener`, `@JmsListener`, `@RabbitListener`.
        
- **Publisher–Subscriber Pattern**
    
    - Event-driven communication.
        
    - 👉 In Spring Boot: `ApplicationEventPublisher`, Spring Cloud Stream.
        

---

## 🔹 5. Core Structural Patterns

- **Dependency Injection / Inversion of Control (IoC)**
    
    - Core of Spring itself.
        
    - 👉 In Spring Boot: `@Autowired`, `@Bean`, `@Configuration`.
        
- **Factory Pattern**
    
    - Object creation handled by Spring container.
        
    - 👉 In Spring Boot: Spring IoC acts as a giant factory.
        
- **Singleton Pattern**
    
    - Only one instance per container.
        
    - 👉 In Spring Boot: Beans are singletons by default.
        

---

✅ **As a modern Spring Boot developer, you don’t need to implement these patterns manually** (like in old J2EE). Instead, you just need to recognize them because **Spring already applies them internally**.

---

👉 Would you like me to make you a **mapping table of J2EE patterns → Spring Boot equivalents**, so you can revise quickly before interviews?