---
notion_page_id: 3f5db6aa-17a8-81bc-ad7d-cf5d7f65ae98
---
# AWS Lambda Mastery — Part 2: Lambda Invocation Lifecycle

This is one of the most important topics in Lambda.

Why?

Because almost every performance issue, optimization, cold start problem, and interview question revolves around understanding:

> **What exactly happens when a Lambda function is invoked?**

---

# First Request Comes In

Suppose a user calls:

```http
GET /employees/101
```

Architecture:

```text
Client
 ↓
API Gateway
 ↓
Lambda
```

The request reaches AWS Lambda.

Now AWS asks:

```text
Do I already have a running execution environment?
```

Possible answers:

```text
1. No
2. Yes
```

This leads to two situations:

- Cold Start
    
- Warm Start
    

---

# Scenario 1 — Cold Start

Imagine you just deployed the Lambda.

Nobody has called it yet.

Request arrives:

```text
GET /employees/101
```

AWS checks:

```text
Any existing environment?
```

Answer:

```text
No
```

AWS must create one.

---

# What Happens Internally?

AWS creates an execution environment.

Think of it like:

```text
Tiny Temporary Server
```

Then:

```text
Allocate Memory
 ↓
Create Container
 ↓
Start Runtime
 ↓
Load Your Code
 ↓
Execute Handler
```

For Java:

```text
Create Container
 ↓
Start JVM
 ↓
Load Classes
 ↓
Initialize Objects
 ↓
Run Handler
```

This startup work takes time.

This delay is called:

# Cold Start

---

# Visualizing Cold Start

```text
Request Arrives
 ↓
Create Environment
 ↓
Start JVM
 ↓
Load Classes
 ↓
Initialize Application
 ↓
Run Handler
 ↓
Response
```

Example:

```text
Cold Start Time = 1500 ms
Business Logic = 100 ms
```

Total:

```text
1600 ms
```

User experiences:

```text
1.6 seconds
```

---

# Why Java Has Bigger Cold Starts

Compare:

### Node.js

```text
Runtime Starts Quickly
```

Maybe:

```text
50-100 ms
```

---

### Java

```text
Start JVM
Load Classes
Initialize Framework
```

Maybe:

```text
500 ms
1 second
2 seconds
```

Sometimes more.

---

# Spring Boot Makes It Worse

Consider:

```java
@SpringBootApplication
public class EmployeeApplication {
}
```

When Spring starts:

```text
Scan Components
 ↓
Create Beans
 ↓
Inject Dependencies
 ↓
Initialize Context
 ↓
Start Application
```

This startup is expensive.

A Spring Boot Lambda can have much larger cold starts than a plain Java Lambda.

This is why many Lambda projects use:

```text
Spring Cloud Function
```

instead of a full traditional Spring Boot application.

We'll learn that later.

---

# Scenario 2 — Warm Start

Now imagine another request comes after a few seconds.

AWS asks:

```text
Do I already have an execution environment?
```

Answer:

```text
Yes
```

AWS reuses it.

No JVM startup.

No class loading.

No initialization.

Only:

```text
Execute Handler
```

---

# Visualizing Warm Start

```text
Request Arrives
 ↓
Reuse Existing Environment
 ↓
Execute Handler
 ↓
Response
```

Example:

```text
Business Logic = 100 ms
```

Total:

```text
100 ms
```

Notice the difference:

```text
Cold Start = 1600 ms
Warm Start = 100 ms
```

Huge improvement.

---

# Real Example

Suppose your Lambda:

```java
public class EmployeeHandler {

    public String handleRequest(String id) {
        return "Employee " + id;
    }

}
```

First request:

```text
GET /employees/101
```

AWS:

```text
Create Environment
Start JVM
Load Handler
Execute
```

Cold Start.

---

Second request:

```text
GET /employees/102
```

AWS:

```text
Reuse Environment
Execute
```

Warm Start.

---

# Execution Environment Reuse

This is where many developers get confused.

Suppose:

```java
public class EmployeeHandler {

    private int counter = 0;

    public String handleRequest(String input) {

        counter++;

        return "Count = " + counter;
    }
}
```

First request:

```text
Count = 1
```

Second request:

```text
Count = 2
```

Third request:

```text
Count = 3
```

Why?

Because AWS reused the same execution environment.

The object remained in memory.

---

# Dangerous Assumption

Many developers see this and think:

```text
Great!
I can store state in memory.
```

Wrong.

Because AWS can destroy the environment at any time.

Suppose:

```text
Request 1
Count = 1

Request 2
Count = 2

Request 3
Count = 3
```

Then AWS removes the environment.

Next request:

```text
Count = 1
```

Again.

Because a new environment was created.

---

# Rule

Treat Lambda as:

```text
Stateless
```

Even if memory sometimes survives.

Never depend on it.

---

# Freeze and Thaw

After a request finishes:

AWS doesn't immediately destroy the environment.

Instead:

```text
Pause It
```

This is called:

# Freeze

---

Visual:

```text
Request Finished
 ↓
Environment Frozen
```

Think:

```text
Laptop Sleep Mode
```

Not turned off.

Just sleeping.

---

Later another request arrives.

AWS may reuse it.

```text
Environment Wakes Up
 ↓
Execute Request
```

This is called:

# Thaw

---

Visual

```text
Request 1
 ↓
Freeze
 ↓
Wait
 ↓
Thaw
 ↓
Request 2
```

This reuse is why warm starts are fast.

---

# Full Lifecycle

```text
Request Arrives
 ↓
Environment Exists?
        |
    +---+---+
    |       |
   No      Yes
    |       |
Cold Start  Warm Start
    |       |
Execute Handler
    |
Return Response
    |
Freeze Environment
    |
Wait For Next Request
```

---

# Enterprise Example

Suppose your booking service Lambda receives:

```text
Booking #1001
```

Cold Start:

```text
Create Environment
Start JVM
Execute Booking Logic
Return Response
Freeze
```

Later:

```text
Booking #1002
```

Warm Start:

```text
Reuse Environment
Execute Booking Logic
Return Response
Freeze
```

No JVM startup this time.

---

# Why This Matters for Spring Developers

Because startup time becomes critical.

In a traditional Spring Boot application:

```text
Startup = 30 seconds
```

Nobody cares.

It starts once.

Runs for months.

---

In Lambda:

```text
Startup = Every Cold Start
```

Now startup speed matters a lot.

This is why AWS introduced:

- Provisioned Concurrency
    
- SnapStart
    
- GraalVM Native Images
    

All designed to reduce Java cold starts.

We'll cover them later.

---

# What You Should Remember

### Cold Start

```text
New Environment Created
Runtime Starts
Code Loaded
Handler Executes
```

Slower.

---

### Warm Start

```text
Existing Environment Reused
Handler Executes
```

Faster.

---

### Freeze

```text
Environment Paused
```

---

### Thaw

```text
Environment Reused
```

---

### Golden Rule

Never rely on in-memory state.

Use:

- DynamoDB
    
- MySQL
    
- Redis
    
- S3
    

for persistent data.

---

# Interview Question

### What is a Cold Start in AWS Lambda?

**Answer:**

A cold start occurs when AWS Lambda receives a request and no existing execution environment is available. AWS must create a new environment, initialize the runtime, load the function code, and then execute the handler. This initialization delay increases the response time of the first invocation.

---

## Next Topic

**Lambda Execution Environment Deep Dive**

We'll examine:

```text
Handler
Context Object
Memory Allocation
Timeouts
CPU Allocation
Concurrency
```

and see exactly what resources a Lambda function gets during execution.