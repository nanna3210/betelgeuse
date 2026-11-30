---
notion_page_id: 3f5db6aa-17a8-810c-9b1d-d75f7ecfe378
---
# AWS Lambda Mastery — Part 7: API Gateway + Lambda (Building Real REST APIs)

This is where Lambda starts feeling familiar to a Spring Boot developer.

Most companies use Lambda like this:

```text
Client
 ↓
API Gateway
 ↓
Lambda
 ↓
Database
```

If you're building:

- Employee Service
    
- Booking Service
    
- Payment Service
    
- Customer Service
    

you'll usually put API Gateway in front of Lambda.

---

# Why Do We Need API Gateway?

Many developers ask:

> Why can't users call Lambda directly?

Because Lambda is just code.

It does not expose:

```text
HTTP Endpoint
URL
HTTPS
Authentication
Rate Limiting
```

API Gateway provides all of that.

---

# Spring Boot Equivalent

In Spring Boot:

```java
@RestController
@RequestMapping("/employees")
public class EmployeeController {

    @GetMapping("/{id}")
    public Employee getEmployee(
            @PathVariable Long id) {

        return service.findById(id);
    }
}
```

Spring Boot provides:

```text
HTTP Server
Routing
Request Parsing
Response Serialization
```

---

In Lambda:

```text
API Gateway
     ↓
Lambda
```

API Gateway performs the HTTP work.

Lambda performs the business logic.

---

# First API

Suppose the user calls:

```http
GET /employees/101
```

API Gateway receives:

```http
GET /employees/101
```

Then forwards an event to Lambda.

---

# What Does Lambda Receive?

Unlike Spring Boot:

```java
@PathVariable Long id
```

Lambda receives a large event object.

Something similar to:

```json
{
  "resource": "/employees/{id}",
  "path": "/employees/101",
  "httpMethod": "GET",
  "pathParameters": {
      "id": "101"
  }
}
```

---

# API Gateway Request Class

AWS already provides:

```java
APIGatewayProxyRequestEvent
```

This represents the incoming HTTP request.

---

Example Handler

```java
public class EmployeeHandler
implements RequestHandler<
        APIGatewayProxyRequestEvent,
        APIGatewayProxyResponseEvent> {

    @Override
    public APIGatewayProxyResponseEvent handleRequest(
            APIGatewayProxyRequestEvent request,
            Context context) {

        return new APIGatewayProxyResponseEvent()
                .withStatusCode(200)
                .withBody("Hello");
    }
}
```

---

# Request Flow

```text
Browser
 ↓
GET /employees/101
 ↓
API Gateway
 ↓
APIGatewayProxyRequestEvent
 ↓
Lambda
 ↓
Response
```

---

# Reading Path Variables

Spring Boot:

```java
@GetMapping("/{id}")
public Employee get(
        @PathVariable Long id)
```

---

Lambda:

```java
String employeeId =
        request.getPathParameters()
               .get("id");
```

---

Example

Request:

```http
GET /employees/101
```

Result:

```java
employeeId = "101";
```

---

# Reading Query Parameters

Request:

```http
GET /employees?page=1&size=10
```

---

Spring Boot:

```java
@RequestParam Integer page
@RequestParam Integer size
```

---

Lambda:

```java
Map<String,String> params =
        request.getQueryStringParameters();

String page =
        params.get("page");

String size =
        params.get("size");
```

Result:

```text
page=1
size=10
```

---

# Reading Request Body

POST request:

```http
POST /employees
```

Body:

```json
{
   "name":"Nanna",
   "department":"Engineering"
}
```

---

Spring Boot:

```java
@RequestBody EmployeeRequest request
```

---

Lambda:

```java
String body =
        request.getBody();
```

Result:

```json
{
   "name":"Nanna",
   "department":"Engineering"
}
```

---

# Convert JSON To Java Object

Use Jackson.

```java
ObjectMapper mapper =
        new ObjectMapper();

EmployeeRequest employee =
        mapper.readValue(
                request.getBody(),
                EmployeeRequest.class);
```

Now:

```java
employee.getName();
employee.getDepartment();
```

work normally.

---

# Returning JSON Response

Suppose:

```java
EmployeeResponse response =
        new EmployeeResponse(
                101L,
                "Nanna",
                "Engineering");
```

Convert:

```java
String json =
        mapper.writeValueAsString(response);
```

---

Return:

```java
return new APIGatewayProxyResponseEvent()
        .withStatusCode(200)
        .withBody(json);
```

Response:

```json
{
   "employeeId":101,
   "name":"Nanna",
   "department":"Engineering"
}
```

---

# Complete GET Example

```java
public class EmployeeHandler
implements RequestHandler<
APIGatewayProxyRequestEvent,
APIGatewayProxyResponseEvent> {

    private final ObjectMapper mapper =
            new ObjectMapper();

    @Override
    public APIGatewayProxyResponseEvent handleRequest(
            APIGatewayProxyRequestEvent request,
            Context context)
            throws Exception {

        String id =
                request.getPathParameters()
                       .get("id");

        EmployeeResponse response =
                new EmployeeResponse(
                        Long.valueOf(id),
                        "Nanna",
                        "Engineering");

        return new APIGatewayProxyResponseEvent()
                .withStatusCode(200)
                .withBody(
                    mapper.writeValueAsString(
                        response));
    }
}
```

---

# Error Handling

Spring Boot:

```java
@ControllerAdvice
```

handles exceptions.

---

Lambda:

Use try-catch.

```java
try {

    EmployeeResponse response =
            service.findEmployee(id);

    return success(response);

}
catch(Exception ex){

    return new APIGatewayProxyResponseEvent()
            .withStatusCode(500)
            .withBody(
                "Internal Server Error");
}
```

---

# Returning Proper Status Codes

### Success

```java
.withStatusCode(200)
```

---

### Created

```java
.withStatusCode(201)
```

---

### Bad Request

```java
.withStatusCode(400)
```

---

### Not Found

```java
.withStatusCode(404)
```

---

### Internal Error

```java
.withStatusCode(500)
```

---

# Real Enterprise Structure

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

util
 └── ResponseUtil
```

---

# Response Utility Example

Instead of repeating:

```java
new APIGatewayProxyResponseEvent()
```

everywhere.

Create:

```java
public class ResponseUtil {

    public static
    APIGatewayProxyResponseEvent success(
            String body){

        return new APIGatewayProxyResponseEvent()
                .withStatusCode(200)
                .withBody(body);
    }
}
```

Then:

```java
return ResponseUtil.success(json);
```

Cleaner.

---

# Production Example

Movie Ticket Booking API

Request:

```http
POST /bookings
```

Body:

```json
{
  "movieId":101,
  "seat":"A1"
}
```

Flow:

```text
Client
 ↓
API Gateway
 ↓
Booking Lambda
 ↓
Booking Service
 ↓
DynamoDB
 ↓
Response
```

---

# Mermaid Architecture

```mermaid
flowchart TD

A[Client]
--> B[API Gateway]

B --> C[Booking Lambda]

C --> D[Booking Service]

D --> E[DynamoDB]

E --> D

D --> C

C --> B

B --> A
```

---

# Real-Time Use Case

Imagine you're building a logistics application (similar to the one you mentioned wanting to build).

Create Order:

```http
POST /orders
```

Architecture:

```text
Mobile App
 ↓
API Gateway
 ↓
Order Lambda
 ↓
DynamoDB
 ↓
SQS
 ↓
Dispatch Lambda
```

API Gateway becomes your public REST layer.

Lambda becomes your business layer.

---

# Interview-Ready Answer

### How does API Gateway integrate with Lambda?

API Gateway receives HTTP requests and transforms them into event objects such as `APIGatewayProxyRequestEvent`. Lambda processes the event and returns an `APIGatewayProxyResponseEvent`, which API Gateway converts back into an HTTP response for the client.

---

# Common & Tricky Interview Questions

### Q1: Why do we need API Gateway if we already have Lambda?

**Answer:**

Lambda only executes code. It does not provide HTTP endpoints, routing, authentication, throttling, caching, or SSL termination. API Gateway provides those capabilities.

---

### Q2: How do you read path variables in Lambda?

```java
request.getPathParameters().get("id");
```

---

### Q3: How do you read query parameters?

```java
request.getQueryStringParameters();
```

---

### Q4: How do you return HTTP status codes?

```java
new APIGatewayProxyResponseEvent()
      .withStatusCode(200);
```

---

### Q5: What AWS class represents an API Gateway request?

```java
APIGatewayProxyRequestEvent
```

---

## Next Topic

Next we'll learn **S3 → Lambda** and build a practical project:

```text
Upload CSV
      ↓
S3
      ↓
Lambda
      ↓
Read File
      ↓
Store Results
```

This is one of the most common production Lambda patterns used for file processing, image processing, report generation, and document ingestion systems.