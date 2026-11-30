---
notion_page_id: 3f5db6aa-17a8-8137-8df7-ce7c5f880ea3
---
Yes. **Randomized TTL (jitter)** is one of the primary solutions to a cache avalanche.

### How it works

Instead of giving every cache entry the same expiration time:

```text
Product A -> 60 min
Product B -> 60 min
Product C -> 60 min
```

give each entry a slightly different TTL:

```text
Product A -> 63 min
Product B -> 68 min
Product C -> 72 min
Product D -> 61 min
```

Now the keys expire gradually instead of all at once.

---

### Spring Boot + Redis Example

Without randomization:

```java
redisTemplate.opsForValue()
    .set(key, value, Duration.ofMinutes(60));
```

With randomization:

```java
int baseTtl = 60;
int randomExtra = ThreadLocalRandom.current().nextInt(0, 15);

redisTemplate.opsForValue()
    .set(
        key,
        value,
        Duration.ofMinutes(baseTtl + randomExtra)
    );
```

Possible TTLs:

```text
60 min
61 min
62 min
...
74 min
```

---

### Why it helps

Without random TTL:

```text
10,000 keys cached at 09:00
10,000 keys expire at 10:00
DB gets hammered
```

With random TTL:

```text
10,000 keys cached at 09:00

Expire between:
10:00 and 10:15
```

Database load becomes spread out:

```text
10:00 -> 600 expirations
10:01 -> 700 expirations
10:02 -> 500 expirations
...
```

instead of:

```text
10:00 -> 10,000 expirations
```

---

### Typical Production Pattern

A common approach is:

```text
TTL = Base TTL + Random Jitter
```

Examples:

```text
30 min + random(0-5 min)
1 hour + random(0-15 min)
24 hours + random(0-60 min)
```

Rule of thumb:

- Small TTLs → small jitter
    
- Large TTLs → larger jitter
    

---

### Limitation

Random TTL **reduces avalanches**, but it does not solve **cache stampedes**.

Example:

```text
Product:123 expires
100 users request Product:123 simultaneously
```

All 100 requests may still hit the database unless you also use a **distributed lock** or **single-flight loading**.

That's why a robust caching strategy often combines:

1. **Long TTL** → fewer expirations
    
2. **Randomized TTL** → prevent avalanches
    
3. **Distributed Lock** → prevent stampedes
    
4. **Refresh Ahead** → keep hot data fresh before expiry
    

Randomized TTL specifically addresses the **"many keys expiring together"** problem.