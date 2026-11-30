---
notion_page_id: 3f5db6aa-17a8-81ed-9a9c-e6500e5f8bc9
---
# AWS Lambda Mastery — Part 6: Event Sources (The Heart of Lambda)

Up to now we've been calling:

```java
handler.handleRequest(request, context);
```

manually.

But in real life, nobody logs into AWS and manually calls Lambda.

Something triggers it.

That "something" is called an **Event Source**.

---

# What Is An Event Source?

An event source is any AWS service (or external system) that invokes your Lambda.

Think:

```text
Event Happens
      ↓
Lambda Invoked
      ↓
Business Logic Executes
```

Without event sources, Lambda is just a Java class sitting in AWS.

---

# Spring Boot vs Lambda

### Spring Boot

```text
Client
 ↓
Controller
 ↓
Service
 ↓
Response
```

The application waits forever for requests.

---

### Lambda

```text
Event
 ↓
Lambda
 ↓
Response
```

Lambda sleeps until an event occurs.

---

# Most Important Event Sources

In enterprise applications, you'll encounter these repeatedly:

```text
1. API Gateway
2. S3
3. SQS
4. SNS
5. EventBridge
```

If you master these five, you can build most serverless systems.

---

# 1. API Gateway → Lambda

This is the most familiar one for Spring Boot developers.

---

## Traditional Spring Boot

```text
Client
 ↓
Employee Controller
 ↓
Employee Service
```

---

## Lambda Version

```text
Client
 ↓
API Gateway
 ↓
Lambda
 ↓
Employee Service
```

---

# Example

User calls:

```http
GET /employees/101
```

Flow:

```text
Browser
 ↓
API Gateway
 ↓
Lambda
 ↓
Response
```

---

# Real Example

Movie Ticket Booking System:

```text
User Books Ticket
 ↓
API Gateway
 ↓
Booking Lambda
 ↓
DynamoDB
```

---

# Why API Gateway?

Lambda cannot expose URLs by itself.

Lambda is merely code.

API Gateway provides:

```text
HTTPS Endpoint
Authentication
Rate Limiting
Caching
Routing
```

Think:

```text
Spring Controller
=
API Gateway + Lambda
```

---

# 2. S3 → Lambda

One of the most common patterns.

---

Imagine:

User uploads:

```text
employees.csv
```

to S3.

---

Flow:

```text
User
 ↓
S3 Bucket
 ↓
Lambda Triggered
 ↓
Process File
```

---

# Example

Upload:

```text
employees.csv
```

Lambda:

```java
Read File
Count Records
Store Result
```

---

# Real Enterprise Use Cases

### Resume Processing

```text
Candidate Uploads Resume
 ↓
S3
 ↓
Lambda
 ↓
Extract Text
 ↓
Store Database
```

---

### Image Processing

```text
Upload Image
 ↓
S3
 ↓
Lambda
 ↓
Resize Image
 ↓
Save Thumbnail
```

---

# Why This Is Powerful

No polling.

No scheduler.

No cron job.

AWS automatically invokes Lambda.

---

# 3. SQS → Lambda

This is where enterprise systems become interesting.

---

# What Is SQS?

SQS = Queue.

Imagine:

```text
Order Created
```

But payment service is busy.

Instead of processing immediately:

```text
Store Message In Queue
```

---

Flow:

```text
Application
 ↓
SQS Queue
 ↓
Lambda
 ↓
Processing
```

---

# Example

User books movie ticket.

Booking Service:

```text
Create Booking
 ↓
Send Message To SQS
```

Message:

```json
{
  "bookingId":1001
}
```

---

Lambda:

```text
Read Message
 ↓
Process Payment
```

---

# Why Use SQS?

Without queue:

```text
Booking Service
 ↓
Payment Service
```

If Payment Service fails:

```text
Booking Fails
```

---

With SQS:

```text
Booking Service
 ↓
Queue
 ↓
Lambda
 ↓
Payment
```

Booking succeeds even if processing happens later.

---

# Important Concept

SQS provides:

```text
Durability
Retries
Decoupling
Buffering
```

Senior engineers use SQS heavily.

---

# 4. SNS → Lambda

SNS is different.

Many developers confuse SNS and SQS.

---

# SQS

```text
One Message
 ↓
One Consumer
```

---

# SNS

```text
One Message
 ↓
Many Consumers
```

---

# Example

Order Created

```text
Order Service
 ↓
SNS Topic
```

SNS distributes to:

```text
Email Service
Notification Service
Analytics Service
Billing Service
```

---

Visual:

```text
          SNS
         / | \
        /  |  \
       ↓   ↓   ↓
   Lambda Lambda Lambda
```

---

# Real Example

Movie Ticket Purchased

```text
Booking Lambda
 ↓
SNS Topic
```

Subscribers:

```text
Send Email
Update Analytics
Generate Invoice
```

All triggered simultaneously.

---

# Why SNS?

Instead of:

```java
sendEmail();

updateAnalytics();

generateInvoice();
```

inside one service.

Use:

```text
Publish Event
```

Everyone interested receives it.

This is Event-Driven Architecture.

---

# 5. EventBridge → Lambda

EventBridge is AWS's modern event bus.

Think:

```text
System Event
 ↓
EventBridge
 ↓
Interested Consumers
```

---

# Example

Order Created Event

```json
{
  "eventType":"ORDER_CREATED",
  "orderId":1001
}
```

---

Flow:

```text
Application
 ↓
EventBridge
 ↓
Lambda
```

---

# Scheduled Jobs

EventBridge can also replace cron jobs.

---

Every day:

```text
10:00 PM
```

Trigger:

```text
Generate Report Lambda
```

---

Visual:

```text
10 PM Daily
 ↓
EventBridge
 ↓
Lambda
```

---

# Spring Boot Equivalent

Instead of:

```java
@Scheduled(
    cron = "0 0 22 * * *"
)
```

Use:

```text
EventBridge Schedule
 ↓
Lambda
```

---

# Comparing Event Sources

|Event Source|Purpose|
|---|---|
|API Gateway|REST APIs|
|S3|File Processing|
|SQS|Queue Processing|
|SNS|Pub/Sub|
|EventBridge|Events & Scheduling|

---

# Real Production Architecture

Let's redesign your Movie Ticket Booking System.

```text
User
 ↓
API Gateway
 ↓
Booking Lambda
 ↓
DynamoDB
 ↓
SNS
 ├── Email Lambda
 ├── Analytics Lambda
 └── Invoice Lambda
```

---

Or more resilient:

```text
User
 ↓
API Gateway
 ↓
Booking Lambda
 ↓
SQS
 ↓
Payment Lambda
 ↓
SNS
 ├── Email Lambda
 ├── Analytics Lambda
 └── Invoice Lambda
```

This architecture scales automatically.

No servers.

No load balancers.

No Kubernetes.

AWS manages everything.

---

# The Most Important Insight

As a Spring Boot developer, you naturally think:

```text
Request
 ↓
Controller
 ↓
Service
 ↓
Response
```

Lambda engineers think:

```text
Event
 ↓
Lambda
 ↓
Event
 ↓
Lambda
 ↓
Event
 ↓
Lambda
```

Everything revolves around events.

This mindset shift is what separates serverless architecture from traditional microservices.

---

# Interview Questions

### What are the most common Lambda event sources?

Answer:

- API Gateway
    
- S3
    
- SQS
    
- SNS
    
- EventBridge
    

---

### Difference between SNS and SQS?

|SNS|SQS|
|---|---|
|One-to-many|One-to-one|
|Pub/Sub|Queue|
|Push|Pull (Lambda polls)|
|Fan-out|Buffering|

---

### When would you use SQS with Lambda?

Answer:

Use SQS when you need reliable asynchronous processing, buffering, retries, decoupling between services, and protection against traffic spikes.

---

# Next Topic (Critical for Enterprise Systems)

Now we'll go deep into **API Gateway + Lambda** and build a real REST API.

You'll learn:

```text
Client
 ↓
API Gateway
 ↓
Lambda
 ↓
JSON Response
```

including:

- GET APIs
    
- POST APIs
    
- Path Variables
    
- Query Parameters
    
- Request Body
    
- Status Codes
    
- Error Handling
    

This is usually the first production use case every Java developer builds with Lambda.