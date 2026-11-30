---
notion_page_id: 3f5db6aa-17a8-813d-8899-ccbd2996dbe6
---
**Spring Cloud Gateway’s Java DSL routing lets you define routes programmatically in Java code instead of using `application.yml`. It provides a fluent, type-safe API for building routes, predicates, and filters directly in your Spring Boot application.**

---

## 🔑 What is Java DSL Routing in Spring Cloud Gateway?

- **DSL (Domain-Specific Language)**: A fluent Java API for configuring routes.
- **Alternative to YAML**: Instead of writing routes in `application.yml`, you can use Java configuration classes.
- **Integration**: Works with Spring Boot and Spring WebFlux (reactive stack) or Spring MVC (newer support).

---

## ⚙️ How It Works

1. **Define a Route**: A route consists of:
    
    - **Predicate**: Conditions to match requests (path, host, query, etc.).
    - **Filter**: Logic to apply before forwarding (rewrite path, add headers, rate limiting).
    - **URI**: The destination service.
2. **Java DSL Example (Reactive/WebFlux style)**:
    
    ```java
    @Bean
    public RouteLocator customRouteLocator(RouteLocatorBuilder builder) {
        return builder.routes()
            .route("example_route", r -> r.path("/get")
                .filters(f -> f.addRequestHeader("Hello", "World"))
                .uri("http://httpbin.org"))
            .build();
    }
    ```
    
    - Matches requests to `/get`
    - Adds a header `Hello: World`
    - Forwards to `http://httpbin.org`
3. **Java DSL Example (Spring MVC style)**:
    
    ```java
    @Bean
    public RouterFunction<ServerResponse> getRoute() {
        return RouterFunctions.route()
            .GET("/get", HandlerFunctions.http())
            .before(BeforeFilterFunctions.uri("https://example.org"))
            .build();
    }
    ```
    
    - Uses `RouterFunctions` for MVC-based routing.
    - Matches GET requests on `/get`.
    - Forwards to `https://example.org`. [deepwiki.com](https://deepwiki.com/spring-cloud/spring-cloud-gateway/7.2-java-dsl-configuration) [docs.spring.io](https://docs.spring.io/spring-cloud-gateway/reference/spring-cloud-gateway-server-webmvc/java-routes-api.html)

---

## 📊 Comparison: YAML vs Java DSL

|Aspect|YAML Routing (`application.yml`)|Java DSL Routing (Java Config)|
|---|---|---|
|**Configuration**|Declarative, externalized config|Programmatic, type-safe API|
|**Flexibility**|Limited to static config|Dynamic, can use logic/beans|
|**Maintainability**|Easier for simple routes|Better for complex conditions|
|**Use Case**|Quick setup, simple services|Advanced routing, dynamic rules|

---

## 🚀 Why Use Java DSL?

- **Dynamic routing**: You can compute routes at runtime.
- **Type safety**: Errors caught at compile time instead of YAML parsing.
- **Complex logic**: Easier to integrate with beans, services, or conditional logic.
- **Better for large projects**: Keeps routing logic close to application code.

---

✅ In short: **Spring Cloud Gateway Java DSL routing is a fluent Java API to configure routes programmatically, offering more flexibility than YAML-based configuration.**

Nav, since you thrive on **structured comparisons and visual clarity**, would you like me to sketch a **diagram showing request flow through Gateway with Java DSL filters and predicates**? That would make the routing pipeline crystal clear.