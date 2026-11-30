---
notion_page_id: 3f5db6aa-17a8-813e-8468-c24ab91334be
---
Great. Before jumping into Redis configuration, there is one topic that every Spring Cache developer should understand:

# `sync = true` in `@Cacheable`

This is Spring's built-in solution for a **mini cache stampede** inside a single application instance.

Most developers never use it, but interviewers love asking about it.

---

# The Problem

Suppose this method:

```java
@Cacheable("customers")
public Customer getCustomer(Long id) {

    System.out.println("Fetching from DB");

    return repository.findById(id).get();
}
```

---

Cache is empty.

Now imagine 100 threads arrive simultaneously.

```text
Thread-1
Thread-2
Thread-3
...
Thread-100
```

All call:

```java
getCustomer(101L);
```

at exactly the same time.

---

# Without `sync = true`

Thread-1:

```text
Cache Miss
```

goes to DB.

---

Before Thread-1 stores result...

Thread-2 arrives:

```text
Cache Miss
```

goes to DB.

---

Thread-3:

```text
Cache Miss
```

goes to DB.

---

Thread-100:

```text
Cache Miss
```

goes to DB.

---

Result:

```text
100 Database Queries
```

for the same customer.

---

Visualization

```text
               DB
             / | \
            /  |  \
           /   |   \
         T1   T2   T3
               .
               .
             T100
```

Wasteful.

---

# Enter `sync = true`

```java
@Cacheable(
        value = "customers",
        key = "#id",
        sync = true
)
public Customer getCustomer(Long id) {

    System.out.println("Fetching from DB");

    return repository.findById(id).get();
}
```

---

Now same scenario.

100 threads.

All request:

```java
getCustomer(101L);
```

---

Thread-1:

```text
Cache Miss
```

Spring says:

```text
You are responsible
for loading this key.
```

Thread-1 proceeds.

---

Thread-2:

```text
Same Key
```

Spring says:

```text
Wait.
```

---

Thread-3:

```text
Wait.
```

---

Thread-100:

```text
Wait.
```

---

Thread-1:

```text
DB Query
```

returns customer.

Spring stores in cache.

---

Waiting threads wake up.

```text
Thread-2 → Cache Hit
Thread-3 → Cache Hit
Thread-4 → Cache Hit
...
Thread-100 → Cache Hit
```

---

Result:

```text
1 Database Query
```

instead of:

```text
100 Database Queries
```

---

# Visualization

Without sync:

```text
100 Threads
      |
      v
100 DB Queries
```

---

With sync:

```text
100 Threads
      |
      v
One Thread Loads Data
      |
      v
Cache Updated
      |
      v
99 Threads Use Cache
```

---

# Important Limitation

Many developers misunderstand this.

`sync = true` is **not a distributed lock**.

---

Suppose you have:

```text
Server A
Server B
Server C
```

---

Server A:

```text
100 Threads
```

Server B:

```text
100 Threads
```

Server C:

```text
100 Threads
```

---

Each server has its own JVM.

`sync = true` works only inside:

```text
One JVM
```

---

Result:

```text
Server A → 1 DB Query
Server B → 1 DB Query
Server C → 1 DB Query
```

Total:

```text
3 DB Queries
```

---

Not:

```text
1 DB Query
```

---

For true distributed coordination, you need:

```text
Redis Lock
Redisson
ZooKeeper
```

---

# Banking Example

Suppose:

```java
@Cacheable(
        value = "interestRates",
        sync = true
)
public InterestRate getCurrentRate() {

    return database.fetchRate();
}
```

---

At market opening:

```text
5000 Requests
```

arrive simultaneously.

---

Without sync:

```text
5000 DB Queries
```

---

With sync:

```text
1 DB Query
4999 Cache Hits
```

Huge improvement.

---

# When Should You Use It?

Use it when:

```text
Data Load Is Expensive
```

Examples:

```text
Interest Rates
Loan Rules
Exchange Rates
Configuration Data
Product Catalogs
```

---

Avoid relying on it for:

```text
Multiple Application Instances
```

because it doesn't coordinate across servers.

---

# Internal Idea

Think of Spring doing something like:

```java
lock(key);

try {
    loadData();
}
finally {
    unlock(key);
}
```

Not the exact code, but conceptually that's what happens.

---

# Interview Question

### What does `sync = true` do in `@Cacheable`?

It ensures that when multiple threads request the same cache key simultaneously and the key is missing, only one thread executes the method and loads the value. Other threads wait and then use the cached result once it is available.

---

# Interview Follow-up

### Does `sync = true` prevent cache stampede in a distributed system?

No.

It only synchronizes threads within a single JVM instance. In a multi-server environment, distributed locking mechanisms such as Redis locks or Redisson are needed.

---

This topic is often overlooked, but it's one of the few advanced `@Cacheable` attributes that interviewers may ask after `condition`, `unless`, and `key`. After this, the next practical Spring Cache topic would be **CacheManager and how Spring decides where your cache is actually stored**.