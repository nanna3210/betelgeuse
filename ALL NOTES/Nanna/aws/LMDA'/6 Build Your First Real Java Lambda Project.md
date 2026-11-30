---
notion_page_id: 3f5db6aa-17a8-81aa-b961-ef8a8b99d766
---
# AWS Lambda Mastery — Part 5: Build Your First Real Java Lambda Project

So far we learned:

```text
AWS
 ↓
Handler
 ↓
Response
```

But this feels too simple.

As a Spring Boot developer, you're used to:

```text
Controller
 ↓
Service
 ↓
Repository
 ↓
Database
```

Let's build a Lambda the same way.

---

# Project Requirement

Build:

```text
Employee Lookup Service
```

Input:

```json
{
  "employeeId":101
}
```

Output:

```json
{
  "employeeId":101,
  "name":"Nanna",
  "department":"Engineering"
}
```

---

# Step 1: Project Structure

Think like an enterprise developer.

```text
src
 └── main
      └── java

           handler
             └── EmployeeHandler

           service
             └── EmployeeService

           repository
             └── EmployeeRepository

           model
             ├── EmployeeRequest
             ├── EmployeeResponse
             └── Employee
```

Notice:

```text
Spring Boot Structure
=
Lambda Structure
```

Only difference:

```text
Controller
     ↓
Handler
```

---

# Step 2: Request Model

```java
public class EmployeeRequest {

    private Long employeeId;

    public EmployeeRequest() {
    }

    public Long getEmployeeId() {
        return employeeId;
    }

    public void setEmployeeId(Long employeeId) {
        this.employeeId = employeeId;
    }
}
```

Input JSON:

```json
{
  "employeeId":101
}
```

AWS converts JSON into this object.

---

# Step 3: Response Model

```java
public class EmployeeResponse {

    private Long employeeId;
    private String name;
    private String department;

    public EmployeeResponse(
            Long employeeId,
            String name,
            String department) {

        this.employeeId = employeeId;
        this.name = name;
        this.department = department;
    }

    public Long getEmployeeId() {
        return employeeId;
    }

    public String getName() {
        return name;
    }

    public String getDepartment() {
        return department;
    }
}
```

---

# Step 4: Repository Layer

Pretend database access.

```java
public class EmployeeRepository {

    public Employee findById(Long id) {

        return new Employee(
                id,
                "Nanna",
                "Engineering");
    }
}
```

In real life:

```text
MySQL
DynamoDB
Aurora
Postgres
```

would be here.

---

# Employee Entity

```java
public class Employee {

    private Long id;
    private String name;
    private String department;

    public Employee(
            Long id,
            String name,
            String department) {

        this.id = id;
        this.name = name;
        this.department = department;
    }

    public Long getId() {
        return id;
    }

    public String getName() {
        return name;
    }

    public String getDepartment() {
        return department;
    }
}
```

---

# Step 5: Service Layer

Business logic belongs here.

```java
public class EmployeeService {

    private final EmployeeRepository repository =
            new EmployeeRepository();

    public EmployeeResponse getEmployee(
            Long employeeId) {

        Employee employee =
                repository.findById(employeeId);

        return new EmployeeResponse(
                employee.getId(),
                employee.getName(),
                employee.getDepartment());
    }
}
```

---

# Why Service Layer?

Bad:

```java
handleRequest() {

    database logic

    business logic

    validation

    transformations

}
```

500 lines.

Impossible to maintain.

---

Good:

```java
handleRequest() {

    service.getEmployee();

}
```

Clean.

---

# Step 6: Handler

Now the entry point.

```java
public class EmployeeHandler
implements RequestHandler<
        EmployeeRequest,
        EmployeeResponse> {

    private final EmployeeService service =
            new EmployeeService();

    @Override
    public EmployeeResponse handleRequest(
            EmployeeRequest request,
            Context context) {

        context.getLogger()
               .log("Request Received");

        return service.getEmployee(
                request.getEmployeeId());
    }
}
```

Notice how small it is.

Exactly like a good REST controller.

---

# Complete Flow

Input:

```json
{
  "employeeId":101
}
```

Execution:

```text
AWS
 ↓
EmployeeHandler
 ↓
EmployeeService
 ↓
EmployeeRepository
 ↓
Employee
 ↓
EmployeeResponse
 ↓
AWS
 ↓
JSON Response
```

Output:

```json
{
  "employeeId":101,
  "name":"Nanna",
  "department":"Engineering"
}
```

---

# What AWS Actually Does

Many developers think:

```text
AWS passes JSON directly into my code
```

Not exactly.

AWS performs:

```text
JSON
 ↓
Deserialization
 ↓
EmployeeRequest Object
 ↓
handleRequest()
 ↓
EmployeeResponse Object
 ↓
Serialization
 ↓
JSON
```

This is very similar to Spring MVC.

---

# Local Testing

Before deploying to AWS.

Create:

```java
public class Main {

    public static void main(String[] args) {

        EmployeeHandler handler =
                new EmployeeHandler();

        EmployeeRequest request =
                new EmployeeRequest();

        request.setEmployeeId(101L);

        EmployeeResponse response =
                handler.handleRequest(
                        request,
                        null);

        System.out.println(
                response.getName());
    }
}
```

Output:

```text
Nanna
```

---

# Real Enterprise Enhancement

Suppose:

```text
Employee Not Found
```

We shouldn't return:

```json
{
}
```

Instead:

```java
if(employee == null){
    throw new RuntimeException(
            "Employee Not Found");
}
```

Later we'll create proper error handling.

Exactly like:

```java
@ControllerAdvice
```

in Spring Boot.

---

# Important Difference from Spring Boot

In Spring:

```java
@Autowired
private EmployeeService service;
```

works because Spring creates beans.

---

In plain Lambda:

```java
private final EmployeeService service =
        new EmployeeService();
```

You create objects manually.

Unless you're using:

- Spring Cloud Function
    
- Dagger
    
- Guice
    

We'll discuss dependency injection later.

---

# Real Lambda Execution

Imagine:

```json
{
  "employeeId":101
}
```

Request arrives.

AWS:

```text
Create Environment
 ↓
Create Handler
 ↓
Execute handleRequest()
 ↓
Return JSON
 ↓
Freeze Environment
```

Second request:

```json
{
  "employeeId":102
}
```

AWS may reuse:

```text
Same Handler
Same Service
Same Repository
```

This is why object creation location matters.

---

# Optimization Trick

Bad:

```java
public EmployeeResponse handleRequest(
        EmployeeRequest request,
        Context context) {

    EmployeeService service =
            new EmployeeService();

    return service.getEmployee(
            request.getEmployeeId());
}
```

Every invocation:

```text
Create Service
Create Repository
```

Again and again.

---

Better:

```java
private final EmployeeService service =
        new EmployeeService();
```

Created once.

Reused during warm starts.

---

# Warm Start Advantage

First invocation:

```text
Create Handler
Create Service
Create Repository
Execute
```

Second invocation:

```text
Reuse Handler
Reuse Service
Reuse Repository
Execute
```

Faster.

This becomes extremely important when:

- AWS SDK clients
    
- Database clients
    
- HTTP clients
    

are involved.

---

# What You Should Remember

### Handler

Entry point.

```java
handleRequest()
```

---

### Structure

```text
Handler
 ↓
Service
 ↓
Repository
```

---

### AWS Automatically

```text
JSON
 ↓
Java Object
 ↓
Handler
 ↓
Java Object
 ↓
JSON
```

---

### Best Practice

Create reusable objects outside:

```java
private final EmployeeService service =
        new EmployeeService();
```

to benefit from warm starts.

---

# Interview Question

### Where should expensive objects be created in Lambda?

**Answer:**

Expensive objects such as AWS SDK clients, database connections, HTTP clients, and services should be created outside the handler method so they can be reused across warm invocations, reducing latency and improving performance.

---

# Next Topic (Extremely Important)

Now we'll move to:

```text
Lambda Event Sources
```

and understand how Lambda actually gets triggered by:

1. API Gateway
    
2. S3
    
3. SQS
    
4. SNS
    
5. EventBridge
    

This is where Lambda becomes powerful because, in the real world, Lambda is almost always invoked by one of these event sources.