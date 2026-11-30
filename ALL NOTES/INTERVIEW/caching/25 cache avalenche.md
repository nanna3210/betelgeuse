---
notion_page_id: 3f5db6aa-17a8-81a0-b3cb-fd24e0a1e1d0
---
It's called a **cache avalanche** because it resembles a real snow avalanche:

- For a while, everything is stable.
    
- Then a large number of cache entries expire at roughly the same time.
    
- Suddenly, a huge volume of requests "falls through" the cache and hits the database/backend all at once.
    
- The backend becomes overloaded, causing slowdowns, timeouts, or failures.
    
- Those failures can cascade into other services, creating a system-wide impact.
    

### Visual Example

Normal operation:

```text
Requests
   |
   v
Cache (99% hits)
   |
   v
Database (few requests)
```

After an avalanche:

```text
10,000 cache keys expire at 12:00

Requests
   |
   v
Cache (many misses)
   |
   v
Database (huge spike)
   |
   v
Slowdown / Timeouts
```

### Why Not Just "Cache Misses"?

A few cache misses are normal.

```text
1 key expires
-> 10 extra DB queries
```

No problem.

An avalanche is when **many keys expire together**:

```text
10,000 keys expire
-> 100,000 extra DB queries
```

The key characteristic is the **sudden surge**.

### Related Terms

People often confuse these:

|Term|What Happens|
|---|---|
|**Cache Miss**|One request doesn't find data in cache|
|**Cache Stampede**|Many requests try to rebuild the same missing key|
|**Cache Avalanche**|Many cache keys expire simultaneously, overwhelming backend|
|**Cache Penetration**|Requests repeatedly ask for data that doesn't exist|

### Example

Imagine an e-commerce site:

```java
cache.put(productId, product, TTL = 1 hour);
```

At 9:00 AM, 100,000 products are cached.

```text
All expire at 10:00 AM
```

At 10:00 AM:

```text
Users browsing products
        |
        v
100,000 cache misses
        |
        v
Database receives massive load
        |
        v
Database slows or crashes
```

That's the "avalanche"—a large mass of cache expirations triggering a cascading flood of backend requests.

**Randomized TTL** is the most common defense because it spreads expirations over time:

```text
Product A expires at 10:01
Product B expires at 10:07
Product C expires at 10:12
...
```

Instead of one giant avalanche, you get a manageable trickle of cache refreshes.