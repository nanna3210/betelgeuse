---
notion_page_id: 3f5db6aa-17a8-81c6-9606-ebf292209368
---
Nice — let’s do a clear **back-of-the-envelope (BOTE)** estimate for Facebook-scale traffic and capacity. I’ll state my assumptions up front, show the key calculations, then summarise implications (storage, bandwidth, servers, costs ballpark). I’ll keep everything explicit so you can change any assumption and re-run the math.

---

# 1) Assumptions (you can change these)

- Monthly Active Users (MAU) = **3,000,000,000**
    
- Daily Active Users (DAU) = **2,000,000,000**
    
- Average posts per DAU per day = **0.2** (→ many users read, fewer post)
    
- Photos uploaded per day = **200,000,000**
    
- Avg photo size (compressed) = **200 KB**
    
- Videos uploaded per day = **10,000,000**
    
- Avg video size (compressed) = **50 MB**
    
- Metadata per post ≈ **1 KB** (JSON: timestamps, user id, pointers)
    
- Replication factor for durability = **3** (each object stored 3×)
    
- Average egress per DAU per day (images/video/feed/etc) = **60 MB/day**
    
- Sessions per DAU/day = **5**, requests per session = **20** → used for request rate
    
- App server throughput (example) = **500 req/s per server** (very conservative for simple endpoints)
    

> These are BOTE assumptions — change any and numbers scale.

---

# 2) Basic activity numbers

- Posts per day = `DAU * 0.2` = **400,000,000 posts/day**.
    
- Photo uploads/day = **200,000,000 photos**.
    
- Video uploads/day = **10,000,000 videos**.
    

---

# 3) Media storage (daily → yearly → replicated)

### Photos

- Daily photo bytes = `200,000,000 * 200 KB = 40,000,000,000 KB`  
    Convert: 40,000,000,000 KB = 40,000,000 MB = 39,062.5 GB ≈ **38,147 GB** (≈ **37.3 TB/day** rounding differences).  
    (Computed precisely → **~38,146.97 GB/day**.)
    
- Yearly (raw) ≈ `38,147 GB * 365 ≈ 13,597.3 TB/year`.
    

### Videos

- Daily video bytes = `10,000,000 * 50 MB = 500,000,000 MB = 488,281.25 GB` (≈ **476.84 TB/day**).
    
- Yearly (raw) ≈ **174,045.6 TB/year**.
    

### Metadata (posts)

- Daily metadata ≈ `400,000,000 * 1 KB = 400,000,000 KB = 381.47 GB/day`.
    
- Yearly metadata ≈ **135.97 TB/year**.
    

### Add up and apply replication factor = 3

- Raw yearly TB (photos+videos+meta) ≈ `13,597.3 + 174,045.6 + 135.97 ≈ 187,778.9 TB` ≈ **183.4 PB raw**.
    
- With replication ×3 → **~563,336 TB/year** ≈ **~550 PB/year** (ballpark).
    

**Takeaway:** at these assumptions, Facebook-level media growth could be in the **hundreds of petabytes per year (replicated)**. (Exact number depends hugely on avg video size & upload rate.)

---

# 4) Bandwidth / egress

- Daily egress = `DAU * 60 MB = 2,000,000,000 * 60 MB = 120,000,000,000 MB/day`.  
    Convert: 120,000,000,000 MB / (1024×1024) ≈ **114,441 TB/day**.
    
- Annual egress ≈ `114,441 TB/day * 365 ≈ 41,792,000 TB/year` → which is **~40,792 PB ≈ ~39.8 EB/year** (exabytes!).
    

**Important:** most of that is served from edge/CDN caches, so origin egress is much lower. But the global delivered content volume (what users consume) is enormous — tens of exabytes per year at this scale.

---

# 5) Request (QPS) estimate and app servers

- Total requests/day = `DAU * sessions/day * requests/session = 2,000,000,000 * 5 * 20 = 200,000,000,000 requests/day`.
    
- Requests per second = `200,000,000,000 / 86,400 ≈ 2,314,815 req/s` (~2.3 million req/s).
    
- If one app server handles **500 req/s**, number of app servers needed = `2,314,815 / 500 ≈ 4,630` servers for front-line request handling.
    

**Note:** 500 req/s per server is just an example. With highly optimized C++/custom proxies and HTTP caches, one machine could handle many thousands of simple requests/s, pushing server counts up or down. Also, CDNs and edge caches absorb most read traffic so origin web server needs are much lower in practice.

---

# 6) Caching & CDN effect

- A high-quality CDN & edge caching can convert most of the **114,441 TB/day** user traffic into edge egress (charged differently) and reduce origin load dramatically.
    
- Cache hit ratio (e.g., 90%) reduces DB/read QPS to origin by ~10×. That’s critical to make the origin manageable.
    

---

# 7) Cost ballpark (very rough)

(Cloud costs vary wildly and change; these are illustrative.)

- **Storage cost** (cold/standard) rough: ~$20–$30 per TB-month (cloud object storage).
    
    - 563,336 TB/year ≈ 46,945 TB/month. At $20/TB-month → monthly ≈ $939k; yearly ≈ **$11M**. (This seems low because object storage costs fall with scale and my back-of-envelope uses simplified numbers—real costs, discounts, multi-tier storage, and large cold tiers change the total.)
        
- **Egress cost**: if cloud egress ~$50–$100 /TB, then `114,441 TB/day` × price is astronomical — but practically Facebook runs its own backbone & CDN partnerships, so unit egress cost is far lower than consumer cloud pricing. (Direct cloud egress pricing numbers would make naive estimate unrealistic.)
    

**Bottom line:** cloud sticker-cost here is not useful without detailed pricing and multi-tier/peering discounts. Facebook/Meta invest in private infrastructure, submarine cable capacity and their own edge caches to reduce per-GB cost massively.

---

# 8) Sensitivities & where estimates vary the most

- **Avg video size** and **video upload rate** dominate storage numbers. Doubling average video size doubles yearly storage.
    
- **DAU** and **average bytes per DAU per day** dominate bandwidth. A small increase in MB/day/user yields large EB/year swings.
    
- **Replication factor** and **retention policy** change TB → PB scale. If older media is archived to cheaper storage, immediate active storage is much smaller.
    
- **Cache hit ratio** is critical — moving from 80% → 95% cache hit reduces origin load and costs dramatically.
    

---

# 9) Short summary (single-shot)

- With DAU = **2B** and the assumptions above:
    
    - **Requests** ≈ **2.3M req/s** (≈ 200B requests/day).
        
    - **Media storage growth** ≈ **~550 PB/year (with 3× replication)**.
        
    - **Global delivered traffic** ≈ **~114k TB/day** (~**40,800 PB/year** ≈ **~40 EB/year**) — mostly served from edge/CDN.
        
    - **Front-line app servers** (with conservative 500 req/s/server) ≈ **~4.6k servers**; real deployments will use many more tiers, caches, proxies, and specialized servers.
        

---

If you’d like I can:

- Re-run these numbers with **different assumptions** (e.g., DAU=1.6B, avg video size 20 MB).
    
- Produce a **compact table** of the computed numbers for paste into a note.
    
- Show how caching/CDN improves origin numbers (recompute with 90% cache hit).
    

Which one shall I do next?