---
notion_page_id: 3f5db6aa-17a8-81f7-8b89-c4bb52e55cca
---
Yes. Let's do it **practically in Spring Boot**, step by step.

I'll use **Hibernate L2 + JCache + Ehcache** because it makes the architecture easy to understand. Hibernate provides `hibernate-jcache` specifically for integrating JCache implementations as the L2 provider. ([Hibernate Documentation](https://docs.hibernate.org/orm/6.6/quickstart/html_single/?utm_source=chatgpt.com "Getting Started with Hibernate"))

> **Important:** Hibernate L2 is not enabled merely by adding `@Cacheable`. You need an actual L2 cache provider/region factory, and then you mark the entities/collections that should be cached. Hibernate's default is that no entity data is eligible for L2 caching unless configured. ([Hibernate Documentation](https://docs.hibernate.org/stable/core/javadocs/org/hibernate/annotations/Cache.html?utm_source=chatgpt.com "Cache (Hibernate Javadocs)"))

---

# 1. Architecture we are building

Forget Caffeine and Redis for the moment.

We're building only:

```text
              repository.findById(1)
                       │
                       ↓
              Hibernate Session
                       │
                       ↓
                  ┌────────┐
                  │   L1   │
                  │Persistence
                  │ Context │
                  └────┬───┘
                       │
                     MISS
                       ↓
                  ┌────────┐
                  │   L2   │
                  │ Ehcache │
                  └────┬───┘
                       │
                     MISS
                       ↓
                  ┌────────┐
                  │Database│
                  └────────┘
```

After the first database load:

```text
Database
   ↓
Hibernate L2
   ↓
Hibernate L1
   ↓
Application
```

Then another transaction can potentially do:

```text
New Persistence Context
        ↓
       L1 MISS
        ↓
       L2 HIT ✅
        ↓
     No SQL
```

That is the whole point of Hibernate L2.

---

# 2. Add dependencies

If you're using Maven, add:

```xml
<dependency>
    <groupId>org.hibernate.orm</groupId>
    <artifactId>hibernate-jcache</artifactId>
</dependency>

<dependency>
    <groupId>org.ehcache</groupId>
    <artifactId>ehcache</artifactId>
</dependency>
```

Your Spring Boot dependency management should manage compatible versions.

`hibernate-jcache` is Hibernate's JCache integration module. ([Hibernate Documentation](https://docs.hibernate.org/orm/6.6/quickstart/html_single/?utm_source=chatgpt.com "Getting Started with Hibernate"))

---

# 3. Enable Hibernate L2

In:

```text
src/main/resources/application.properties
```

put:

```properties
spring.jpa.properties.hibernate.cache.use_second_level_cache=true
spring.jpa.properties.hibernate.cache.region.factory_class=org.hibernate.cache.jcache.JCacheRegionFactory
```

The important properties are:

```properties
hibernate.cache.use_second_level_cache=true
hibernate.cache.region.factory_class=...
```

Hibernate's documentation states that configuring a `RegionFactory` enables the L2 cache; without a provider/region factory, the default is no caching. ([Hibernate Documentation](https://docs.hibernate.org/orm/6.6/javadocs/org/hibernate/cfg/CacheSettings.html?utm_source=chatgpt.com "CacheSettings (Hibernate Javadocs)"))

---

# 4. Configure Ehcache

Create:

```text
src/main/resources/ehcache.xml
```

For example:

```xml
<?xml version="1.0" encoding="UTF-8"?>

<config
        xmlns="http://www.ehcache.org/v3"
        xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
        xsi:schemaLocation="
        http://www.ehcache.org/v3
        http://www.ehcache.org/schema/ehcache-core.xsd">

    <cache alias="com.example.demo.entity.Customer">

        <key-type>java.lang.Long</key-type>

        <expiry>
            <ttl unit="minutes">30</ttl>
        </expiry>

        <resources>
            <heap unit="entries">1000</heap>
        </resources>

    </cache>

</config>
```

Replace:

```text
com.example.demo.entity.Customer
```

with the actual package + entity class in your project.

---

# 5. Tell Hibernate which entity should use L2

Suppose you have:

```java
@Entity
public class Customer {

    @Id
    private Long id;

    private String name;
}
```

Add:

```java
@Entity
@Cacheable
@Cache(usage = CacheConcurrencyStrategy.READ_WRITE)
public class Customer {

    @Id
    private Long id;

    private String name;
}
```

Imports:

```java
import jakarta.persistence.Cacheable;
import org.hibernate.annotations.Cache;
import org.hibernate.annotations.CacheConcurrencyStrategy;
```

Hibernate's `@Cache` annotation identifies an entity/collection as eligible for second-level caching and lets you specify the concurrency strategy. ([Hibernate Documentation](https://docs.hibernate.org/stable/core/javadocs/org/hibernate/annotations/Cache.html?utm_source=chatgpt.com "Cache (Hibernate Javadocs)"))

---

# 6. Why do we need `READ_WRITE`?

Because Hibernate needs to know **how the cache should behave when multiple transactions read/write the entity**.

For example:

```java
@Cache(
    usage = CacheConcurrencyStrategy.READ_WRITE
)
```

means:

> This entity can be read and updated, and Hibernate should use its read/write cache concurrency strategy.

Hibernate provides strategies including:

```text
READ_ONLY
READ_WRITE
NONSTRICT_READ_WRITE
TRANSACTIONAL
```

For immutable/reference data, `READ_ONLY` is generally the simplest and best-performing choice. `READ_WRITE` is intended for entities that can be updated and uses soft-lock semantics. ([Hibernate Documentation](https://docs.hibernate.org/orm/6.6/javadocs/org/hibernate/annotations/CacheConcurrencyStrategy.html?utm_source=chatgpt.com "CacheConcurrencyStrategy (Hibernate Javadocs)"))

---

# 7. Now test it

Suppose your repository is:

```java
public interface CustomerRepository
        extends JpaRepository<Customer, Long> {
}
```

And service:

```java
@Service
public class CustomerService {

    private final CustomerRepository repository;

    public CustomerService(CustomerRepository repository) {
        this.repository = repository;
    }

    @Transactional
    public Customer getCustomer(Long id) {
        return repository.findById(id).orElseThrow();
    }
}
```

Call:

```text
GET /customers/1
```

---

# 8. First request

Suppose Customer `1` isn't anywhere in cache.

Hibernate does:

```text
repository.findById(1)
          ↓
      Hibernate
          ↓
       L1 MISS
          ↓
       L2 MISS
          ↓
       SQL query
          ↓
      Database
```

You will see something like:

```sql
select
    c1_0.id,
    c1_0.name
from customer c1_0
where c1_0.id=?
```

Then Hibernate gets:

```text
Customer 1
```

and L2 becomes populated.

Conceptually:

```text
L2
└── Customer#1
```

---

# 9. Second request — important part

Now imagine the first transaction/session has finished.

A **new transaction** comes in.

This is where L2 demonstrates its purpose.

```text
Request 2
    ↓
New Persistence Context
    ↓
L1 MISS
    ↓
L2 HIT ✅
    ↓
Customer#1
```

There should be **no database SELECT for that entity**.

That's the key difference between L1 and L2.

---

# 10. Why L2 works across transactions

Imagine:

```text
Transaction 1
       │
       ↓
Persistence Context A
       │
       └── L1
       
       ↘
        Hibernate L2
       ↗
       
Transaction 2
       │
       ↓
Persistence Context B
       │
       └── L1
```

L1:

```text
A's L1 ≠ B's L1
```

but:

```text
A ──┐
    ├──> Hibernate L2
    │
B ──┘
```

Both Persistence Contexts can use the same L2 cache associated with the Hibernate `SessionFactory`. ([Hibernate Documentation](https://docs.hibernate.org/orm/6.6/javadocs/org/hibernate/annotations/CacheConcurrencyStrategy.html?utm_source=chatgpt.com "CacheConcurrencyStrategy (Hibernate Javadocs)"))

---

# 11. What happens when you update the entity?

Suppose:

```java
@Transactional
public void updateCustomer(Long id) {

    Customer customer =
        repository.findById(id).orElseThrow();

    customer.setName("New Name");
}
```

Hibernate's dirty checking detects the change.

When the transaction is flushed/committed, Hibernate handles the corresponding L2 cache interaction according to the configured concurrency strategy.

With:

```java
@Cache(usage = CacheConcurrencyStrategy.READ_WRITE)
```

Hibernate uses its read/write strategy to help prevent stale cache data during concurrent updates. ([Hibernate Documentation](https://docs.hibernate.org/orm/6.6/javadocs/org/hibernate/annotations/CacheConcurrencyStrategy.html?utm_source=chatgpt.com "CacheConcurrencyStrategy (Hibernate Javadocs)"))

So you generally **don't manually put the entity into the Hibernate L2 cache**.

That's an important difference from something like:

```java
@CachePut
```

with Spring Cache.

---

# 12. You don't use `@Cacheable` from Spring here

This is an important distinction.

For Spring application caching:

```java
@Cacheable("customers")
public Customer getCustomer(Long id) {
    ...
}
```

That's:

```text
Spring Cache
     ↓
Caffeine / Redis / etc.
```

For Hibernate L2:

```java
@Entity
@Cacheable
@Cache(usage = CacheConcurrencyStrategy.READ_WRITE)
public class Customer {
}
```

This `@Cacheable` is:

```java
jakarta.persistence.Cacheable
```

and:

```java
@Cache
```

is:

```java
org.hibernate.annotations.Cache
```

So don't mix them up.

---

# 13. Entity L2 vs query cache

For now, **do not enable query caching**.

Hibernate L2 entity caching is enough to learn first.

You don't need:

```properties
spring.jpa.properties.hibernate.cache.use_query_cache=true
```

That is a separate feature.

Hibernate explicitly distinguishes caching entities/collections from caching **query results**. Query caching must be enabled separately. ([Hibernate Documentation](https://docs.hibernate.org/orm/6.6/javadocs/org/hibernate/query/SelectionQuery.html?utm_source=chatgpt.com "SelectionQuery (Hibernate Javadocs)"))

---

# 14. How to verify that L2 is actually working

Enable Hibernate statistics:

```properties
spring.jpa.properties.hibernate.generate_statistics=true
```

Then you can inspect Hibernate statistics.

For example, programmatically:

```java
@Autowired
private EntityManagerFactory entityManagerFactory;
```

Then:

```java
SessionFactory sessionFactory =
        entityManagerFactory.unwrap(SessionFactory.class);

Statistics statistics =
        sessionFactory.getStatistics();

System.out.println(
        "L2 hits = " + statistics.getSecondLevelCacheHitCount()
);

System.out.println(
        "L2 misses = " + statistics.getSecondLevelCacheMissCount()
);

System.out.println(
        "L2 puts = " + statistics.getSecondLevelCachePutCount()
);
```

You'll be able to see:

```text
L2 puts   = 1
L2 hits   = 1
L2 misses = 1
```

for a simple first-load/second-load test.

---

# 15. The complete picture

Now combine everything you've been learning.

You could have:

```text
                  APPLICATION
                       │
                       ↓
             Spring @Cacheable
                       │
              ┌────────┴────────┐
              ↓                 ↓
         Caffeine             Redis
           L1                  L2
              │                 │
              └────────┬────────┘
                       ↓
                  Repository
                       │
                       ↓
                  Hibernate
                       │
              ┌────────┴────────┐
              ↓                 ↓
       Hibernate L1       Hibernate L2
     Persistence Context  Second-Level
              │                 │
              └────────┬────────┘
                       ↓
                    Database
```

But **these are two independent caching mechanisms**:

```text
Spring caching
Caffeine / Redis
       ≠
Hibernate caching
L1 / L2
```

That's the distinction you were asking about earlier.

---

## The 5 things you need to remember

|Step|What you do|
|---|---|
|**1**|Add `hibernate-jcache` + a JCache provider|
|**2**|Configure `hibernate.cache.region.factory_class`|
|**3**|Enable `hibernate.cache.use_second_level_cache`|
|**4**|Mark selected entities with Hibernate `@Cache`|
|**5**|Choose a concurrency strategy such as `READ_ONLY` or `READ_WRITE`|

And the runtime flow is:

```text
findById()
    ↓
Hibernate L1
    ↓ MISS
Hibernate L2
    ↓ MISS
Database
    ↓
L2 populated
    ↓
L1 populated
```

On a later Persistence Context:

```text
findById()
    ↓
L1 MISS
    ↓
L2 HIT ✅
    ↓
NO DATABASE QUERY
```

That is **Hibernate Second-Level Cache in practice**. ([Hibernate Documentation](https://docs.hibernate.org/stable/core/javadocs/org/hibernate/annotations/Cache.html?utm_source=chatgpt.com "Cache (Hibernate Javadocs)"))
