---
notion_page_id: 3f5db6aa-17a8-8159-bee0-f305b11c2063
---
# AWS Lambda Mastery — Part 17: Cold Starts, Warm Starts, Provisioned Concurrency & SnapStart

This is one of the most important topics for **Java developers using Lambda**.

A Node.js developer might notice cold starts occasionally.

A Java developer notices them immediately.

Why?

Because:

```text
JVM Startup
Class Loading
Dependency Initialization
Spring Context Creation
```

all take time.

---

# First Understand What Happens During Invocation

Request arrives:

```text
API Gateway
     ↓
Lambda
```

AWS asks:

```text
Do I already have
an execution environment?
```

---

Possible answers:

```text
YES
```

or

```text
NO
```

---

This creates:

```text
Warm Start
```

or

```text
Cold Start
```

---

# Cold Start

Suppose:

```text
Fresh Deployment
```

or

```text
Function Idle For Long Time
```

---

Request arrives.

AWS has no execution environment.

So AWS must create one.

---

Flow

```text
Request Arrives
       ↓
Create Environment
       ↓
Start Runtime
       ↓
Start JVM
       ↓
Load Classes
       ↓
Initialize Objects
       ↓
Execute Handler
```

This is called:

# Cold Start

---

Visual

```text
Request
   ↓
[Cold Start]
   ↓
Response
```

---

# Real Java Example

Lambda contains:

```java
ObjectMapper mapper =
        new ObjectMapper();
```

---

Plus:

```java
DynamoDbClient client
```

---

Plus:

```java
Several Services
```

---

During cold start AWS must initialize everything.

---

Time might be:

```text
500 ms
1000 ms
2000 ms
```

depending on application size.

---

# Spring Boot Is Worse

Normal Lambda:

```text
Start JVM
Load Classes
Execute
```

---

Spring Boot Lambda:

```text
Start JVM
Scan Components
Create Beans
Dependency Injection
Create Context
Execute
```

More work.

Longer cold starts.

---

# Warm Start

Now suppose another request arrives.

AWS already has:

```text
Execution Environment
```

available.

---

Flow

```text
Request Arrives
       ↓
Reuse Environment
       ↓
Execute Handler
```

---

No JVM startup.

No class loading.

No initialization.

---

Visual

```text
Request
   ↓
[Warm Start]
   ↓
Response
```

---

# Example

Cold Start

```text
1500 ms
```

Business logic:

```text
100 ms
```

Total:

```text
1600 ms
```

---

Warm Start

Business logic:

```text
100 ms
```

Total:

```text
100 ms
```

Huge difference.

---

# Why Warm Starts Matter

Remember this code:

```java
private final DynamoDbClient client =
        DynamoDbClient.builder()
                      .build();
```

---

First invocation:

```text
Create Client
```

---

Second invocation:

```text
Reuse Client
```

---

Faster.

---

# Common Beginner Mistake

Bad:

```java
public String handleRequest(...) {

    DynamoDbClient client =
        DynamoDbClient.builder()
                      .build();

}
```

---

Every invocation:

```text
Create Client
Again
Again
Again
```

---

Good:

```java
private final DynamoDbClient client =
        DynamoDbClient.builder()
                      .build();
```

---

Created once.

Reused during warm starts.

---

# What Causes Cold Starts?

Main reasons:

---

## Runtime Initialization

```text
Java Runtime
```

must start.

---

## Code Loading

AWS loads:

```text
Your JAR
```

---

## Dependency Loading

Libraries:

```text
AWS SDK
Jackson
Spring
Apache HTTP Client
```

must load.

---

## Framework Startup

Especially:

```text
Spring Boot
```

---

# Why Java Is Slower Than Node.js

Node:

```text
Start Runtime
Execute
```

Very lightweight.

---

Java:

```text
Start JVM
Load Classes
Initialize Framework
Execute
```

Much heavier.

---

# Provisioned Concurrency

AWS created this feature to eliminate cold starts.

---

Normal Lambda

```text
No Request
      ↓
No Environment
```

---

Request arrives:

```text
Cold Start
```

---

Provisioned Concurrency

AWS keeps environments ready.

---

Visual

```text
Environment Ready
Environment Ready
Environment Ready
```

waiting.

---

Request arrives:

```text
Reuse Ready Environment
```

Immediately.

---

No cold start.

---

# Example

Provisioned Concurrency:

```text
5
```

AWS keeps:

```text
5 Warm Environments
```

ready.

---

Requests:

```text
Request 1 → Environment 1

Request 2 → Environment 2

Request 3 → Environment 3
```

No startup delay.

---

# Trade-Off

Normal Lambda:

```text
Pay Only When Invoked
```

---

Provisioned Concurrency:

```text
Pay For Ready Environments
```

even when idle.

---

Faster.

More expensive.

---

# When To Use Provisioned Concurrency

Use when:

```text
Login API
Payment API
Customer Facing APIs
```

need consistent low latency.

---

Avoid for:

```text
Nightly Batch Jobs
```

or

```text
Occasional Tasks
```

---

# SnapStart (Java Superpower)

This is one of the best AWS features for Java.

---

Problem:

Every cold start does:

```text
Start JVM
Load Classes
Initialize Application
```

Again.

---

AWS thought:

```text
What if we do it once
and save the result?
```

---

That's SnapStart.

---

# How SnapStart Works

Publish Lambda version.

AWS:

```text
Start JVM
Load Classes
Initialize Application
```

once.

---

Then:

```text
Take Snapshot
```

of memory.

---

Visual

```text
Initialize
     ↓
Snapshot
     ↓
Save
```

---

Later cold start occurs.

Instead of:

```text
Start JVM Again
```

AWS:

```text
Restore Snapshot
```

---

Much faster.

---

# Without SnapStart

```text
Request
 ↓
Start JVM
 ↓
Load Classes
 ↓
Initialize
 ↓
Execute
```

---

# With SnapStart

```text
Request
 ↓
Restore Snapshot
 ↓
Execute
```

Huge improvement.

---

# Real Numbers

Example:

Without SnapStart:

```text
Cold Start = 2500 ms
```

---

With SnapStart:

```text
Cold Start = 200 ms
```

or lower.

Depends on application.

---

# Why Java Developers Love SnapStart

Because:

```text
Spring
Spring Cloud Function
Large SDKs
```

benefit massively.

---

Many Java Lambdas today use:

```text
SnapStart
```

by default.

---

# Provisioned Concurrency vs SnapStart

This is a favorite interview question.

|Feature|Provisioned Concurrency|SnapStart|
|---|---|---|
|Eliminates Cold Starts|Yes|Reduces Significantly|
|Cost|Higher|Lower|
|Keeps Environment Ready|Yes|No|
|Java Optimization|Good|Excellent|
|Pay While Idle|Yes|No|

---

# Which One Should You Choose?

Most Java Lambdas:

```text
SnapStart First
```

because:

```text
Cheaper
```

and very effective.

---

For ultra-low latency:

```text
Provisioned Concurrency
```

---

For critical APIs:

```text
SnapStart
+
Provisioned Concurrency
```

sometimes together.

---

# Real Enterprise Example

Payment API

Requirements:

```text
Fast Response
No Delays
```

---

Architecture:

```text
API Gateway
      ↓
Payment Lambda
      ↓
SnapStart Enabled
      ↓
Provisioned Concurrency
```

---

Result:

```text
Consistent Low Latency
```

---

# Optimization Best Practices

### Reuse Clients

Good:

```java
private final DynamoDbClient client;
```

---

### Reuse ObjectMapper

Good:

```java
private final ObjectMapper mapper;
```

---

### Initialize Expensive Objects Once

Outside handler.

---

### Avoid Huge Dependencies

Don't include:

```text
50 Libraries
```

if you need:

```text
5 Libraries
```

---

### Use SnapStart

Especially for Java.

---

# Mermaid Visualization

```mermaid
flowchart TD

A[Request]

A --> B{Environment Exists?}

B -->|No| C[Cold Start]

C --> D[JVM Startup]

D --> E[Class Loading]

E --> F[Handler]

B -->|Yes| F

F --> G[Response]
```

---

# Interview-Ready Answer

### What is a Cold Start?

A cold start occurs when AWS Lambda must create a new execution environment, initialize the runtime, load the application code, and then execute the handler because no reusable environment is available.

---

# Common & Tricky Interview Questions

### Q1: Why are Java cold starts slower?

Because Java requires JVM startup, class loading, dependency initialization, and often framework initialization.

---

### Q2: What is a Warm Start?

Reusing an existing execution environment for a new invocation.

---

### Q3: What is Provisioned Concurrency?

A Lambda feature that keeps pre-initialized execution environments ready to serve requests immediately.

---

### Q4: What is SnapStart?

A Java optimization that creates a snapshot of an initialized Lambda execution environment and restores it during future cold starts.

---

### Q5: SnapStart vs Provisioned Concurrency?

SnapStart reduces startup time using snapshots.

Provisioned Concurrency eliminates startup delay by keeping environments ready.

---

# Where You Are Now

You understand:

- Lambda Lifecycle
    
- Event Sources
    
- API Gateway
    
- S3
    
- SQS
    
- SNS
    
- EventBridge
    
- DynamoDB
    
- Streams
    
- IAM
    
- Cold Starts
    
- Warm Starts
    
- Provisioned Concurrency
    
- SnapStart
    

At this point, you're ready to start learning what many companies actually use for Java:

```text
Spring Cloud Function + AWS Lambda
```

This is the bridge between your Spring Boot experience and production-grade Lambda development. It lets you write Spring-style code while still benefiting from Lambda's serverless model.