---
notion_page_id: 3f5db6aa-17a8-8190-b125-c564f9d81849
---
Short answer: **`synchronized` does not work for coordination in a distributed system.** It still works—but only **inside a single JVM**.

Let me explain it without jargon.

---

Imagine you have two instances of your service running:

```text
Service Instance A (JVM A)
Service Instance B (JVM B)
```

Now you write:

```java
synchronized void process() {
   // critical section
}
```

What happens?

- In **Instance A**, only one thread at a time can enter `process()` ✔️
    
- In **Instance B**, only one thread at a time can enter `process()` ✔️
    

But here’s the problem:

> Instance A has no idea what Instance B is doing.

So both can run the “critical section” at the same time.

---

That’s why we say:

> `synchronized` is **local locking**, not **distributed locking**

---

Now think about a real distributed case like payment:

```text
Two requests hit two different pods:
→ both try to process same order
```

If you rely on `synchronized`:

- Pod A processes payment
    
- Pod B ALSO processes payment ❌ (duplicate)
    

Because locks are not shared across machines.

---

So the real answer is:

> `synchronized` works perfectly inside one JVM, but it **cannot coordinate across multiple services or instances**, so it is useless for distributed consistency.

---

### What do we use instead?

In distributed systems, you replace `synchronized` with things that **all nodes can see**:

- database locks (row-level locking)
    
- distributed locks (Redis, Zookeeper, etcd)
    
- idempotency keys
    
- message queues / Kafka
    
- orchestration systems like Temporal
    

---

### Connect it to what you’re learning

When you use Temporal:

- You don’t rely on `synchronized`
    
- Temporal guarantees:
    
    - ordering
        
    - retries
        
    - single execution semantics
        

So it solves the problem at a **system level**, not thread level.

---

### Simple analogy

```text
synchronized = locking a room inside your house

distributed system = multiple houses

Locking your room doesn’t stop someone in another house.
```

---

### Final takeaway

> `synchronized` is for thread safety inside a single application instance.  
> Distributed systems need coordination mechanisms that work across processes and machines.

---

If you want, I can show you how **idempotency + Temporal replaces synchronized logic in your payment/travel example**—that’s where this becomes very practical.