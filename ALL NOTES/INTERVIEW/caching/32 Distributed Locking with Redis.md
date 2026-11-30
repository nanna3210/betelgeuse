---
notion_page_id: 3f5db6aa-17a8-8155-9351-f87e92eb7665
---
# Distributed Locking with Redis

A distributed lock is a mechanism that ensures **only one process, thread, or microservice instance can perform a particular operation at a time**, even when the application is running on multiple servers.

In a Spring Boot microservice environment, distributed locking is commonly used to prevent:

- Cache stampedes
    
- Duplicate order processing
    
- Concurrent inventory updates
    
- Multiple scheduled jobs running simultaneously
    

---

# Why a Normal Java Lock Doesn't Work

Suppose you have three service instances:

```text
Instance A
Instance B
Instance C
```

Each instance runs in a separate JVM.

A Java lock such as:

```java
synchronized(this) {
    ...
}
```

or

```java
ReentrantLock lock = new ReentrantLock();
```

only protects code **inside one JVM**.

```text
Instance A -> Lock A
Instance B -> Lock B
Instance C -> Lock C
```

The locks are completely independent.

As a result, all three instances can execute the same critical section simultaneously.

---

# Using Redis as a Lock Coordinator

Redis is shared by all service instances.

```text
Instance A
      \
       \
        Redis
       /
      /
Instance B

Instance C
```

Instead of storing business data, Redis temporarily stores a lock key.

Example:

```text
lock:product:123
```

If the key exists:

```text
lock:product:123 = locked
```

other instances know someone already owns the lock.

---

# The Basic Idea

Suppose three instances attempt to rebuild the same cache entry.

Without locking:

```text
A -> DB
B -> DB
C -> DB
```

Three expensive database queries occur.

With locking:

```text
A -> acquire lock
A -> query DB
A -> update cache
A -> release lock

B -> wait
C -> wait
```

Only one database query is executed.

---

# SETNX: The Foundation

Redis provides a command called **SETNX**.

SETNX means:

```text
SET if Not eXists
```

Operation:

```text
SETNX lock:product:123 locked
```

Results:

```text
Key doesn't exist
-> Success
```

```text
Key already exists
-> Failure
```

Only one client succeeds.

---

# Modern Redis Locking

Today Redis recommends using:

```text
SET key value NX PX timeout
```

Example:

```text
SET lock:product:123 abc123 NX PX 30000
```

Meaning:

- NX → create only if absent
    
- PX → expiration in milliseconds
    
- 30000 → 30-second timeout
    

If successful:

```text
OK
```

Otherwise:

```text
null
```

---

# Why Expiration Is Important

Imagine a service crashes after acquiring a lock.

Without expiration:

```text
lock:product:123
```

remains forever.

No other service can continue.

This is called a **dead lock**.

Using a TTL:

```text
SET lock:product:123 abc123 NX PX 30000
```

ensures the lock disappears automatically after 30 seconds.

---

# Lock Ownership Problem

Consider:

```text
Instance A acquires lock
```

Lock value:

```text
lock:product:123 = abc123
```

After 30 seconds:

```text
lock expires
```

Now:

```text
Instance B acquires lock
```

```text
lock:product:123 = xyz789
```

If Instance A finishes late and executes:

```text
DEL lock:product:123
```

it accidentally removes B's lock.

This creates a race condition.

---

# Safe Lock Release

Store a unique identifier.

```text
lock:product:123 = abc123
```

Before deleting:

```text
IF value == abc123
    DELETE
```

Otherwise:

```text
Do nothing
```

The lock owner alone can release the lock.

Redis typically performs this atomically using a Lua script.

Conceptually:

```lua
if redis.call("get",KEYS[1]) == ARGV[1]
then
    return redis.call("del",KEYS[1])
else
    return 0
end
```

---

# Spring Boot Example Using RedisTemplate

Acquiring lock:

```java
String lockKey = "lock:product:123";
String lockValue = UUID.randomUUID().toString();

Boolean locked =
    redisTemplate.opsForValue()
        .setIfAbsent(
            lockKey,
            lockValue,
            Duration.ofSeconds(30)
        );
```

If:

```java
Boolean.TRUE.equals(locked)
```

the current instance owns the lock.

---

# Cache Stampede Example

Imagine a cached product expires.

```text
product:123 -> expired
```

100 requests arrive simultaneously.

Without locking:

```text
100 requests
      |
      v
100 DB queries
```

With locking:

```text
Request 1
      |
      v
Acquire Lock
      |
      v
Query DB
      |
      v
Update Cache
```

Other requests:

```text
Check Cache
      |
Cache Miss
      |
Lock Exists
      |
Wait / Retry
```

Eventually:

```text
Cache Updated
      |
      v
Cache Hit
```

Only one request performs the expensive work.

---

# Redisson: Production-Friendly Locking

In Spring Boot projects, developers often avoid implementing locking manually and use Redisson.

Example:

```java
RLock lock =
    redissonClient.getLock("product:123");

lock.lock();

try {
    // critical section
}
finally {
    lock.unlock();
}
```

Redisson provides:

- Automatic lock expiration
    
- Ownership verification
    
- Lock renewal (watchdog)
    
- Reentrant locks
    
- Read/write locks
    
- Fair locks
    

It hides much of the complexity of raw Redis commands.

---

# Limitations of Redis Locks

Redis locking is effective, but it is not free.

### Single Redis Failure

If a single Redis server crashes unexpectedly, lock state may be lost.

### Long Critical Sections

If processing takes longer than the lock timeout:

```text
Lock expires
Another instance acquires lock
```

Now two instances may execute simultaneously.

Libraries like Redisson solve this using a watchdog mechanism that extends the lock while the owner is alive.

### Network Partitions

Distributed systems can experience situations where different nodes temporarily disagree about lock ownership.

This is one reason distributed locking is considered harder than it first appears.

---

# The Core Principle

A Redis distributed lock is fundamentally:

```text
1. Create a lock key if absent.
2. Set an expiration.
3. Store a unique owner ID.
4. Perform work.
5. Delete the lock only if you still own it.
```

Everything else—Redisson, RedLock, watchdogs, retries, fairness—is built on top of that basic pattern.