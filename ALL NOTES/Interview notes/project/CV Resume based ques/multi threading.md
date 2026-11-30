---
notion_page_id: 3f5db6aa-17a8-81d7-b95b-d953ea77ca38
---
Good move—this is exactly how you prepare smartly.  
I’ll give you a **FAANG-level answer you can learn + understand**, not just memorize.

---

# ✅ **Perfect Answer: Multithreading (Interview-Ready)**

> “We used multithreading mainly to improve performance and reduce latency in APIs where multiple independent operations were involved.
> 
> For example, in one of our transaction-related flows, a request required:
> 
> - Fetching user details
>     
> - Validating account information
>     
> - Calling another service for additional data
>     
> 
> Initially, these were executed sequentially, which increased response time.
> 
> To optimize this, we introduced **asynchronous processing using thread pools (ExecutorService / @Async in Spring)**, allowing independent tasks to run in parallel.
> 
> For example:
> 
> - User validation and external service calls were executed in parallel threads
>     
> - Results were combined once all tasks completed
>     
> 
> This reduced overall response time significantly, since we avoided blocking on each step.
> 
> We also ensured proper thread management using fixed thread pools to avoid resource exhaustion.
> 
> In some cases, we combined this with Redis caching to further reduce repeated calls.
> 
> The main problem it solved was **reducing latency and improving throughput for high-traffic APIs**.”

---

# 🔍 If Interviewer Goes Deeper (VERY IMPORTANT)

### ❓ “What challenges did you face?”

> “We had to be careful about thread management and avoid creating too many threads, so we used controlled thread pools. Also, we ensured exception handling and timeouts were properly managed in async flows.”

---

### ❓ “Why not just use reactive programming?”

> “Our system was already based on Spring MVC, so introducing full reactive stack would have required significant changes. Async processing gave us a simpler and effective improvement without major refactoring.”

---

### ❓ “How did you combine results?”

> “We used Future/CompletableFuture to execute tasks asynchronously and then combined results using methods like `allOf()` or `join()`.”

---

# 🧠 Key Concepts You Just Covered

Without realizing, this answer shows:

- Parallel processing
    
- Thread pools
    
- Async design
    
- Performance optimization
    
- Tradeoffs
    

👉 This is exactly what FAANG interviewers want.

---

# 🚀 Next Question (Continuing Mock Interview)

### ❓ Q6: Kafka (Very Important)

**“Explain how you used Kafka. What problem did it solve, and how did you handle failures?”**

👉 I’m expecting:

- Why Kafka (decoupling, async)
    
- Producer/Consumer
    
- Retry / DLQ
    
- Real scenario
    

---

Answer this next.