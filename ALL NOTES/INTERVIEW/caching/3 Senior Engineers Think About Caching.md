---
notion_page_id: 3f5db6aa-17a8-815f-b884-f22522dd1445
---
Great. Before moving to Module 2, try answering these yourself first.

|Entity|Cache? (Yes/No)|Why?|
|---|---|---|
|Customer Profile|?|?|
|Customer Address|?|?|
|Account Balance|?|?|
|Transaction History|?|?|
|Bank Branch Details|?|?|
|Currency Exchange Rates|?|?|
|OTP|?|?|
|Loan Interest Rates|?|?|

Don't worry about being 100% correct. The goal is to develop the **decision-making process** that senior engineers use.

---

# How Senior Engineers Think About Caching

They don't ask:

> "Can I cache this?"

They ask:

### 1. How often does it change?

Example:

```text
Branch Name
```

Changes maybe once in years.

Excellent cache candidate.

---

### 2. What happens if stale data is shown?

Example:

```text
Account Balance = ₹10,000
Actual = ₹2,000
```

Very dangerous.

Poor cache candidate.

---

### 3. How frequently is it read?

Example:

```text
Customer Profile
```

Read thousands of times.

Updated rarely.

Excellent candidate.

---

### 4. Is the data security-sensitive?

Example:

```text
OTP
```

Never cache in application-level caches.

---

# The Golden Formula

Interviewers love this principle:

> Cache data that is **read frequently and written rarely**.

Or:

```text
High Read
+
Low Write
=
Good Cache Candidate
```

---

# Preview of Module 2

In the next lesson we'll classify banking data into:

## Category A — Excellent Cache Candidates

Examples:

- Branch Details
    
- Customer Profile
    
- Loan Products
    
- Currency Rates
    

---

## Category B — Cache Carefully

Examples:

- Customer Address
    
- Loan Status
    
- Card Details
    

---

## Category C — Never Cache

Examples:

- OTP
    
- Live Account Balance
    
- Payment Processing State
    

---

We'll also discuss real interview scenarios like:

### Interview Question

> Your manager says:
> 
> "The account balance API is slow. Let's cache account balances for 5 minutes."
> 
> Would you agree?

A senior engineer's answer is very different from a junior engineer's answer.

---

### Real-Life Example We'll Build

We'll design:

```text
Customer Service
    ↓
Redis Cache
    ↓
MySQL
```

and decide exactly:

- What gets cached
    
- What TTL to use
    
- What should be evicted
    
- What should never enter Redis
    

Reply with your answers for the 8 entities, and I'll review them like an interviewer before we continue.