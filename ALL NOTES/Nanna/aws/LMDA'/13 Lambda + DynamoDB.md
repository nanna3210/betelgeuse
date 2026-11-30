---
notion_page_id: 3f5db6aa-17a8-8144-9be6-dd25f373fcf2
---
# AWS Lambda Mastery — Part 12: Lambda + DynamoDB

If Spring Boot developers have:

```text
Spring Boot + MySQL
```

Serverless developers have:

```text
Lambda + DynamoDB
```

This is probably the most common AWS serverless combination.

---

# Why DynamoDB?

Let's first understand why AWS created DynamoDB.

Imagine a Lambda function.

```text
Request
 ↓
Lambda
 ↓
Database
```

Lambda can scale from:

```text
10 Requests
```

to

```text
100,000 Requests
```

within seconds.

---

Now imagine using MySQL.

```text
100,000 Lambdas
        ↓
100,000 Database Connections
```

MySQL starts crying 😄

---

Traditional databases have:

```text
Connection Limits
Connection Pools
Scaling Challenges
```

---

AWS wanted:

```text
Massive Scale
No Connection Management
Serverless
```

Result:

```text
DynamoDB
```

---

# What Is DynamoDB?

DynamoDB is:

```text
NoSQL Key-Value Database
```

Think:

```text
HashMap On Steroids
```

distributed across AWS infrastructure.

---

Unlike MySQL:

```sql
SELECT * FROM employees
WHERE employee_id = 101;
```

DynamoDB focuses on:

```text
Primary Key Lookups
```

which are extremely fast.

---

# DynamoDB vs MySQL

|MySQL|DynamoDB|
|---|---|
|Tables|Tables|
|Rows|Items|
|Columns|Attributes|
|Joins|No Joins|
|SQL|No SQL|
|Fixed Schema|Flexible Schema|
|Connections|No Connections|

---

# Employee Table Example

MySQL

|employee_id|name|department|
|---|---|---|
|101|Nanna|Engineering|

---

DynamoDB Item

```json
{
  "employeeId":101,
  "name":"Nanna",
  "department":"Engineering"
}
```

Looks like JSON.

---

# The Most Important Concept

# Partition Key

Everything revolves around this.

Suppose table:

```text
Employees
```

Partition Key:

```text
employeeId
```

---

Item

```json
{
  "employeeId":101,
  "name":"Nanna"
}
```

---

Retrieval:

```text
employeeId = 101
```

Very fast.

---

Think:

```java
HashMap<Long, Employee>
```

Lookup.

---

# Why Is It Fast?

Internally DynamoDB hashes:

```text
employeeId
```

and immediately knows:

```text
Which partition contains the item
```

No table scan.

---

# Real Example

Table:

```text
Employees
```

Partition Key:

```text
employeeId
```

Items:

```json
{
  "employeeId":101
}
```

```json
{
  "employeeId":102
}
```

```json
{
  "employeeId":103
}
```

---

Get:

```text
employeeId = 102
```

Direct lookup.

Milliseconds.

---

# First Lambda + DynamoDB

---

# Create DynamoDB Client

Create once.

Not inside handler.

```java
private final DynamoDbClient dynamoDbClient =
        DynamoDbClient.builder()
                      .build();
```

Remember warm starts.

---

Bad

```java
handleRequest() {

    DynamoDbClient client =
            DynamoDbClient.builder()
                          .build();
}
```

Creates client every invocation.

---

Good

```java
private final DynamoDbClient client =
        DynamoDbClient.builder()
                      .build();
```

Reuse.

---

# Put Item

Equivalent of:

```sql
INSERT INTO employee ...
```

---

Employee:

```json
{
  "employeeId":"101",
  "name":"Nanna",
  "department":"Engineering"
}
```

---

Code

```java
Map<String, AttributeValue> item =
        new HashMap<>();

item.put(
    "employeeId",
    AttributeValue.builder()
                  .s("101")
                  .build()
);

item.put(
    "name",
    AttributeValue.builder()
                  .s("Nanna")
                  .build()
);

item.put(
    "department",
    AttributeValue.builder()
                  .s("Engineering")
                  .build()
);
```

---

Save

```java
PutItemRequest request =
        PutItemRequest.builder()
            .tableName("Employees")
            .item(item)
            .build();

dynamoDbClient.putItem(request);
```

---

Equivalent SQL

```sql
INSERT INTO employees
VALUES(101,'Nanna','Engineering');
```

---

# Get Item

Equivalent of:

```sql
SELECT *
FROM employees
WHERE employee_id = 101;
```

---

Key

```java
Map<String, AttributeValue> key =
        Map.of(
            "employeeId",
            AttributeValue.builder()
                          .s("101")
                          .build()
        );
```

---

Request

```java
GetItemRequest request =
        GetItemRequest.builder()
            .tableName("Employees")
            .key(key)
            .build();
```

---

Execute

```java
GetItemResponse response =
        dynamoDbClient.getItem(request);
```

---

Result

```java
String name =
        response.item()
                .get("name")
                .s();
```

Output:

```text
Nanna
```

---

# Lambda Flow

```text
API Gateway
      ↓
Employee Lambda
      ↓
DynamoDB
      ↓
Response
```

---

# Employee Service

```java
public Employee findEmployee(
        String employeeId) {

    GetItemResponse response =
            dynamoDbClient.getItem(...);

    return map(response);
}
```

---

Handler

```java
public EmployeeResponse handleRequest(
        EmployeeRequest request,
        Context context) {

    return employeeService.findEmployee(
            request.getEmployeeId());
}
```

Looks exactly like Spring Boot.

Only database changed.

---

# Update Item

Equivalent SQL

```sql
UPDATE employees
SET department='HR'
WHERE employee_id=101;
```

---

DynamoDB

```java
UpdateItemRequest request =
        UpdateItemRequest.builder()
            .tableName("Employees")
            .key(key)
            .updateExpression(
                    "SET department = :dept")
            .expressionAttributeValues(
                    values)
            .build();
```

---

# Delete Item

Equivalent SQL

```sql
DELETE FROM employees
WHERE employee_id=101;
```

---

DynamoDB

```java
DeleteItemRequest request =
        DeleteItemRequest.builder()
            .tableName("Employees")
            .key(key)
            .build();
```

---

# Important Difference

MySQL:

```sql
SELECT *
FROM employees
WHERE name='Nanna';
```

Easy.

---

DynamoDB:

Not efficient unless designed for it.

Because DynamoDB is optimized for:

```text
Primary Key Access
```

not arbitrary searches.

---

# Design First, Query Later

In MySQL:

```text
Create Table
Later Write Queries
```

---

In DynamoDB:

```text
Know Queries First
Then Design Table
```

Huge mindset shift.

---

# Real Logistics Example

Orders table.

---

Partition Key

```text
orderId
```

Item

```json
{
  "orderId":"ORD-101",
  "customer":"Ramesh",
  "amount":500
}
```

---

Lambda

```text
API Gateway
 ↓
Order Lambda
 ↓
DynamoDB
```

---

Get Order

```text
orderId = ORD-101
```

Direct lookup.

Very fast.

---

# Why DynamoDB Works So Well With Lambda

No connection pool.

No JDBC.

No HikariCP.

No connection exhaustion.

---

Traditional

```text
Lambda
 ↓
MySQL
 ↓
Connection Pool
```

Potential issues.

---

Serverless

```text
Lambda
 ↓
DynamoDB
```

AWS manages everything.

---

# Mermaid Architecture

```mermaid
flowchart TD

A[Client]
--> B[API Gateway]

B --> C[Employee Lambda]

C --> D[DynamoDB]

D --> C

C --> B

B --> A
```

---

# Interview-Ready Answer

### Why is DynamoDB commonly used with Lambda?

DynamoDB is fully managed, serverless, highly scalable, and does not require connection management. It can scale automatically alongside Lambda and provides single-digit millisecond performance for key-based access patterns.

---

# Common & Tricky Interview Questions

### Q1: What is a Partition Key?

The primary key attribute used by DynamoDB to determine where data is stored and how it is retrieved efficiently.

---

### Q2: Why doesn't DynamoDB suffer from connection exhaustion?

Because applications interact with DynamoDB through AWS APIs rather than maintaining traditional database connections.

---

### Q3: Why is DynamoDB considered query-first design?

Because access patterns should be identified before designing the table schema, unlike relational databases where schemas are often designed first.

---

### Q4: Why create DynamoDbClient outside the handler?

To reuse the client across warm invocations and reduce object creation overhead.

---

### Q5: Can DynamoDB replace MySQL?

Sometimes.

For:

- Event-driven systems
    
- Serverless systems
    
- High-scale workloads
    

Yes.

For:

- Complex joins
    
- Relational modeling
    
- Heavy transactional queries
    

Often no.

---

# Next Topic (Most Important DynamoDB Concept)

Before touching production DynamoDB, you must understand:

```text
Partition Key
+
Sort Key
```

This is the foundation of DynamoDB table design.

We'll cover:

- Composite Keys
    
- One-to-Many Modeling
    
- Query vs Scan
    
- GSIs
    
- Real Banking Examples
    
- Real E-commerce Examples
    
- Single Table Design Foundations
    

This is where DynamoDB starts becoming architect-level knowledge rather than simple CRUD.