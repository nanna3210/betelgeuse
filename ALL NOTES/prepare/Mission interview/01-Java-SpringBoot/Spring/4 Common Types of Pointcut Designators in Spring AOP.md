---
notion_page_id: 3f5db6aa-17a8-8151-8043-edf0f0f5be14
---

In Spring AOP and AspectJ, **pointcuts** are expressions that match **join points** (i.e., well-defined points in the program execution like method calls or executions).

### ✅ 4 Common Types of Pointcut Designators in Spring AOP:

---

### **1. `execution()`**

Matches method **execution** join points (most commonly used).

#### 🔹 Syntax:

```java
execution(modifiers-pattern? return-type-pattern declaring-type-pattern? method-name-pattern(param-pattern) throws-pattern?)
```

#### ✅ Example:

```java
@Pointcut("execution(* com.example.service.*.*(..))")
public void allServiceMethods() {}
```

> Matches **any method** in any class in `com.example.service` package.

---

### **2. `within()`**

Matches all join points **within a certain type** (class or package).

#### ✅ Example:

```java
@Pointcut("within(com.example.repository..*)")
public void allRepositoryMethods() {}
```

> Matches all methods within classes inside `com.example.repository` and its sub-packages.

---

### **3. `this()` / `target()`**

Matches join points where the **proxy object (`this`)** or **target object (`target`)** is an instance of a given type.

#### ✅ `target()` Example:

```java
@Pointcut("target(com.example.service.PaymentService)")
public void targetIsPaymentService() {}
```

> Matches methods where the actual target object implements `PaymentService`.

#### ✅ `this()` Example:

```java
@Pointcut("this(com.example.service.PaymentService)")
public void proxyImplementsPaymentService() {}
```

> Matches methods where the Spring AOP **proxy** implements `PaymentService`.

---

### **4. `@annotation()`**

Matches methods that are **annotated with a specific annotation**.

#### ✅ Example:

```java
@Pointcut("@annotation(org.springframework.transaction.annotation.Transactional)")
public void transactionalMethods() {}
```

> Matches all methods annotated with `@Transactional`.

---

### Bonus (2 more common ones):

#### **5. `args()`**

Matches methods where the arguments are of specific types.

```java
@Pointcut("args(String, int)")
public void stringAndIntArgs() {}
```

---

#### **6. `@within()`**

Matches all methods within classes annotated with a specific annotation.

```java
@Pointcut("@within(org.springframework.stereotype.Service)")
public void allServiceBeans() {}
```

---

### 💡 Full Example of Usage:

```java
@Aspect
@Component
public class LoggingAspect {

    @Pointcut("execution(* com.example.service.*.*(..))")
    public void serviceMethods() {}

    @Before("serviceMethods()")
    public void logBefore(JoinPoint joinPoint) {
        System.out.println("Method called: " + joinPoint.getSignature());
    }
}
```

Would you like a working Spring Boot example with some of these pointcuts implemented?****