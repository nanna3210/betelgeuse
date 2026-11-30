---
notion_page_id: 3f5db6aa-17a8-81a5-893f-d48fce249b5a
---
Here are the **commonly used AWS dependencies for Maven**, depending on what you need.

---

## ✅ **AWS SDK v2 (RECOMMENDED – modern & modular)**

### 🔹 S3

```xml
<dependency>
  <groupId>software.amazon.awssdk</groupId>
  <artifactId>s3</artifactId>
  <version>2.25.61</version>
</dependency>
```

### 🔹 STS (IAM roles / assume role)

```xml
<dependency>
  <groupId>software.amazon.awssdk</groupId>
  <artifactId>sts</artifactId>
  <version>2.25.61</version>
</dependency>
```

### 🔹 IAM

```xml
<dependency>
  <groupId>software.amazon.awssdk</groupId>
  <artifactId>iam</artifactId>
  <version>2.25.61</version>
</dependency>
```

---

## ✅ **AWS SDK v2 BOM (BEST PRACTICE)**

Avoid version mismatch by using BOM.

```xml
<dependencyManagement>
  <dependencies>
    <dependency>
      <groupId>software.amazon.awssdk</groupId>
      <artifactId>bom</artifactId>
      <version>2.25.61</version>
      <type>pom</type>
      <scope>import</scope>
    </dependency>
  </dependencies>
</dependencyManagement>
```

Then add services **without version**:

```xml
<dependency>
  <groupId>software.amazon.awssdk</groupId>
  <artifactId>s3</artifactId>
</dependency>
```

---

## ⚠️ AWS SDK v1 (LEGACY – not recommended for new apps)

```xml
<dependency>
  <groupId>com.amazonaws</groupId>
  <artifactId>aws-java-sdk-s3</artifactId>
  <version>1.12.781</version>
</dependency>
```

---

## 🐝 Hive / EMR (S3 access)

If you’re using **Hive on EMR**, you usually **don’t need AWS SDK in Maven** — IAM role handles S3 access.

---

## ✅ Spring Boot + AWS (Optional)

If you want Spring-style integration:

```xml
<dependency>
  <groupId>io.awspring.cloud</groupId>
  <artifactId>spring-cloud-aws-starter-s3</artifactId>
  <version>3.1.1</version>
</dependency>
```

---

### 🎯 Recommendation

- **Use AWS SDK v2 + BOM**
    
- Avoid v1 unless maintaining old code
    

If you tell me **what service** (S3, DynamoDB, SQS, SNS, etc.), I’ll give **exact minimal dependencies** 👍