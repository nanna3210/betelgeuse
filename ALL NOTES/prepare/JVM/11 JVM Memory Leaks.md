---
notion_page_id: 3f5db6aa-17a8-810e-8b09-effa7900c647
---
# Chapter 11 — JVM Memory Leaks

# If Java Has GC, Why Do Memory Leaks Still Happen?

This is one of the most misunderstood topics in Java.

Many developers think:

> Java has Garbage Collection, therefore memory leaks are impossible.

Wrong.

Java absolutely can have memory leaks.

---

# First Understand What A Memory Leak Actually Is

Many people think:

```text
Memory Leak = Memory Not Freed
```

That's true in C/C++, but in Java the definition is slightly different.

A better definition:

> A memory leak happens when objects are no longer useful to the application but are still reachable, so GC cannot remove them.

---

# The Most Important Rule

GC can only remove:

```text
Unreachable Objects
```

GC cannot remove:

```text
Reachable Objects
```

even if they're completely useless.

---

# Example

Imagine:

```java
List<Employee> employees = new ArrayList<>();
```

Add:

```java
employees.add(emp1);
employees.add(emp2);
employees.add(emp3);
```

Later:

```text
Application Never Uses emp1 Again
```

But:

```text
ArrayList
    |
    +--> emp1
    +--> emp2
    +--> emp3
```

Since the list still references the objects:

```text
GC Cannot Remove Them
```

---

# Visualizing A Memory Leak

```mermaid
flowchart TD

GCROOT[GC Root]

GCROOT --> List

List --> Employee1

List --> Employee2

List --> Employee3
```

The employees may be useless.

But they are still reachable.

Therefore:

```text
Alive
```

from the JVM's perspective.

---

# Memory Leak Formula

A useful mental model:

```text
Useful Object + Reachable
= Fine

Useless Object + Unreachable
= GC Removes It

Useless Object + Reachable
= Memory Leak
```

---

# Leak #1 — Static Collection Leak

This is the most common interview example.

---

## Bad Example

```java
public class Cache {

    private static List<Employee> employees =
            new ArrayList<>();
}
```

Now:

```java
employees.add(emp1);
employees.add(emp2);
employees.add(emp3);
```

---

# Why Is This Dangerous?

Remember:

```text
Static Variables
```

are GC Roots.

---

Memory:

```text
Static Variable
      |
      v

ArrayList
   |
   +--> emp1
   +--> emp2
   +--> emp3
```

The static list survives for the entire JVM lifetime.

---

# Real Production Example

Imagine:

```java
static List<RequestDTO> requests
```

Every request:

```java
requests.add(dto);
```

After 10 million requests:

```text
10 Million DTO Objects
```

still exist.

Eventually:

```text
OutOfMemoryError
```

---

# Leak #2 — Cache Leak

This is extremely common in Spring Boot applications.

---

## Example

```java
Map<Long, User> cache =
        new ConcurrentHashMap<>();
```

---

Requests:

```java
cache.put(id, user);
```

---

After:

```text
1 Million Users
```

Memory:

```text
Cache
 |
 +--> User1
 |
 +--> User2
 |
 +--> User3
 |
 ...
 |
 +--> User1000000
```

---

# Problem

Nothing is removing old entries.

GC sees:

```text
Cache
   |
   v
Users
```

Everything remains reachable.

---

# Solution

Use eviction.

Examples:

- TTL (Time To Live)
    
- Size Limits
    
- LRU Policies
    

Libraries like:

[Caffeine Cache](https://github.com/ben-manes/caffeine?utm_source=chatgpt.com)

solve this elegantly.

---

# Leak #3 — ThreadLocal Leak

This is one of the most important real-world leaks.

---

# What Is ThreadLocal?

```java
ThreadLocal<User> currentUser =
        new ThreadLocal<>();
```

Stores data per thread.

---

# Example

```java
currentUser.set(user);
```

Request completes.

But:

```java
currentUser.remove();
```

is forgotten.

---

Memory:

```text
Thread
   |
   v
ThreadLocal
   |
   v
User Object
```

---

# Why This Is Dangerous

In Spring Boot:

```text
Tomcat Thread Pool
```

reuses threads.

Example:

```text
Thread-1

Request A

↓

Request B

↓

Request C
```

Same thread.

---

If ThreadLocal is not cleaned:

```text
Old User Objects
```

remain attached.

Memory grows.

---

# Correct Pattern

```java
try {

    currentUser.set(user);

} finally {

    currentUser.remove();
}
```

Always remove.

---

# Leak #4 — Listener Leak

---

Example:

```java
button.addListener(listener);
```

Later:

```text
Button no longer needed
```

But:

```text
Listener
```

still references it.

---

Visualization

```text
Listener
    |
    v

Button
```

GC sees a reference.

Object survives.

---

# Leak #5 — ClassLoader Leak

This is famous in:

- Application Servers
    
- Plugins
    
- Hot Reload Systems
    

---

Example:

```text
ClassLoader
     |
     v

Loaded Classes
     |
     v

Static Objects
```

If the ClassLoader remains reachable:

```text
Entire Class Graph
```

survives.

---

This leak can consume huge amounts of memory.

---

# Leak #6 — Unclosed Resources

Consider:

```java
FileInputStream input =
        new FileInputStream(file);
```

or

```java
Connection connection =
        datasource.getConnection();
```

---

GC may eventually clean the object.

But:

```text
OS Resource
```

may remain open.

---

Result:

```text
Connection Exhaustion

File Handle Exhaustion
```

---

Always use:

```java
try-with-resources
```

---

# Leak #7 — Growing Collections

Very common in microservices.

---

Example:

```java
private final List<String> logs =
        new ArrayList<>();
```

Every request:

```java
logs.add(message);
```

---

Memory Growth

```text
100 Entries

↓

1000 Entries

↓

10000 Entries

↓

100000 Entries
```

---

Eventually:

```text
Heap Full
```

---

# Real Spring Boot Memory Leak

Imagine:

```java
@Service
public class UserService {

    private List<User> users =
            new ArrayList<>();
}
```

Every request:

```java
users.add(user);
```

No removal.

---

Heap Growth

```text
Request 1

↓

Request 1000

↓

Request 100000

↓

Request 1000000
```

The service is a singleton bean.

Therefore:

```text
Users Stay Alive
```

---

# Why GC Cannot Help

This is the most important lesson.

GC sees:

```text
Singleton Bean
      |
      v

ArrayList
      |
      v

Users
```

Everything is reachable.

---

JVM says:

```text
These Objects Are Alive
```

and leaves them alone.

---

# Memory Leak vs Garbage

|Situation|GC Removes?|
|---|---|
|Object unreachable|Yes|
|Object reachable but useless|No|
|Object referenced by cache|No|
|Object referenced by static field|No|
|Object referenced by ThreadLocal|No|

---

# Symptoms Of A Memory Leak

In production you may observe:

### Heap Usage Keeps Growing

```text
1 GB

↓

2 GB

↓

3 GB

↓

4 GB
```

without returning to normal.

---

### Frequent GC

```text
GC

GC

GC

GC
```

trying to free memory.

---

### Long GC Pauses

GC works harder and harder.

---

### Eventually

```java
OutOfMemoryError
```

---

# Typical Heap Graph

A healthy application:

```text
Heap

100MB
   /\
  /  \
 /    \
/      \

50MB
```

Memory rises and falls.

---

A leaking application:

```text
Heap

4GB         /
           /
          /
         /
        /

0GB
```

Always increasing.

---

# Detecting Memory Leaks

The JVM provides tools:

```bash
jps
jcmd
jmap
jstack
```

---

Most important:

```bash
jmap -dump
```

creates a:

```text
Heap Dump
```

---

Then analyze with:

[Eclipse MAT (Memory Analyzer Tool)](https://eclipse.dev/mat/?utm_source=chatgpt.com)

---

# What Heap Dump Analysis Shows

Example:

```text
ArrayList

10,000,000 Objects
```

Retained Memory:

```text
2.5 GB
```

Immediately suspicious.

---

# Real Interview Question

### Can Java Have Memory Leaks?

Yes.

A memory leak occurs when objects remain reachable but are no longer useful.

---

### Why Can't GC Remove Leaked Objects?

Because from the JVM's perspective they are still reachable from GC Roots.

---

### What Causes Most Spring Boot Memory Leaks?

Typically:

- Static Collections
    
- Growing Caches
    
- ThreadLocal Misuse
    
- Singleton Beans Holding Data
    
- Unbounded Collections
    

---

# Mind Map

```text
Java Memory Leaks
│
├── Static Collections
├── Cache Leaks
├── ThreadLocal Leaks
├── Listener Leaks
├── ClassLoader Leaks
├── Resource Leaks
├── Growing Collections
│
└── Heap Dump Analysis
```

---

# What Comes Next?

Now we're ready for one of the most practical JVM chapters:

# Chapter 12 — OutOfMemoryError Mastery

We'll reproduce and explain:

- Java Heap Space
    
- GC Overhead Limit Exceeded
    
- Metaspace OOM
    
- Direct Buffer Memory OOM
    
- Unable To Create New Native Thread
    
- StackOverflowError vs OOM
    
- Real Spring Boot Production Failures
    

After that chapter, you'll be able to diagnose most JVM memory crashes in real systems.