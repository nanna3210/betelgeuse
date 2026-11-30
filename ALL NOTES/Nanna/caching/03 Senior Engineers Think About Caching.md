---
notion_page_id: 3f5db6aa-17a8-819d-a477-fa55cce645c2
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
### Interview answer

> **"I wouldn't blindly agree. Account balance is dynamic and financially sensitive, so a 5-minute cache could return stale information. I'd first profile the API to identify the bottleneck. If the database query is the problem, I'd optimize it first. If caching is still necessary, I'd use a strategy that maintains the required consistency, such as invalidating or updating the cache whenever the balance changes, rather than relying only on a 5-minute TTL."**
> ### What I would ask first

Before caching, I'd investigate **why the API is slow**:
```text
Account Balance API
        ↓
Where is the  slow part?
        ↓
 ┌──────────────┬──────────────┬──────────────┐
 │ DB query     │ Network       │ Application  │
 │                    │                      │ processing   │
 └──────────────┴──────────────┴──────────────┘
```
 Maybe the database query is poorly indexed.
Maybe there are unnecessary joins.
Maybe the API is making multiple database calls.
Maybe another downstream service is slow.
**Caching should not be the first solution just because an API is slow.**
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