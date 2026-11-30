---
notion_page_id: 3f5db6aa-17a8-813d-bd8a-e3be6c59fc62
---
## 🧠 Temporal — in one line

**Temporal** is a system that lets you write **reliable, stateful workflows (orchestrators)** in code—while it **handles failures, retries, and state** for you.

---

## 💡 Plain English

> Temporal is like a **smart orchestrator that never forgets** what step it was on—even if your service crashes.

---

## 🏗️ What it really does

You write something like:

```text
Step 1: Debit account
Step 2: Credit account
Step 3: Send notification
```

Temporal:

- Runs these steps **in order**
    
- **Remembers progress**
    
- If something fails → **retries or lets you compensate**
    
- If your app crashes → **resumes from last step**
    

---

## 🔄 How it fits your understanding

|Concept you know|In Temporal|
|---|---|
|Orchestrator service|**Workflow**|
|Service calls (Feign/REST)|**Activities**|
|Retry logic|**Built-in**|
|DB state tracking|**Handled internally**|
|Saga/compensation|**Supported cleanly**|

---

## 🧩 Tiny example (your banking flow)

```text
Workflow (Temporal)
   ↓
Debit → Credit → Notify
```

If **Credit fails**:

- Temporal can **retry**, or
    
- You add Saga → **refund debit**
    

---

## ⚙️ Why people use it

Without Temporal:

- You write retry logic ❌
    
- You store state in DB ❌
    
- You handle crashes ❌
    

With Temporal:

- All of that is **handled for you** ✅
    

---

## 🧠 Real analogy

- Your current orchestrator = a person with **no memory**
    
- Temporal = a person with a **perfect notebook + auto-retry brain**
    

---

## 🎯 Final clarity

> Temporal is a **tool to implement orchestration reliably**, especially for **distributed systems and long-running processes**.

---

If you want, next I can:

- Show **how your existing orchestrator-service maps line-by-line to Temporal**
    
- Or build a **real banking transfer workflow using Temporal + Kafka**