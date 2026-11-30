---
notion_page_id: 3f5db6aa-17a8-81a9-852d-e00d5a77ac1d
---
Excellent. Now let's move beyond annotations and understand **where the cache actually lives**.

Most developers use:

```java
@Cacheable
@CachePut
@CacheEvict
```

but have no idea where Spring is storing the data.

---

# Important Question

Consider:

```java
@Cacheable("customers")
public Customer getCustomer(Long id) {
    return repository.findById(id).get();
}
```

You call:

```java
getCustomer(101L);
```

Spring caches the result.

### But where?

Possible answers:

```text
Inside JVM Memory
Redis
Caffeine
Hazelcast
EhCache
Memcached
```

Spring itself doesn't store anything.

Spring only provides a common caching abstraction.

Think of Spring as a manager.

```text
Spring Cache
      |
      |
      +------ ConcurrentHashMap
      |
      +------ Redis
      |
      +------ Caffeine
      |
      +------ Hazelcast
      |
      +------ EhCache
```

Spring delegates actual storage to a cache provider.

---

# Without Any Cache Provider

Suppose you add:

```java
@EnableCaching
```

and nothing else.

Spring Boot automatically creates a simple cache manager.

Internally it uses:

```java
ConcurrentHashMap
```

Think:

```java
Map<String, Object> cache = new ConcurrentHashMap<>();
```

---

# What Happens Internally?

You call:

```java
getCustomer(101L);
```

Spring creates something similar to:

```java
customers.put(
    101,
    customerObject
);
```

Memory becomes:

```text
customers
    ├── 101 -> Customer
    ├── 102 -> Customer
    └── 103 -> Customer
```

Everything is inside JVM RAM.

---

# Visualization

```text
+--------------------------------+
| Spring Boot Application        |
|                                |
|  ConcurrentHashMap Cache       |
|                                |
|  101 -> Customer               |
|  102 -> Customer               |
|  103 -> Customer               |
+--------------------------------+
```

No external server.

No Redis.

No network call.

Very fast.

---

# Problem #1 - Application Restart

Suppose cache contains:

```text
101 -> Customer
102 -> Customer
103 -> Customer
```

You restart application.

```text
Application Stopped
```

What happens?

```text
Cache Destroyed
```

Everything disappears.

Because cache was only in memory.

---

# Problem #2 - Multiple Instances

Imagine production banking system.

```text
Instance A
Instance B
Instance C
```

Load balancer distributes traffic.

---

User request 1:

```text
Instance A
```

Cache becomes:

```text
101 -> Customer
```

---

User request 2:

```text
Instance B
```

Instance B cache:

```text
(empty)
```

Database hit again.

---

Now:

```text
Instance A Cache
    101 -> Customer

Instance B Cache
    Empty

Instance C Cache
    Empty
```

Caches are not shared.

---

# Real Production Problem

```text
User 1 -> Instance A
User 2 -> Instance B
User 3 -> Instance C
```

Every instance maintains its own cache.

Memory gets duplicated.

Cache consistency becomes difficult.

---

# Solution: Redis

Instead of:

```text
Application
    |
ConcurrentHashMap
```

Use:

```text
Application A
       |
Application B
       |
Application C
       |
       v
     Redis
```

One central cache.

---

# Visualization

```text
          +------------+
          | Redis      |
          |            |
          |101->Cust   |
          |102->Cust   |
          +------------+
             /   |   \
            /    |    \
           /     |     \
      App A   App B   App C
```

All applications read the same cache.

---

# Request Flow

User hits:

```text
Application A
```

Spring checks Redis.

```text
customers::101
```

Found.

Returns customer.

---

Next request hits:

```text
Application C
```

Spring again checks Redis.

Same cached value.

No database call.

---

Notice:

```text
One Cache
Multiple Applications
```

This is why Redis is extremely popular.

---

# Why Redis Is Better

### Shared Cache

```text
All instances use same cache.
```

---

### Survives Application Restart

Restart app:

```text
Application Restarted
```

Redis still running.

Cache still exists.

---

### Distributed

```text
App A
App B
App C
App D
```

All share cache.

---

### Expiration Support

Redis can automatically remove entries.

Example:

```text
OTP
```

valid for:

```text
5 minutes
```

After 5 minutes:

```text
Deleted Automatically
```

---

# Banking Example

Suppose customer profile changes rarely.

```java
@Cacheable("customers")
public Customer getCustomer(Long id)
```

First request:

```text
DB Hit
```

Redis:

```text
customers::101
```

stored.

---

Next 50,000 requests:

```text
Redis Hit
```

Database remains free.

---

# ConcurrentHashMap vs Redis

|Feature|ConcurrentHashMap|Redis|
|---|---|---|
|Location|JVM Memory|Separate Server|
|Shared Between Instances|❌ No|✅ Yes|
|Survives Restart|❌ No|✅ Yes|
|Network Call Needed|❌ No|✅ Yes|
|Production Friendly|Limited|Very Common|
|Distributed|❌ No|✅ Yes|

---

# Then Why Not Always Use Redis?

Because Redis introduces:

```text
Network Latency
Infrastructure Cost
Extra Server
Monitoring
Maintenance
```

For a small application:

```text
10 Users
Single Instance
```

ConcurrentHashMap may be enough.

---

For:

```text
Banking
E-Commerce
Payment Systems
Microservices
```

Redis is usually the preferred choice.

---

# Interview Question

**Does Spring Cache store data in Redis by default?**

No.

Spring Cache is only an abstraction. By default Spring Boot uses an in-memory cache implementation based on `ConcurrentHashMap` (simple cache manager). Redis is used only when Redis dependencies and configuration are added.

---

# Real Interview Follow-up

**What happens if you have 5 Spring Boot instances using local cache?**

Each instance maintains its own cache. Cache entries are not shared, which can lead to duplicate memory usage, inconsistent cached data, and more database calls. A distributed cache like Redis solves this problem by providing a shared cache accessible by all instances.

---

Next we should cover **TTL (Time To Live)** because that is the first thing interviewers ask after Redis:

> "Okay, customer data is cached. When will it expire?" 🚀