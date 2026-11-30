---
notion_page_id: 3f5db6aa-17a8-81cc-8487-cfb083e6d83e
---
# AWS Lambda Mastery — Part 4: Lambda Handler

Now we start writing actual Lambda code.

If Lambda were a Spring Boot application, the **handler** would be equivalent to your controller endpoint.

Think:

Spring Boot:

```java
@RestController
public class EmployeeController {

    @GetMapping("/employee")
    public String getEmployee() {
        return "Employee Found";
    }
}
```

Request comes in.

Method executes.

Response goes back.

---

In Lambda:

```java
public class EmployeeHandler
        implements RequestHandler<String, String> {

    @Override
    public String handleRequest(
            String input,
            Context context) {

        return "Employee Found";
    }
}
```

Request comes in.

Handler executes.

Response goes back.

The handler is the **entry point** of your Lambda function.

---

# What Is A Handler?

A handler is simply:

> The method AWS calls when your Lambda is invoked.

When a request arrives:

```text
AWS
 ↓
Handler Method
 ↓
Your Business Logic
 ↓
Response
```

AWS never calls your service class directly.

AWS never calls your repository directly.

AWS always starts from the handler.

---

# Simplest Lambda

```java
public class HelloLambda
        implements RequestHandler<String, String> {

    @Override
    public String handleRequest(
            String input,
            Context context) {

        return "Hello " + input;
    }
}
```

Input:

```text
Nanna
```

Output:

```text
Hello Nanna
```

---

# Understanding RequestHandler<I,O>

You will see this everywhere.

```java
RequestHandler<I, O>
```

Think:

```text
I = Input
O = Output
```

---

Example

```java
RequestHandler<String, String>
```

Meaning:

```text
Input  → String
Output → String
```

---

Example

```java
RequestHandler<Integer, String>
```

Meaning:

```text
Input  → Integer
Output → String
```

---

Example

```java
RequestHandler<EmployeeRequest,
               EmployeeResponse>
```

Meaning:

```text
Input  → EmployeeRequest
Output → EmployeeResponse
```

---

# Real Example Using Objects

Suppose user sends:

```json
{
  "employeeId":101
}
```

Create request object:

```java
public class EmployeeRequest {

    private Long employeeId;

    public Long getEmployeeId() {
        return employeeId;
    }

    public void setEmployeeId(Long employeeId) {
        this.employeeId = employeeId;
    }
}
```

---

Response Object

```java
public class EmployeeResponse {

    private String name;

    public EmployeeResponse() {
    }

    public EmployeeResponse(String name) {
        this.name = name;
    }

    public String getName() {
        return name;
    }
}
```

---

Handler

```java
public class EmployeeHandler
implements RequestHandler<
        EmployeeRequest,
        EmployeeResponse> {

    @Override
    public EmployeeResponse handleRequest(
            EmployeeRequest request,
            Context context) {

        return new EmployeeResponse(
                "Nanna");
    }
}
```

---

Execution Flow

```text
JSON Request
      ↓
EmployeeRequest Object
      ↓
handleRequest()
      ↓
EmployeeResponse Object
      ↓
JSON Response
```

AWS automatically converts JSON into Java objects.

This is very similar to Spring Boot.

---

# Context Parameter

Notice:

```java
public EmployeeResponse handleRequest(
        EmployeeRequest request,
        Context context)
```

There are two parameters.

### Request

Contains business data.

```json
{
  "employeeId":101
}
```

---

### Context

Contains Lambda metadata.

Example:

```java
context.getAwsRequestId();
```

```java
context.getRemainingTimeInMillis();
```

```java
context.getFunctionName();
```

---

# Real Logging Example

```java
public class EmployeeHandler
implements RequestHandler<
        EmployeeRequest,
        EmployeeResponse> {

    @Override
    public EmployeeResponse handleRequest(
            EmployeeRequest request,
            Context context) {

        context.getLogger().log(
                "Processing Employee");

        return new EmployeeResponse(
                "Nanna");
    }
}
```

Logs automatically go to CloudWatch.

---

# Think Like A Spring Boot Developer

You would never write:

```java
@GetMapping("/employee")
public String getEmployee() {

    System.out.println("Hello");

    return "Employee";
}
```

in a real enterprise application.

You would call services.

Same principle here.

---

Bad Handler

```java
public EmployeeResponse handleRequest(
        EmployeeRequest request,
        Context context) {

    // 500 lines of code

    return response;
}
```

---

Good Handler

```java
public EmployeeResponse handleRequest(
        EmployeeRequest request,
        Context context) {

    return employeeService
            .findEmployee(
                    request.getEmployeeId());
}
```

Handler should remain thin.

Business logic belongs in services.

---

# Enterprise Structure

Instead of:

```text
EmployeeHandler.java
```

only,

organize like:

```text
handler
 └── EmployeeHandler

service
 └── EmployeeService

repository
 └── EmployeeRepository

model
 ├── EmployeeRequest
 └── EmployeeResponse
```

Exactly like Spring Boot.

Only the entry point changes.

---

# Handler Lifecycle

Request arrives:

```json
{
  "employeeId":101
}
```

AWS:

```text
Deserialize JSON
        ↓
Create EmployeeRequest
        ↓
Call handleRequest()
        ↓
Execute Business Logic
        ↓
Create Response
        ↓
Serialize Response To JSON
```

---

# Multiple Invocations

Suppose:

```java
public class EmployeeHandler
implements RequestHandler<String,String> {

    private int count = 0;

    @Override
    public String handleRequest(
            String input,
            Context context) {

        count++;

        return "Count = " + count;
    }
}
```

Request 1:

```text
Count = 1
```

Request 2:

```text
Count = 2
```

Request 3:

```text
Count = 3
```

Because Lambda reused the same execution environment.

But remember:

```text
Environment can disappear anytime.
```

Never depend on this behavior.

---

# Practical Example — Calculator Lambda

Request:

```json
{
  "a":10,
  "b":20
}
```

---

Request Class

```java
public class AddRequest {

    private int a;
    private int b;

    public int getA() {
        return a;
    }

    public int getB() {
        return b;
    }
}
```

---

Response Class

```java
public class AddResponse {

    private int result;

    public AddResponse(int result) {
        this.result = result;
    }

    public int getResult() {
        return result;
    }
}
```

---

Handler

```java
public class CalculatorHandler
implements RequestHandler<
        AddRequest,
        AddResponse> {

    @Override
    public AddResponse handleRequest(
            AddRequest request,
            Context context) {

        int sum =
                request.getA()
              + request.getB();

        return new AddResponse(sum);
    }
}
```

Input:

```json
{
  "a":10,
  "b":20
}
```

Output:

```json
{
  "result":30
}
```

---

# RequestHandler vs RequestStreamHandler

There are two major handler types.

### RequestHandler

```java
RequestHandler<I,O>
```

AWS converts JSON automatically.

Easy.

Most commonly used.

Recommended for 90% of projects.

---

### RequestStreamHandler

```java
RequestStreamHandler
```

Works with streams.

```java
InputStream
OutputStream
```

You manually read JSON.

You manually write JSON.

More control.

More complexity.

Usually used for:

- Very large payloads
    
- Custom serialization
    
- Performance-sensitive applications
    

We'll cover it later.

---

# What You Should Remember

### Handler

The entry point of Lambda.

---

### Most Common Signature

```java
public class EmployeeHandler
implements RequestHandler<
        EmployeeRequest,
        EmployeeResponse>
```

---

### AWS Flow

```text
JSON
 ↓
Java Object
 ↓
handleRequest()
 ↓
Response Object
 ↓
JSON
```

---

### Context Object

Provides:

```text
Request ID
Logger
Remaining Time
Function Name
```

---

### Best Practice

```text
Thin Handler
 ↓
Service Layer
 ↓
Repository Layer
```

Exactly like Spring Boot.

---

# Interview Question

### What is a Lambda Handler?

**Answer:**

A Lambda handler is the entry point method that AWS invokes when a Lambda function receives an event. It receives the input event and context object, executes the business logic, and returns a response.

---

## Next Topic

Now we'll build the first **real AWS Lambda project** and understand:

```text
Event
↓
Handler
↓
Service
↓
Response
```

while running and testing it locally before deploying to AWS. This is where Lambda starts feeling like real application development rather than theory.