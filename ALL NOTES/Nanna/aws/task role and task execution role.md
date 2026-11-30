---
notion_page_id: 3f5db6aa-17a8-8162-8d8d-ddea4627891c
---
Perfect topic — this is **core ECS knowledge** and super important for interviews and real projects 👌

When running **ECS with Fargate**, you always deal with **TWO IAM roles**:

---

# 🧩 1️⃣ Task Execution Role

👉 Used by **ECS infrastructure**, not your application

### 💡 Purpose

Lets ECS do platform-level work **before your container starts**

It allows ECS to:

- Pull your Docker image from **ECR**
    
- Send container logs to **CloudWatch Logs**
    
- Fetch secrets from **Secrets Manager / SSM Parameter Store**
    

### 🏷 AWS Managed Policy (just attach this)

```
AmazonECSTaskExecutionRolePolicy
```

### 🔐 Trust relationship

```json
{
  "Effect": "Allow",
  "Principal": { "Service": "ecs-tasks.amazonaws.com" },
  "Action": "sts:AssumeRole"
}
```

### 📍 Where you set it

**Task Definition → Task execution role**

---

# 🧠 2️⃣ Task Role

👉 Used by **your application code inside the container**

### 💡 Purpose

Defines what **your app is allowed to do in AWS**

If your Spring Boot app calls AWS APIs, it uses **this role** automatically (no keys needed).

### 🧾 Examples

|If your app needs…|Add permission|
|---|---|
|Read from S3|`s3:GetObject`|
|Write to DynamoDB|`dynamodb:PutItem`|
|Send SQS message|`sqs:SendMessage`|
|Read Secrets|`secretsmanager:GetSecretValue`|

### 🔐 Trust relationship (same as execution role)

```json
{
  "Effect": "Allow",
  "Principal": { "Service": "ecs-tasks.amazonaws.com" },
  "Action": "sts:AssumeRole"
}
```

### 📍 Where you set it

**Task Definition → Task role**

---

# 🎯 Difference in One Sentence

|Role|Used by|For what|
|---|---|---|
|**Execution Role**|ECS itself|Pull images, write logs|
|**Task Role**|Your app|Access AWS services|

---

# 🏗 Example (Your Movie App)

If your container:

- Pulls image from ECR
    
- Writes logs to CloudWatch
    
- Reads DB password from Secrets Manager
    
- Uploads files to S3
    

Then:

### Execution Role

Attach:

```
AmazonECSTaskExecutionRolePolicy
```

### Task Role (custom policy)

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "secretsmanager:GetSecretValue",
      "Resource": "arn:aws:secretsmanager:us-east-1:345594602610:secret:movie-db-*"
    },
    {
      "Effect": "Allow",
      "Action": "s3:PutObject",
      "Resource": "arn:aws:s3:::movie-posters-bucket/*"
    }
  ]
}
```

---

# 🚫 Common Mistake

People put everything in **execution role** and leave task role empty.

Result:  
✔ ECS pulls image fine  
❌ App gets **AccessDenied** when calling AWS

---

If you tell me what AWS services your ECS app will use, I’ll write the **exact task role policy** for you (least privilege style) 🔐