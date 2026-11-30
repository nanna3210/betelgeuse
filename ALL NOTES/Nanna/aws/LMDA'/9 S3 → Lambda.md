---
notion_page_id: 3f5db6aa-17a8-81cc-823b-d4c778cbb9f9
---
# AWS Lambda Mastery — Part 8: S3 → Lambda

This is one of the most powerful and commonly used Lambda patterns.

Many enterprise systems work like this:

```text
File Arrives
     ↓
S3
     ↓
Lambda
     ↓
Processing Starts Automatically
```

No scheduler.

No polling.

No cron job.

No continuously running service.

---

# Why S3 + Lambda?

Imagine you're building your logistics platform.

Merchants upload:

```text
orders.csv
```

containing:

```csv
orderId,customer,amount
101,Ramesh,500
102,Suresh,700
103,Mahesh,900
```

What should happen?

Traditionally:

```text
Upload File
     ↓
Store File
     ↓
Background Job Reads It
     ↓
Process Orders
```

You need:

- Scheduler
    
- Batch Job
    
- Infrastructure
    

---

With Lambda:

```text
Upload File
     ↓
S3
     ↓
Lambda Triggered Automatically
     ↓
Process File
```

Much simpler.

---

# What Exactly Happens?

User uploads:

```text
employees.csv
```

into an S3 bucket.

Example bucket:

```text
company-employee-files
```

---

AWS immediately generates an event.

```text
Object Created Event
```

and invokes Lambda.

---

# Architecture

```mermaid
flowchart TD

A[Upload File]
--> B[S3 Bucket]

B --> C[Object Created Event]

C --> D[Lambda]

D --> E[Process File]

E --> F[Store Results]
```

---

# Understanding the Event

Unlike API Gateway:

```java
APIGatewayProxyRequestEvent
```

S3 sends:

```json
{
  "Records": [
    {
      "s3": {
        "bucket": {
          "name": "company-files"
        },
        "object": {
          "key": "employees.csv"
        }
      }
    }
  ]
}
```

This event tells Lambda:

```text
Which bucket?
Which file?
```

---

# AWS Java Event Class

AWS provides:

```java
S3Event
```

which maps the JSON automatically.

---

# Simple Handler

```java
public class FileHandler
implements RequestHandler<S3Event, String> {

    @Override
    public String handleRequest(
            S3Event event,
            Context context) {

        return "File Received";
    }
}
```

---

# Getting Bucket Name

```java
S3EventNotificationRecord record =
        event.getRecords().get(0);

String bucketName =
        record.getS3()
              .getBucket()
              .getName();
```

Result:

```text
company-files
```

---

# Getting File Name

```java
String fileName =
        record.getS3()
              .getObject()
              .getKey();
```

Result:

```text
employees.csv
```

---

# Real Example

Uploaded:

```text
orders.csv
```

Lambda receives:

```text
Bucket:
company-orders

File:
orders.csv
```

---

# Reading The File

Getting the filename is not enough.

Now we need file contents.

---

First create S3 client.

```java
private final S3Client s3Client =
        S3Client.builder()
                .build();
```

Notice:

```java
private final
```

outside the handler.

Remember warm start optimization.

---

# Download File

```java
ResponseInputStream<GetObjectResponse>
stream =
    s3Client.getObject(
        GetObjectRequest.builder()
            .bucket(bucketName)
            .key(fileName)
            .build()
    );
```

Now Lambda can read file contents.

---

# Reading CSV

```java
BufferedReader reader =
        new BufferedReader(
                new InputStreamReader(
                        stream));
```

Loop:

```java
String line;

while((line = reader.readLine())
        != null){

    System.out.println(line);
}
```

Output:

```text
orderId,customer,amount
101,Ramesh,500
102,Suresh,700
103,Mahesh,900
```

---

# Complete Flow

```text
Upload CSV
      ↓
S3
      ↓
Lambda Triggered
      ↓
Read File
      ↓
Parse CSV
      ↓
Store Database
```

---

# Enterprise Example 1 — Employee Import

HR uploads:

```text
employees.csv
```

---

Lambda:

```text
Read CSV
 ↓
Validate Records
 ↓
Store DynamoDB
```

---

Architecture

```text
HR
 ↓
S3
 ↓
Lambda
 ↓
DynamoDB
```

---

# Enterprise Example 2 — Invoice Processing

Customer uploads:

```text
invoice.pdf
```

---

Lambda:

```text
Extract Text
 ↓
Store Metadata
 ↓
Trigger OCR
```

---

Architecture

```text
Upload PDF
 ↓
S3
 ↓
Lambda
 ↓
Textract
 ↓
Database
```

---

# Enterprise Example 3 — Image Resizing

User uploads:

```text
photo.jpg
```

Original:

```text
4000 x 3000
```

Too large.

---

Lambda:

```text
Download Image
 ↓
Resize
 ↓
Upload Thumbnail
```

Architecture:

```text
Upload Image
 ↓
S3
 ↓
Lambda
 ↓
Thumbnail
 ↓
S3
```

---

# Important S3 Event Types

Most developers only know:

```text
Object Created
```

But there are many.

---

# Object Created

Triggered when:

```text
Upload File
Copy File
```

Occurs.

---

# Object Deleted

Triggered when:

```text
Delete File
```

Occurs.

---

Example

```text
Delete Employee File
 ↓
Lambda
 ↓
Remove Metadata
```

---

# Multiple Files

Suppose:

```text
employees1.csv
employees2.csv
employees3.csv
```

uploaded simultaneously.

AWS may invoke:

```text
Lambda 1
Lambda 2
Lambda 3
```

in parallel.

---

Remember:

```text
Lambda Auto Scales
```

No extra configuration needed.

---

# Common Mistake

Developers assume:

```text
One Upload
One Lambda
```

Always.

Not necessarily.

Sometimes events can contain multiple records.

---

Bad:

```java
event.getRecords().get(0);
```

only.

---

Better:

```java
for(S3EventNotificationRecord record
        : event.getRecords()) {

    process(record);
}
```

Handles all records.

---

# Error Handling

Suppose:

```text
CSV Corrupted
```

Exception occurs.

```java
throw new RuntimeException();
```

Lambda fails.

---

CloudWatch shows:

```text
Invocation Failed
```

---

Production approach:

```java
try {

    processFile();

}
catch(Exception ex){

    logger.log(ex.getMessage());
}
```

Plus alerts and retries.

We'll learn that later.

---

# Real-Time Use Case For You

Imagine your logistics application.

Merchants upload:

```text
daily-orders.csv
```

Architecture:

```text
Merchant
 ↓
S3
 ↓
Order Import Lambda
 ↓
Parse Orders
 ↓
DynamoDB
 ↓
SQS
 ↓
Dispatch Lambda
```

No server required.

Everything event-driven.

---

# Interview-Ready Answer

### How does S3 trigger Lambda?

When an object event (such as ObjectCreated or ObjectRemoved) occurs in an S3 bucket, AWS generates an event notification and invokes the configured Lambda function. The event contains metadata such as bucket name and object key, which the Lambda function can use to access and process the file.

---

# Common & Tricky Interview Questions

### Q1: Does Lambda receive the file contents directly?

No.

Lambda receives metadata:

```text
Bucket Name
Object Key
```

The function must download the file from S3.

---

### Q2: What information is available in an S3 event?

Typically:

```text
Bucket Name
Object Key
Event Type
Timestamp
```

---

### Q3: Can a single S3 event contain multiple records?

Yes.

Always iterate through:

```java
event.getRecords()
```

instead of assuming only one record exists.

---

### Q4: Where would you store a processed file temporarily?

Lambda temporary storage:

```text
/tmp
```

---

### Q5: What are common S3 + Lambda use cases?

- CSV Processing
    
- Image Resizing
    
- PDF Processing
    
- OCR
    
- Data Ingestion
    
- Report Generation
    

---

# Next Topic (Very Important)

Now we'll learn:

```text
SQS → Lambda
```

This is where you'll start seeing how enterprise systems handle:

- Asynchronous Processing
    
- Retries
    
- Failures
    
- Decoupling
    
- High Traffic
    

Most production serverless architectures heavily rely on SQS + Lambda. It is arguably the most important event source after API Gateway.