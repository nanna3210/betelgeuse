---
notion_page_id: 3f5db6aa-17a8-81b5-bb55-f64213951184
---
Yesss, this is a **very real senior-level architecture discussion** question 👇

# 🧠 Scenario 8 — Fixing Slowness Using Caching Instead of Only DB Tuning

### 🧩 System Context

Food delivery platform  
Backend using **PostgreSQL**  
Traffic-heavy endpoint:

**GET /restaurants?city=Bangalore**

---

## 🐢 Problem Observed

This API was extremely hot — called thousands of times per minute.

### Metrics Before Fix

|Metric|Value|
|---|---|
|API calls per minute|**18,000**|
|Avg response time|**1.9 sec**|
|P95 latency|**3.4 sec**|
|DB CPU usage|**88%**|
|DB reads per minute|**2.1 million**|

### Query Being Executed

```sql
SELECT r.id, r.name, r.rating, r.delivery_time
FROM Restaurants r
JOIN Cities c ON r.city_id = c.id
WHERE c.name = 'Bangalore'
AND r.is_active = true
ORDER BY r.rating DESC;
```

**Restaurants table size:** 8 million rows

Even after adding indexes, query time was **~420 ms**, but the problem was **volume**.

---

## 🔍 Key Realization

> This data changes rarely (restaurant list updates every 10–15 minutes),  
> but it's being queried **18,000 times per minute**.

So the problem was **repeated identical reads**, not bad SQL.

---

## ⚡ Optimization — Introduced Caching Layer

Used **Redis**.

### Cache Strategy

- Cache key: `restaurants:city:Bangalore`
    
- TTL (expiry): **10 minutes**
    
- Cache invalidated when restaurant data changes
    

### New Flow

1. API checks Redis
    
2. If data exists → return in **<10 ms**
    
3. If not → query DB → store in Redis → return
    

---

## 🚀 Results After Caching

|Metric|Before|After|
|---|---|---|
|Avg API response|1.9 sec|**42 ms**|
|P95 latency|3.4 sec|**85 ms**|
|DB CPU usage|88%|**34%**|
|DB reads per minute|2.1M|**140K**|
|Cache hit rate|—|**93%**|

### Performance Gain

⚡ API became **~45× faster**  
⚡ Database load reduced by **~85%**

---

## 🧠 Why DB Tuning Alone Was Not Enough

Even after:  
✔ Indexing  
✔ Query rewrite

Best DB time = **420 ms**

But caching reduced it to **42 ms** and protected DB from traffic spikes.

---

## 🎯 Interview Power Answer

> “We had a high-traffic restaurant listing API hitting the database 18,000 times per minute. Even after indexing, the query still took 400ms and overloaded the DB. Since the data changed infrequently, we added Redis caching with a 10-minute TTL. This reduced API latency from nearly 2 seconds to under 50ms and dropped DB load by over 80%.”

That shows:  
✔ You understand **when to stop tuning SQL**  
✔ You think in **system design terms**  
✔ You reduce cost **and** improve speed

---

We’ve now covered:

✅ Query optimization  
✅ Index tuning  
✅ Deadlock resolution  
✅ Execution plan debugging  
✅ Caching strategy

---

If you want next, we can do:

🎯 **Mock SQL Interview Round (I ask, you answer, I review)**  
OR  
📊 **Data Analyst style SQL case study questions**

Your pick 👑
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

