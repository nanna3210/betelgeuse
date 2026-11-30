---
notion_page_id: 3f5db6aa-17a8-81d4-bf29-f1d628c1d9ec
---
Excellent. Now let's learn the topic that causes a huge number of production issues:

# Redis Serialization

Most developers successfully connect Spring Boot to Redis, start the application, and then open Redis expecting to see:

```text
customers::101
    |
    +---- Customer(id=101,name=Nanna)
```

Instead they see:

```text
\xac\xed\x00\x05sr...
```

or some unreadable binary garbage.

Then they wonder:

```text
What is Redis storing?
```

The answer is:

```text
Serialization
```

---

# Why Serialization Is Needed

Redis cannot store Java objects directly.

Suppose:

```java
public class Customer {

    private Long id;
    private String name;

}
```

and:

```java
Customer customer =
        new Customer(
                101L,
                "Nanna"
        );
```

Redis doesn't understand:

```text
Java Object
```

It only understands:

```text
Bytes
Strings
```

So Spring must convert:

```java
Customer
```

into something Redis can store.

This conversion is called:

```text
Serialization
```

---

# Simple Example

Java Object:

```java
Customer(
    id=101,
    name="Nanna"
)
```

may become:

```json
{
  "id":101,
  "name":"Nanna"
}
```

and Redis stores:

```text
customers::101
```

↓

```json
{
  "id":101,
  "name":"Nanna"
}
```

---

# Serialization Flow

```text
Customer Object
       |
       v
Serializer
       |
       v
Bytes/String
       |
       v
Redis
```

---

When reading:

```text
Redis
   |
   v
Bytes/String
   |
   v
Deserializer
   |
   v
Customer Object
```

---

# Default Spring Behavior

Historically Spring used:

```text
JDK Serialization
```

---

Visualization

```java
Customer(
    101,
    "Nanna"
)
```

becomes:

```text
\xac\xed\x00\x05sr...
```

Binary data.

---

Problem:

Humans cannot read it.

Redis CLI looks ugly.

Debugging becomes difficult.

---

# Example

Instead of:

```text
customers::101
```

↓

```json
{
 "id":101,
 "name":"Nanna"
}
```

you get:

```text
¬í sr Customer...
```

---

# Why Is JDK Serialization Not Preferred?

## Problem 1

Not Human Readable.

---

## Problem 2

Larger Size.

---

## Problem 3

Language Dependent.

Suppose tomorrow:

```text
Customer Service -> Java
Notification Service -> Python
```

Python cannot easily understand Java serialized objects.

---

# Solution: JSON Serialization

Most modern applications use:

```text
Jackson JSON Serializer
```

---

Object:

```java
Customer(
    101,
    "Nanna"
)
```

stored as:

```json
{
  "id":101,
  "name":"Nanna"
}
```

Much better.

---

# Visualization

```text
Customer Object
      |
      v
Jackson
      |
      v
JSON
      |
      v
Redis
```

---

# Banking Example

Customer:

```java
Customer(
    101L,
    "Nanna",
    "Bhubaneswar"
)
```

Redis stores:

```json
{
  "id":101,
  "name":"Nanna",
  "city":"Bhubaneswar"
}
```

You can inspect Redis and understand everything instantly.

---

# Another Example

Loan Result:

```java
LoanEligibilityResult(
        true,
        500000
)
```

Redis:

```json
{
   "eligible":true,
   "amount":500000
}
```

Easy to debug.

---

# What About Cache Keys?

There are actually two serializations happening.

---

## Key Serialization

```text
customers::101
```

---

## Value Serialization

```json
{
 "id":101,
 "name":"Nanna"
}
```

---

Visualization

```text
Key Serializer
      |
customers::101

Value Serializer
      |
Customer JSON
```

---

# Real Production Setup

Most Spring Boot projects configure:

```text
String Serializer
```

for keys.

and

```text
Jackson JSON Serializer
```

for values.

---

Result:

```text
customers::101
```

↓

```json
{
   "id":101,
   "name":"Nanna"
}
```

---

# Why This Matters in Production

Imagine issue:

```text
Customer getting wrong data
```

---

Developer opens Redis.

If JSON:

```json
{
 "id":101,
 "name":"Nanna"
}
```

Problem can be investigated quickly.

---

If JDK serialization:

```text
\xac\xed\x00\x05...
```

Good luck debugging 😄

---

# Interview Question

### What is serialization in Redis caching?

Serialization is the process of converting Java objects into a format that Redis can store, such as bytes or JSON. When data is read back, deserialization converts it into Java objects again.

---

# Interview Question

### Why is JSON serialization preferred over JDK serialization?

JSON serialization is human-readable, language-independent, easier to debug, and typically integrates better with distributed systems and microservices. JDK serialization produces binary data that is difficult to inspect and is tightly coupled to Java.

---

# Important Production Issue

Suppose today:

```java
public class Customer {

    private Long id;
    private String name;

}
```

Cache stored.

---

Tomorrow:

```java
public class Customer {

    private Long id;
    private String name;
    private String city;

}
```

Application redeployed.

---

Old cache entries may not deserialize correctly.

This is called:

```text
Serialization Compatibility Issue
```

One common solution is:

```text
Clear Redis Cache During Deployment
```

or

```text
Version Cache Keys
```

Example:

```text
v1:customers::101
```

later:

```text
v2:customers::101
```

---

# Mental Model

Whenever Spring caches:

```java
Customer
```

imagine:

```text
Customer Object
       |
       v
Serialization
       |
       v
Redis
       |
       v
Deserialization
       |
       v
Customer Object
```

Without serialization:

```text
Redis cannot store Java objects.
```

---

At this point you understand:

```text
@Cacheable
@CachePut
@CacheEvict
TTL
CacheManager
Redis
Serialization
```

which is already enough for most Spring Boot caching interviews and real-world project work. The next practical step later would be configuring a real `RedisCacheManager` with different TTLs for different caches (e.g., customers = 30 min, loanRules = 24 hrs, OTP = 5 min). That's where configuration and architecture meet.