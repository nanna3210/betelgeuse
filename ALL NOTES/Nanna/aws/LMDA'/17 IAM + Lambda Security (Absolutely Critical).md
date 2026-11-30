---
notion_page_id: 3f5db6aa-17a8-81f3-b58b-e373c4394b2a
---
# AWS Lambda Mastery — Part 16: IAM + Lambda Security (Absolutely Critical)

Many developers think:

```text
Lambda
DynamoDB
S3
SQS
```

are the difficult parts.

Actually, in real projects, most beginner issues look like:

```text
AccessDeniedException
```

😄

Why?

Because AWS follows:

# Default Deny

Unless explicitly allowed:

```text
Access = Denied
```

---

# What Is IAM?

IAM = Identity and Access Management

Think of IAM as:

```text
Security Guard Of AWS
```

Before any AWS service does anything:

IAM asks:

```text
Are you allowed?
```

---

# Real World Analogy

Imagine a company.

Employees:

```text
Developer
Manager
HR
Finance
```

---

Can HR access payroll?

Maybe.

---

Can a developer access payroll?

Probably not.

---

Same idea in AWS.

Every identity gets permissions.

---

# Three Things To Remember

IAM revolves around:

```text
Users
Roles
Policies
```

---

# IAM User

Represents:

```text
Human
```

Example:

```text
Nanna
```

Logs into AWS Console.

---

Think:

```text
Developer Account
```

---

# IAM Role

Represents:

```text
AWS Service
```

Most important for Lambda.

---

Example:

```text
Lambda Function
```

needs:

```text
Read DynamoDB
Write S3
Send SQS Messages
```

---

Lambda doesn't use an IAM User.

Lambda assumes an:

# IAM Role

---

# IAM Policy

Policy defines:

```text
What actions are allowed?
```

Example:

```json
{
  "Effect":"Allow",
  "Action":"dynamodb:GetItem",
  "Resource":"..."
}
```

Meaning:

```text
Can Read DynamoDB Item
```

---

# Relationship

```text
Policy
   ↓
Attached To
   ↓
Role
   ↓
Assumed By
   ↓
Lambda
```

This flow appears everywhere.

---

# First Lambda Security Example

Suppose:

```text
Employee Lambda
```

needs:

```text
Read Employees Table
```

---

Lambda code:

```java
dynamoDbClient.getItem(...)
```

---

Question:

Can Lambda access DynamoDB?

IAM asks:

```text
Does role allow it?
```

---

If YES:

```text
Request Succeeds
```

---

If NO:

```text
AccessDeniedException
```

---

# Lambda Execution Role

This is one of the most important concepts.

Every Lambda runs using:

```text
Execution Role
```

---

Visual

```text
Lambda
   ↓
Assume Role
   ↓
Receive Permissions
```

---

Example

```text
EmployeeLambdaRole
```

Permissions:

```text
Read Employees Table
Write CloudWatch Logs
```

---

Lambda automatically gets those permissions.

---

# Trust Policy

Another important concept.

Question:

```text
Who can assume this role?
```

Answer:

Trust Policy decides.

---

Example

```json
{
  "Principal":{
      "Service":"lambda.amazonaws.com"
  }
}
```

Meaning:

```text
AWS Lambda
Can Use This Role
```

---

Without trust policy:

```text
Lambda Cannot Assume Role
```

Function won't start.

---

# Visualizing Trust Policy

```text
Lambda
   ↓
Can I Use This Role?
   ↓
Trust Policy
   ↓
YES
```

---

# Lambda → CloudWatch

Many beginners don't know:

Lambda needs permissions just to write logs.

---

Example

```java
context.getLogger()
       .log("Hello");
```

---

CloudWatch write requires:

```text
logs:CreateLogGroup

logs:CreateLogStream

logs:PutLogEvents
```

---

AWS provides:

```text
AWSLambdaBasicExecutionRole
```

which contains these.

---

Almost every Lambda gets this policy.

---

# Lambda → DynamoDB

Suppose:

```java
dynamoDbClient.getItem(...)
```

---

Required permission:

```json
{
  "Effect":"Allow",
  "Action":"dynamodb:GetItem",
  "Resource":"EmployeesTable"
}
```

---

Without it:

```text
AccessDeniedException
```

---

# Principle Of Least Privilege

Architects love this concept.

---

Bad

```json
{
  "Effect":"Allow",
  "Action":"*",
  "Resource":"*"
}
```

Meaning:

```text
Can Do Everything
```

Dangerous.

---

Good

```json
{
  "Effect":"Allow",
  "Action":"dynamodb:GetItem",
  "Resource":"EmployeesTable"
}
```

Only what is needed.

---

Rule:

```text
Give Minimum Permissions Required
```

Always.

---

# Example

Employee Lookup Lambda

Needs:

```text
Read Employee
```

---

Good

```text
GetItem
Query
```

---

Bad

```text
DeleteTable
CreateTable
DeleteItem
```

Not needed.

---

# Lambda → S3

Suppose:

```java
s3Client.getObject(...)
```

Read file.

---

Permissions:

```json
{
  "Effect":"Allow",
  "Action":"s3:GetObject"
}
```

---

Upload file:

```java
s3Client.putObject(...)
```

---

Permissions:

```json
{
  "Effect":"Allow",
  "Action":"s3:PutObject"
}
```

---

# Lambda → SQS

Send message:

```java
sqsClient.sendMessage(...)
```

---

Permission:

```json
{
  "Action":"sqs:SendMessage"
}
```

---

Receive message:

```json
{
  "Action":"sqs:ReceiveMessage"
}
```

---

Delete message:

```json
{
  "Action":"sqs:DeleteMessage"
}
```

---

# Lambda → SNS

Publish event:

```java
snsClient.publish(...)
```

Requires:

```json
{
  "Action":"sns:Publish"
}
```

---

# Real Enterprise Example

Booking Lambda

Responsibilities:

```text
Write Booking
Publish Event
```

---

Needs:

```text
DynamoDB PutItem
SNS Publish
CloudWatch Logs
```

---

Role

```text
BookingLambdaRole
```

Policies:

```text
dynamodb:PutItem

sns:Publish

logs:PutLogEvents
```

Nothing else.

---

# Architecture

```mermaid
flowchart TD

A[Booking Lambda]

A --> B[DynamoDB]

A --> C[SNS]

A --> D[CloudWatch]

R[IAM Role]

R --> A
```

Role controls everything.

---

# Resource-Based Policies

Until now we've discussed:

```text
Identity-Based Policies
```

attached to roles.

---

AWS also supports:

```text
Resource-Based Policies
```

attached to resources.

---

Example

Allow:

```text
SNS Topic
```

to invoke:

```text
Lambda
```

---

Lambda contains policy:

```text
SNS Topic Allowed
```

This is resource-based permission.

---

# Common Interview Question

### IAM User vs IAM Role

|IAM User|IAM Role|
|---|---|
|Human|AWS Service|
|Long-term Credentials|Temporary Credentials|
|Login Account|Assumed Identity|
|Developer Login|Lambda Execution|

---

# Common Interview Question

### What Happens When Lambda Calls DynamoDB?

Flow:

```text
Lambda
   ↓
Assume Execution Role
   ↓
IAM Checks Permission
   ↓
DynamoDB Request
```

---

# Real Access Denied Example

Code:

```java
dynamoDbClient.getItem(...)
```

---

Role:

```text
No DynamoDB Permission
```

---

Result:

```text
AccessDeniedException
```

---

Fix:

Add:

```json
{
  "Action":"dynamodb:GetItem"
}
```

---

# Most Common Lambda Permissions

Almost every Lambda has:

```text
CloudWatch Logs
```

Often:

```text
DynamoDB
```

Sometimes:

```text
S3
SNS
SQS
EventBridge
```

---

# Interview-Ready Answer

### What is a Lambda Execution Role?

A Lambda Execution Role is an IAM role assumed by a Lambda function during execution. It grants the function permissions to access AWS services such as DynamoDB, S3, CloudWatch, SNS, and SQS.

---

# Common & Tricky Interview Questions

### Q1: Why does Lambda need an IAM Role?

Because Lambda requires permissions to access AWS resources securely.

---

### Q2: What is the Principle of Least Privilege?

Grant only the minimum permissions required to perform a task.

---

### Q3: What is a Trust Policy?

A policy that defines which principals (such as Lambda) are allowed to assume a role.

---

### Q4: What happens if Lambda lacks DynamoDB permission?

AWS returns:

```text
AccessDeniedException
```

---

### Q5: Difference Between User and Role?

User = Human.

Role = Assumed identity for AWS services.

---

# Where You Are Now

You understand:

```text
Lambda Lifecycle
API Gateway
S3
SQS
SNS
EventBridge
DynamoDB
Streams
IAM
```

At this point, you're no longer learning Lambda basics—you've entered **production architecture territory**.

# Next Major Module

The next thing every Java Lambda developer must master is:

```text
Cold Starts
Warm Starts
Provisioned Concurrency
SnapStart
```

This is where Java-specific Lambda optimization begins.

These topics are heavily asked in senior AWS and Java interviews because Java has unique startup challenges in Lambda environments.