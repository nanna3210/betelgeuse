---
notion_page_id: 3f5db6aa-17a8-8193-a549-cf7fad5eb151
---
# AWS Lambda Mastery — Part 3: Lambda Execution Environment Deep Dive

Now we know:

```text
Request
 ↓
Lambda Executes
 ↓
Response
```

But what exactly does AWS give your function during execution?

Think of Lambda as a **temporary machine** AWS creates for your code.

When AWS creates an execution environment, it provides:

```text
Memory
CPU
Disk Space
Runtime
Network Access
Timeout
Context Information
```

Let's understand each one.

---

# 1. Memory

When creating a Lambda, you choose memory.

Examples:

```text
128 MB
256 MB
512 MB
1024 MB
2048 MB
4096 MB
10240 MB
```

This is not just RAM.

A very important thing happens.

---

# CPU Is Tied To Memory

Many developers think:

```text
Memory only affects RAM
```

Wrong.

In Lambda:

```text
More Memory
      ↓
More CPU
```

AWS automatically increases CPU power.

---

Example

### Lambda A

```text
128 MB
```

May get:

```text
Less CPU
```

---

### Lambda B

```text
2048 MB
```

Gets:

```text
Much More CPU
```

---

# Real Example

Suppose your code processes a CSV.

```java
for(Employee e : employees){
    process(e);
}
```

100000 records.

---

At:

```text
128 MB
```

Execution:

```text
15 seconds
```

---

At:

```text
1024 MB
```

Execution:

```text
3 seconds
```

Because CPU also increased.

---

# Important Interview Question

### Does increasing Lambda memory only increase RAM?

Answer:

> No. Increasing memory also increases the CPU resources allocated to the function, often resulting in faster execution times.

---

# 2. Timeout

Every Lambda has a maximum execution time.

Default:

```text
3 Seconds
```

Maximum:

```text
15 Minutes
```

---

Example

You configured:

```text
Timeout = 5 seconds
```

Lambda starts.

Your code:

```java
Thread.sleep(10000);
```

10 seconds.

AWS waits:

```text
5 seconds
```

Then:

```text
Execution terminated
```

Error:

```text
Task timed out
```

---

# Spring Developer Analogy

Imagine this REST endpoint:

```java
@GetMapping("/report")
public String generateReport() {
    ...
}
```

If report generation takes:

```text
20 minutes
```

Lambda is probably the wrong choice.

Use:

- ECS
    
- EC2
    
- Batch Processing
    

instead.

---

# 3. Ephemeral Storage (/tmp)

Lambda gets temporary disk storage.

Location:

```text
/tmp
```

Default:

```text
512 MB
```

Can be increased.

---

Example

```java
Files.write(
   Path.of("/tmp/report.csv"),
   data
);
```

Works.

---

After Lambda dies:

```text
File disappears
```

Because storage is temporary.

---

# Practical Use Cases

### Image Processing

```text
Download Image
 ↓
Store in /tmp
 ↓
Resize
 ↓
Upload to S3
```

---

### PDF Generation

```text
Generate PDF
 ↓
Store in /tmp
 ↓
Upload to S3
```

---

# Never Store Permanent Data Here

Bad:

```text
/tmp/customer.db
```

Assuming it exists forever.

Lambda can disappear anytime.

---

# 4. Runtime

AWS provides language runtimes.

Examples:

- Java
    
- Python
    
- Node.js
    
- .NET
    
- Go
    

For us:

```text
Java 17
Java 21
```

---

AWS creates:

```text
Container
 ↓
Java Runtime
 ↓
Your Code
```

---

# 5. Network Access

By default Lambda can:

```text
Call APIs
Access AWS Services
Reach Internet
```

---

Example

```java
restTemplate.getForObject(
   "https://api.weather.com",
   String.class
);
```

Works.

---

Lambda can call:

- DynamoDB
    
- S3
    
- SQS
    
- SNS
    
- RDS
    

---

# 6. Context Object

Every invocation gets a Context object.

Example:

```java
public class EmployeeHandler
        implements RequestHandler<String,String> {

    @Override
    public String handleRequest(
            String input,
            Context context) {

        return "Hello";
    }
}
```

---

Context contains execution information.

Think:

```text
Metadata About Current Invocation
```

---

# Request ID

```java
context.getAwsRequestId();
```

Example:

```text
8f6b2a44-1234-5678
```

Every invocation gets a unique ID.

Useful for debugging.

---

Example Log

```java
System.out.println(
    context.getAwsRequestId()
);
```

Output:

```text
RequestId:
8f6b2a44-1234-5678
```

---

# Remaining Time

One of the most useful methods.

```java
context.getRemainingTimeInMillis();
```

Suppose:

```text
Timeout = 30 seconds
```

Current remaining:

```text
5000 ms
```

Meaning:

```text
5 seconds left
```

---

Real Production Example

Before calling a slow external API:

```java
if(context.getRemainingTimeInMillis()
      < 3000){
    return;
}
```

Avoid timeout failures.

---

# Logger

Instead of:

```java
System.out.println();
```

Use:

```java
context.getLogger().log("Started");
```

Logs go directly to:

```text
CloudWatch Logs
```

---

# Function Name

```java
context.getFunctionName();
```

Returns:

```text
employee-service
```

Useful when sharing code across environments.

---

# Memory Limit

```java
context.getMemoryLimitInMB();
```

Output:

```text
1024
```

Useful for diagnostics.

---

# Real Enterprise Example

Suppose:

```text
Booking Lambda
```

Configuration:

```text
Memory: 1024 MB
Timeout: 30 sec
Runtime: Java 21
```

Request arrives:

```text
Book Ticket #1001
```

AWS creates:

```text
Container
Memory
CPU
Java Runtime
Temporary Storage
Context Object
```

Then:

```java
handleRequest(event, context)
```

executes.

After completion:

```text
Response Returned
Environment Frozen
```

---

# Most Important Lesson

As a Spring Boot developer you're used to:

```java
Runtime.getRuntime().availableProcessors()
```

being relatively stable.

In Lambda:

```text
CPU depends on memory configuration
```

This is why performance tuning often starts with:

```text
Increase Memory
Measure Duration
```

rather than changing code.

---

# What You Should Remember

### Memory

```text
More Memory
     ↓
More CPU
```

---

### Timeout

```text
Default = 3 sec
Maximum = 15 min
```

---

### Storage

```text
/tmp
```

Temporary only.

---

### Context Object

Provides:

```text
Request ID
Remaining Time
Logger
Function Name
Memory Limit
```

---

### Runtime

```text
Java Runtime
↓
Your Handler Executes
```

---

# Interview Questions

### What is the Context object in Lambda?

**Answer:**

The Context object provides runtime information about the current invocation, including request ID, remaining execution time, function name, memory limit, and logging capabilities.

---

### What happens when Lambda memory is increased?

**Answer:**

Increasing memory increases both RAM and CPU resources allocated to the function. This often reduces execution time and can improve overall performance.

---

## Next Topic (Very Important)

**Lambda Handler**

We'll build our first real Java Lambda and learn:

```text
RequestHandler
RequestStreamHandler
Input Events
Output Responses
Handler Signatures
```

This is where actual Lambda coding begins.