---
notion_page_id: 3f5db6aa-17a8-8138-bbbc-d43d0e604218
---
The @SpringBootApplication annotation in Spring Boot is a convenience annotation that combines three key annotations to enable auto-configuration, component scanning, and define a Spring application context. It’s typically used on the main class to bootstrap a Spring Boot application.

### Key Points

- **Purpose**: Marks the main class as the entry point for a Spring Boot application and enables core Spring Boot features.
- **Package**: org.springframework.boot.autoconfigure.SpringBootApplication.
- **Components**: Combines:
    1. **@EnableAutoConfiguration**: Enables Spring Boot’s auto-configuration, automatically configuring beans based on dependencies and defaults.
    2. **@ComponentScan**: Scans for Spring components (e.g., @Controller, @Service, @Repository) in the current package and sub-packages.
    3. **@Configuration**: Indicates that the class can define Spring beans using @Bean methods.
    4. Default Behavior: Placed on the main class, it triggers the application startup via SpringApplication.run().

**`@SpringBootApplication`** annotation on a class **without a `main()` method**:

---

## ✅ **What Actually Happens**

### 1. **If you still bootstrap with that class explicitly**

If you call `SpringApplication.run(ThatClass.class, args)` from **another main class**, it will work fine.

Example:

```java
@SpringBootApplication
public class ConfigClass {
    // No main method here
}

public class MyApplication {
    public static void main(String[] args) {
        SpringApplication.run(ConfigClass.class, args); // Bootstraps successfully
    }
}
```

✅ **Result:** Application starts normally.  
🔹 The class with `@SpringBootApplication` simply acts as a **configuration & scanning entry point**.

---

### 2. **If you never reference that class in `SpringApplication.run()`**

If you annotate some random class with `@SpringBootApplication` but never use it to start the app:

- **It will be ignored at startup** because Spring Boot only starts from the class you pass to `SpringApplication.run()`.
    
- So, having extra `@SpringBootApplication` classes lying around has no effect unless you explicitly use them.
    

---

### 3. **If you have multiple `@SpringBootApplication` classes**

- Only the one passed to `SpringApplication.run()` will be used as the **primary bootstrapping class**.
    
- The others behave like regular configuration classes but won’t auto-bootstrap the app.
    

---

## ⚠ **Important Side Effect**

The **package scanning** starts from the package of the class annotated with `@SpringBootApplication`.

So, if you bootstrap with a class that is **not** at the root package:

- Components in other sibling packages might **not be scanned**, unless you manually add:
    

```java
@ComponentScan(basePackages = "com.example")
```

---

### ✅ **TL;DR Answer**

- Placing `@SpringBootApplication` on a class **without a main method** is fine.
    
- It will only take effect if you use that class in `SpringApplication.run()`.
    
- The main method can be anywhere, as long as you pass the correct boot class.
    

---


### How It Works

1. **Auto-Configuration**: Spring Boot scans the classpath for libraries (e.g., Spring Web, JPA) and automatically configures beans (e.g., DataSource, DispatcherServlet).
2. **Component Scanning**: Discovers and registers Spring components in the package of the annotated class and its sub-packages.
3. **Application Context**: Creates a Spring application context, wiring beans and starting the application.
4. **Main Method**: The SpringApplication.run() method bootstraps the application, starting an embedded server (e.g., Tomcat) if web dependencies are present.