---
notion_page_id: 3f5db6aa-17a8-816f-8fa2-c00a754eff63
---

Good question—this is where people often get confused when moving to distributed systems.

Let’s answer it in a simple, real-world way.

---

## 🧠 What happens with pods?

When you run multiple pods (say in Kubernetes), you usually have:

```text
Pod A   → your app
Pod B   → your app
Pod C   → your app
```

All of them are **the same application**, just running multiple copies.

---

## 🗄️ Do they have the same DB?

👉 **Yes, in most real systems they all connect to the SAME database.**

So it looks like:

```text
Pod A ─┐
Pod B ─┼──→ Shared Database
Pod C ─┘
```

---

## 🧠 Why same DB?

Because:

- all pods must see the same data
    
- consistency is required
    
- otherwise each pod would have its own isolated world
    

---

### ❌ If each pod had its own DB

```text
Pod A → DB A
Pod B → DB B
```

Problems:

- data mismatch
    
- no consistency
    
- impossible to coordinate
    

👉 This is almost never used for normal applications.

---

## ⚠️ Important: Even with same DB, problems still exist

Now connect this to your earlier question about `synchronized`.

Even if all pods share the same DB:

```text
Pod A and Pod B both read same record
```

They can still:

- read same data
    
- process it simultaneously
    
- write conflicting updates
    

👉 This is called **race condition**

---

## 🧠 So what actually ensures safety?

You need **distributed-safe mechanisms**, like:

- database transactions / locks
    
- unique constraints (idempotency)
    
- optimistic locking
    
- message queues
    
- orchestration tools like Temporal
    

---

## 🔁 Real example (your travel/payment case)

```text
User clicks "Book Trip" twice
→ Pod A handles request
→ Pod B handles request
```

Both talk to same DB.

Without protection:

- two bookings created ❌
    
- duplicate payment ❌
    

---

## ✅ How real systems handle it

They don’t rely on pods—they rely on:

- **DB constraints** → prevent duplicates
    
- **idempotency keys** → same request = same result
    
- **Temporal workflows** → single source of truth
    

---

## 🎯 Final understanding

> Pods are just multiple copies of your application, and they typically share the same database, but you still need proper coordination mechanisms to avoid conflicts.

---

If you want, I can next show:

👉 how **idempotency + DB + Temporal together prevent duplicate booking** in your exact travel example

That’s where everything connects 🔥