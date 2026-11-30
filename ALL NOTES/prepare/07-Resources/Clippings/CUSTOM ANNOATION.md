---
title: ChatGPT
source: https://chatgpt.com/c/67c470ea-f5a4-8010-98a3-84c4a84d52c0
author:
published:
created: 2025-03-03
description: ChatGPT helps you get answers, find inspiration and be more productive. It is free to use and easy to try. Just ask and ChatGPT can help with writing, learning, brainstorming and more.
tags:
  - clippings
notion_page_id: 3f5db6aa-17a8-8111-9d41-ffc420049ed8
---
In Spring Boot, you can create a **custom annotation** to encapsulate reusable logic, such as aspect-oriented programming (AOP), validation, security, or method-level metadata. Below are different use cases and examples.

---

## **1\. Creating a Custom Annotation for Logging (AOP)**

This annotation logs method execution time.

### **Step 1: Define the Custom Annotation**

```java
java@Target(ElementType.METHOD)  // Can be applied to methods
@Retention(RetentionPolicy.RUNTIME)  // Available at runtime
public @interface LogExecutionTime {
}
```

---

### **Step 2: Implement an Aspect to Handle It**

```java
java@Aspect
@Component
public class LogExecutionTimeAspect {

    @Around("@annotation(LogExecutionTime)")
    public Object logExecutionTime(ProceedingJoinPoint joinPoint) throws Throwable {
        long start = System.currentTimeMillis();
        Object result = joinPoint.proceed();  // Execute the method
        long end = System.currentTimeMillis();
        System.out.println(joinPoint.getSignature() + " executed in " + (end - start) + "ms");
        return result;
    }
}
```

---

### **Step 3: Use the Annotation in a Service**

```java
java@Service
public class MyService {

    @LogExecutionTime
    public void doSomething() {
        System.out.println("Executing method...");
    }
}
```

Now, whenever `doSomething()` is called, its execution time will be logged.

---

## **2\. Custom Annotation for Role-Based Access**

This annotation restricts access to methods based on user roles.

### **Step 1: Define the Annotation**

```java
java@Target(ElementType.METHOD)
@Retention(RetentionPolicy.RUNTIME)
public @interface RoleRequired {
    String value();
}
```

---

### **Step 2: Implement an Aspect to Enforce Role Check**

```java
java@Aspect
@Component
public class RoleCheckAspect {

    @Around("@annotation(roleRequired)")
    public Object checkRole(ProceedingJoinPoint joinPoint, RoleRequired roleRequired) throws Throwable {
        String requiredRole = roleRequired.value();
        
        // Simulating user role check (Replace with actual authentication logic)
        String currentUserRole = "USER"; // Assume fetched from SecurityContext
        
        if (!currentUserRole.equals(requiredRole)) {
            throw new SecurityException("Access denied: Required role is " + requiredRole);
        }
        
        return joinPoint.proceed();
    }
}
```

---

### **Step 3: Use the Annotation in a Controller**

```java
java@RestController
public class UserController {

    @GetMapping("/admin")
    @RoleRequired("ADMIN")
    public String adminEndpoint() {
        return "Welcome, Admin!";
    }
}
```

If a user without the `ADMIN` role accesses `/admin`, they will receive an `Access denied` error.

---

## **3\. Custom Annotation for Validation**

This annotation validates that a field starts with "Nanna".

### **Step 1: Create the Annotation**

```java
java@Target(ElementType.FIELD)
@Retention(RetentionPolicy.RUNTIME)
@Constraint(validatedBy = NamePrefixValidator.class)
public @interface NamePrefix {
    String message() default "Name must start with 'Nanna'";
    Class<?>[] groups() default {};
    Class<? extends Payload>[] payload() default {};
}
```

---

### **Step 2: Implement the Validator**

```java
javapublic class NamePrefixValidator implements ConstraintValidator<NamePrefix, String> {

    @Override
    public boolean isValid(String value, ConstraintValidatorContext context) {
        return value != null && value.startsWith("Nanna");
    }
}
```

---

### **Step 3: Use in a DTO**

```java
javapublic class UserDTO {

    @NamePrefix
    private String name;

    // Getters and setters
}
```

Now, Spring will enforce that `name` starts with `"Nanna"` during validation.

---

### **Conclusion**

Custom annotations in Spring Boot are useful for:

1. **AOP** (e.g., Logging, Performance Monitoring)
2. **Security** (e.g., Role-Based Access Control)
3. **Validation** (e.g., Custom Field Constraints)
4. **Transactional Management**
5. **Request Interception**

Let me know if you need a specific custom annotation! 🚀