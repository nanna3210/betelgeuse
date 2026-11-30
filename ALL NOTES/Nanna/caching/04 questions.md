---
notion_page_id: 3f5db6aa-17a8-81c5-ab84-c807d06ed409
---
Good thinking, but this is exactly where senior-level caching decisions start becoming interesting.

# What You Got Right

You correctly challenged the idea that:

> Sensitive data should never be cached.

That's not always true.

Many developers say:

```text
PAN → Sensitive → Don't Cache
```

That is an oversimplification.

The real question is:

```text
Is it read frequently?
Is it expensive to fetch?
Can we secure the cache?
Can we handle stale data?
```

Not simply:

```text
Sensitive = Never Cache
```

In many enterprises:

- Customer profile is cached
    
- Mobile number is cached
    
- PAN may be cached
    
- Aadhaar may be cached
    

provided Redis is secured properly.

---

# Where I Would Challenge Your Answer

You said:

> PAN and Aadhaar should use @CachePut

This is not completely correct.

Remember:

`@CachePut` is **not chosen because data rarely changes.**

`@CachePut` is chosen when:

> "Whenever this method executes, update the cache with the latest value."

Example:

```java
@CachePut(value = "customers", key = "#customer.id")
public Customer updateCustomer(Customer customer) {
    return repository.save(customer);
}
```
For `@CachePut`, the method is **always executed**, the database is updated, and then the cache is updated with the returned value.

### Mermaid Flow
```mermaid
flowchart LR  

A[Update Customer Request] --> B[updateCustomer customer]  
B --> C[repository.save customer] 
C --> D["(Database)"]  
D --> E[Updated Customer Returned]  
E --> F["@CachePut<br/>key = customer.id"]  

F --> G["(customers Cache)"]  

G --> H[Return Response]
```

```mermaid
sequenceDiagram  
participant Client  
participant Service  
participant DB as Database  
participant Cache  
Client->>Service: updateCustomer(customer)  
Service->>DB: save(customer)  
DB-->>Service: Updated Customer  
Service->>Cache: Put(customer.id, customer)  
Cache-->>Service: Cached  
Service-->>Client: Updated Customer
```
____________________________________________

Flow:

```text
Update DB
↓
Update Cache
↓
Return Updated Object
```

So the reason for using `@CachePut` is:

```text
Keep cache synchronized after update
```

not

```text
Data changes rarely
```

This distinction is asked in interviews.

---
![pasted image 20260910223729.png](.assets/obsidian-1796022676920/Nanna-Pasted-image-20260910223729.png)
# Bigger Issue: Mobile Number TTL = 24 Hours

This is where I would push back as an architect.

Let's say:

```text
Old Mobile:
9876543210
```

Customer updates:

```text
New Mobile:
9999999999
```

After 5 minutes:

```text
Database = New Number

Cache = Old Number
```

Now:

- OTP goes to wrong number
    
- Fraud alerts go to wrong number
    
- Transaction alerts go to wrong number
    

Huge banking problem.

---

# Better Solution

Instead of:

```text
TTL = 24 Hours
```

I would do:

```text
Cache Customer Profile
+
Evict/Update cache immediately when profile changes
```

Example:

```java
@CachePut(value="customerProfile", key="#customer.id")
public Customer updateMobile(Customer customer)
```

or

```java
@CacheEvict(value="customerProfile", key="#customer.id")
```

Then:

```text
Update DB
↓
Update/Evict Cache
↓
Next Request Gets Fresh Data
```

Much safer.

---

# Senior Engineer Thought Process

When evaluating caching:

### Question 1

How often is it read?

### Question 2

How often is it written?

### Question 3

What happens if stale data is shown?

This third question is the one most developers forget.

For mobile number:

```text
Read Frequency = Medium

Write Frequency = Low

Impact of Stale Data = Very High
```

Therefore:

```text
Cache = Yes

Long TTL = No

Immediate Update/Eviction = Yes
```

---

# Interview Follow-Up

Suppose the customer profile is cached.

Customer updates:

```text
Name
Mobile Number
Address
```

Which approach would you choose and why?

### Option A

```java
@CacheEvict
```

Remove cache entry.

Next request reloads from DB.

### Option B

```java
@CachePut
```

Update cache immediately with new object.

Which would you choose in a banking application, and why?

This is one of the most common Spring Cache interview questions.