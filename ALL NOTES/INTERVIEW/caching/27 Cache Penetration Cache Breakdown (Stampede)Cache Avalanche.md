---
notion_page_id: 3f5db6aa-17a8-8166-a974-edae428e152c
---
Excellent. These three terms are asked together in senior interviews because they sound similar:

```text
Cache Penetration
Cache Breakdown (Stampede)
Cache Avalanche
```

Many developers mix them up.

Let's separate them clearly.

---

# 1. Cache Penetration

## The Problem

Suppose someone requests:

```java
getCustomer(99999999L)
```

Database:

```text
Customer Does Not Exist
```

---

Flow:

```text
Request
   |
   v
Cache
   |
MISS
   |
   v
Database
   |
Not Found
```

---

Now another request comes:

```java
getCustomer(99999999L)
```

Again:

```text
Cache MISS
      |
      v
Database
      |
Not Found
```

---

Again:

```text
Cache MISS
      |
      v
Database
      |
Not Found
```

---

Notice the issue:

```text
This customer never existed.
```

Yet every request reaches the database.

---

# Visualization

```text
User
 |
 v
Cache (MISS)
 |
 v
Database (Not Found)

User
 |
 v
Cache (MISS)
 |
 v
Database (Not Found)

User
 |
 v
Cache (MISS)
 |
 v
Database (Not Found)
```

---

Database keeps doing useless work.

---

# Real Banking Example

Suppose customer IDs are:

```text
1 to 1,000,000
```

Attacker sends:

```text
9999999999
8888888888
7777777777
6666666666
```

These customers don't exist.

---

Every request:

```text
Cache MISS
Database HIT
```

Eventually:

```text
Database Overloaded
```

---

# Why Called Penetration?

Because requests:

```text
Penetrate
Through Cache
Into Database
```

every time.

Cache offers no protection.

---

# Solution 1: Cache Null Values

Suppose:

```java
getCustomer(99999999L)
```

returns:

```text
null
```

Store it.

```text
customers::99999999
      |
      v
    NULL
```

TTL:

```text
5 minutes
```

---

Next request:

```text
Cache HIT
```

returns:

```text
null
```

No database call.

---

This is exactly why we learned:

```java
unless = "#result == null"
```

carefully.

Sometimes you WANT to cache null.

Sometimes you DON'T.

Business decision.

---

# Solution 2: Bloom Filter

A very famous interview topic.

Think of Bloom Filter as:

```text
Fast Existence Checker
```

---

Before Redis:

```text
Request
   |
   v
Bloom Filter
```

---

If filter says:

```text
Definitely Not Present
```

Reject immediately.

No Redis.

No DB.

---

Example:

```text
Customer 99999999
```

Bloom Filter:

```text
Not Possible
```

Request ends.

---

# 2. Cache Breakdown (Stampede)

We already studied this.

---

Suppose:

```text
customer::101
```

is very popular.

TTL:

```text
1 hour
```

---

At:

```text
11:00
```

Cache expires.

---

Suddenly:

```text
50,000 users
```

request same customer.

---

Flow:

```text
MISS
MISS
MISS
MISS
MISS
MISS
```

All hit database.

---

Database:

```text
Overloaded
```

---

This is:

```text
Cache Breakdown
=
Cache Stampede
```

---

# Key Point

Only:

```text
ONE HOT KEY
```

expires.

Example:

```text
interestRate
```

or

```text
customer::101
```

---

# Visualization

```text
Popular Cache Key
         |
      Expires
         |
         v
Thousands Of Requests
         |
         v
Database Flooded
```

---

# Solutions

```text
Distributed Lock
Refresh Ahead
Long TTL
Randomized TTL
```

---

# 3. Cache Avalanche

This is different.

---

Instead of:

```text
One Key Expired
```

Imagine:

```text
1 Million Keys Expired
```

at the same moment.

---

Example

At:

```text
10:00 AM
```

you cached:

```text
customer::1
customer::2
customer::3
...
customer::1000000
```

All with:

```text
TTL = 1 Hour
```

---

At:

```text
11:00 AM
```

all expire together.

---

Now users request:

```text
Customer 1
Customer 2
Customer 3
Customer 4
...
```

---

Every request:

```text
MISS
```

---

Database gets:

```text
Thousands
Millions
of Queries
```

simultaneously.

---

This is:

```text
Cache Avalanche
```

---

# Why Called Avalanche?

Think of snow.

Initially:

```text
One Snowflake
```

Nothing happens.

---

Suddenly:

```text
Entire Mountain Falls
```

Everything collapses together.

---

Same idea.

---

# Visualization

### Breakdown

```text
One Key
   |
Expires
   |
Thousands Requests
```

---

### Avalanche

```text
Millions Of Keys
       |
Expire Together
       |
Millions Requests
```

---

Huge difference.

---

# Banking Example

Suppose Redis stores:

```text
All Customer Profiles
All Branch Data
All Interest Rates
All Loan Rules
```

---

A Redis node crashes.

Everything disappears.

---

Now:

```text
100,000 users
```

login.

---

Every request:

```text
Database Hit
```

---

Database may collapse.

This is also considered a form of avalanche.

---

# Solution 1: Random TTL

Bad:

```text
All Keys
TTL = 1 Hour
```

---

Good:

```text
Customer1 = 61 mins
Customer2 = 64 mins
Customer3 = 67 mins
Customer4 = 70 mins
```

---

Expirations spread out.

---

# Solution 2: Redis Cluster

Instead of:

```text
One Redis Server
```

Use:

```text
Redis Cluster
```

If one node fails:

```text
Replica Takes Over
```

---

# Solution 3: Multi-Level Cache

```text
Application Cache
       |
       v
Redis
       |
       v
Database
```

---

Even if Redis fails:

```text
Local Cache
```

may still serve some requests.

---

# Easy Interview Memory Trick

Think:

---

## Cache Penetration

```text
Data Never Exists
```

Example:

```text
Customer 999999999
```

Every request hits DB.

---

## Cache Breakdown

```text
One Hot Key Expires
```

Example:

```text
interestRate
```

50,000 requests hit DB.

---

## Cache Avalanche

```text
Many Keys Expire Together
```

Example:

```text
1 Million Cache Entries
```

expire at 11:00 AM.

---

# Quick Comparison Table

|Feature|Penetration|Breakdown|Avalanche|
|---|---|---|---|
|Data Exists?|❌ No|✅ Yes|✅ Yes|
|Expired Key Count|None|One Hot Key|Many Keys|
|DB Load|High|Very High|Extreme|
|Typical Cause|Invalid IDs|Hot Key Expired|Mass Expiry / Redis Failure|
|Solution|Null Cache, Bloom Filter|Lock, Refresh Ahead|Random TTL, Cluster|

---

# Interview Answer (2-Minute Version)

**Cache Penetration** occurs when requests repeatedly query data that does not exist, causing every request to bypass the cache and hit the database.

**Cache Breakdown (Stampede)** occurs when a highly popular cache entry expires and many requests simultaneously hit the database to rebuild it.

**Cache Avalanche** occurs when a large number of cache entries expire or a cache server fails, causing massive traffic to hit the database at once.

---

At this point you've covered nearly all practical Redis + Spring Cache interview topics.

The next advanced topic is **Bloom Filters**, because interviewers often ask:

> "You mentioned Bloom Filters prevent Cache Penetration. What exactly is a Bloom Filter and how does it work internally?"

That's a favorite senior-level caching interview question.