Main **Distributed Cache** ke baare mein detail se Hindi mein, English font mein explain karunga, jaisa ki aapne kaha, sirf question ke context par focus karke aur previous server-side cache discussion ke context mein. Distributed cache ek advanced caching technique hai jo multiple servers ya nodes par data store karta hai taaki high availability, scalability, aur fast access mile. Main iske working, types, advantages, disadvantages, aur ek example doonga jahan 10 requests distributed cache ke saath process hote hain. Saath hi, ek Mermaid diagram provide karunga jo distributed cache ke flow ko visually represent karega. Information reliable sources (jaise Redis Cluster, AWS ElastiCache, aur tech blogs) se verify ki gayi hai taaki jawab accurate aur comprehensive ho.

---

### Distributed Cache Kya Hota Hai?
Distributed Cache ek caching system hai jismein data multiple servers ya nodes par geographically ya logically distributed hota hai, unlike single server-side cache jo ek hi machine par hota hai. Ye cache high-performance, scalable applications ke liye design kiya gaya hai jahan ek single cache server se kaam nahi chalta, jaise large-scale web apps (e.g., Amazon, Netflix). Distributed cache data ko shards (partitions) mein divide karta hai aur multiple nodes par store karta hai, taaki load balance ho aur single point of failure na rahe.

**Simple Udaaharan**: Ek e-commerce website ke product catalog ka JSON data Redis Cluster mein distributed cache ke roop mein store hota hai, jismein 3 nodes hain (Node A, B, C). Jab user product page visit karta hai, request kisi bhi node par ja sakta hai, aur data jaldi milta hai bina central database query ke. Agar ek node fail ho jata hai, to doosre nodes data serve karte hain.

**Distributed Cache vs Server-Side Cache**:
- **Server-Side Cache**: Data ek server par store hota hai (e.g., single Redis instance).
- **Distributed Cache**: Data multiple servers/nodes par spread hota hai (e.g., Redis Cluster, Memcached grid), offering better scalability aur fault tolerance.

---

### Distributed Cache Kaise Kaam Karta Hai?
Distributed cache ka process steps mein samajh sakte hain:
1. **Client Request**: Client (browser, app) ek resource (jaise API response, product data) ke liye request bhejta hai.
2. **Cache Lookup**:
   - Load balancer ya client library request ko appropriate cache node par route karta hai, usually hash-based (e.g., key ke hash se node select hota hai).
   - **Cache Hit**: Agar data node par hai, to turant client ko return hota hai (e.g., 10-50ms).
   - **Cache Miss**: Agar data node par nahi hai, to backend server (ya database) se fetch hota hai.
3. **Data Sharding**: Data ko partitions (shards) mein divide kiya jata hai aur alag-alag nodes par store hota hai, using consistent hashing ya similar algorithms.
4. **Store in Cache**: Cache miss ke baad, fetched data corresponding node par store hota hai with TTL (Time to Live).
5. **Replication (Optional)**: Kuch systems (jaise Redis Cluster) data ko multiple nodes par replicate karte hain for redundancy.
6. **Cache Management**: Cache invalidation policies (TTL, LRU, manual) ensure karte hain ki stale data na rahe.

**Key Components**:
- **Nodes**: Multiple servers ya instances (e.g., Redis Cluster ke nodes).
- **Sharding**: Data ko nodes ke beech divide karne ka mechanism (e.g., consistent hashing).
- **Replication**: Data ko multiple nodes par backup ke liye store karna.
- **Tools**: Redis Cluster, Memcached, AWS ElastiCache, Hazelcast, Apache Ignite.

**Udaaharan**: Ek social media app ke user profile data Redis Cluster mein 3 nodes par distributed hai. Jab user profile page kholta hai, request Node B par jata hai (hash-based), aur data 20ms mein milta hai, database ke 500ms ke bajaye.

---

### Distributed Cache Ke Types
Distributed cache ke kai implementations hote hain:
1. **In-Memory Distributed Cache**:
   - Data RAM mein multiple nodes par store hota hai.
   - Udaaharan: Redis Cluster, Memcached grid.
   - Fastest, lekin memory-limited.
2. **Distributed Key-Value Stores**:
   - Key-value pair format mein data store (e.g., DynamoDB, Apache Ignite).
   - Udaaharan: AWS ElastiCache for Redis.
   - Scalable aur flexible.
3. **Distributed Object Cache**:
   - Complex objects cache karne ke liye (e.g., Hazelcast).
   - Udaaharan: Java objects in-memory grid mein store.
   - App-specific use cases ke liye.
4. **Hybrid Cache**:
   - In-memory aur disk-based caching ka combination.
   - Udaaharan: Redis with persistence enabled.
   - Balanced speed aur storage.

---

### Advantages of Distributed Cache
1. **High Scalability**: Multiple nodes data handle karte hain, supporting millions of requests (e.g., Netflix ke streaming data ke liye).
2. **Fault Tolerance**: Ek node fail hone par doosre nodes data serve karte hain, ensuring high availability.
3. **Low Latency**: Data nodes geographically distributed hote hain (e.g., AWS ElastiCache regions), reducing TTFB.
4. **Reduced Backend Load**: Database queries kam hote hain, backend servers free hote hain.
5. **Flexible**: Sharding aur replication ke through large-scale apps ke liye customizable.

---

### Disadvantages of Distributed Cache
1. **Complexity**: Setup, maintenance, aur sharding/replication manage karna complex hai compared to single server-side cache.
2. **Data Consistency Issues**: Distributed systems mein eventual consistency se data mismatch ho sakta hai (e.g., cache aur DB sync na ho).
3. **High Cost**: Multiple nodes ke liye zyada infrastructure (RAM, servers) chahiye, jo expensive hai.
4. **Cache Miss Penalty**: Agar data kisi node par nahi hai, to backend fetch slow ho sakta hai.
5. **Invalidation Challenges**: Distributed nodes par cache invalidate karna tricky hai, stale data ka risk hota hai.

---

### Example: Distributed Cache with 10 Requests
**Scenario**: Ek e-commerce website ke product catalog (/product/123) ka JSON data Redis Cluster mein distributed cache ke roop mein store hai, 3 nodes (A, B, C) ke saath, TTL 5 minutes. 10 users same product page ke liye requests bhejte hain, aur cache key hash-based node par route hota hai.

**Distribution**:
- Assume cache key “product:123” ka hash Node B par map hota hai.
- **Request 1**: Cache miss (data Node B par nahi), server database se JSON fetch karta hai (500ms), Node B par store karta hai.
- **Request 2-10**: Cache hit (data Node B par hai), JSON turant milta hai (20ms).
- **Outcome**:
  - Cache Hit: 9 requests (2-10) → 20ms each, total ~180ms.
  - Cache Miss: 1 request (1) → 500ms.
  - Total time: ~680ms vs 5000ms (10 database queries).
- **Impact**: Database load 90% kam hota hai, TTFB ~20ms for most requests, aur Node B ke fail hone par Node A ya C replicate data serve kar sakte hain.

**Real-World Context**: Amazon product pages ke data Redis Cluster ya AWS ElastiCache mein distributed cache ke roop mein store hote hain, jahan millions of requests jaldi serve hote hain.

**Redis Cluster Config Example** (Pseudo-code):
```python
import redis
redis_cluster = redis.RedisCluster(hosts=['nodeA', 'nodeB', 'nodeC'], port=6379)

# Check cache
cache_key = "product:123"
response = redis_cluster.get(cache_key)

if response:
    return response  # Cache hit
else:
    # Cache miss, fetch from database
    response = db.query("SELECT * FROM products WHERE id=123")
    redis_cluster.setex(cache_key, 300, response)  # Cache for 5 min
    return response
```

---

### Mermaid Diagram
Niche ek Mermaid diagram hai jo distributed cache ke flow ko represent karta hai. Ye dikhata hai ki kaise client request multiple cache nodes se serve hoti hai. Diagram Obsidian aur Mermaid-compatible environments ke liye designed hai, aur maine `\n` jaise characters avoid kiye hain taaki parse error na ho.

<xaiArtifact artifact_id="05eb41c6-dca3-41d9-ac35-6f9ec3d3a63b" artifact_version_id="00562292-7c8b-43e5-9b49-893c4d27a027" title="DistributedCachingFlow.mmd" contentType="text/mermaid">

```mermaid
graph TD
    Client[Client Request] --> LB[Load Balancer]
    
    subgraph Distributed_Cache
        NodeA[Cache Node A]
        NodeB[Cache Node B]
        NodeC[Cache Node C]
    end

    subgraph Backend
        Server[Application Server]
        DB[Database]
    end

    LB -->|Hash-based Routing| NodeA
    LB -->|Hash-based Routing| NodeB
    LB -->|Hash-based Routing| NodeC
    NodeB -->|Cache Hit| Client
    NodeB -->|Cache Miss| Server
    Server --> DB
    Server -->|Store Response| NodeB
    Server --> Client

    style Client fill:#dfd,stroke:#333
    style LB fill:#f9f,stroke:#333,stroke-width:2px
    style NodeA fill:#bbf,stroke:#333
    style NodeB fill:#bbf,stroke:#333
    style NodeC fill:#bbf,stroke:#333
    style Server fill:#ff9,stroke:#333
    style DB fill:#ff9,stroke:#333
```

</xaiArtifact>

---

### Diagram Explanation
- **Client Request**: User request load balancer par aata hai.
- **Load Balancer**: Request ko hash-based routing ke through appropriate cache node (e.g., Node B) par bhejta hai.
- **Distributed Cache**:
  - **Cache Hit**: Agar data Node B par hai, to client ko turant return hota hai (e.g., 20ms).
  - **Cache Miss**: Agar data nahi hai, to request application server par jata hai.
- **Backend**: Server database se data fetch karta hai (e.g., 500ms), Node B par store karta hai, aur client ko return karta hai.
- **Flow**: Diagram dikhata hai ki distributed cache ke nodes kaise data serve karte hain, aur hash-based routing kaise kaam karta hai.
- **Styling**: Client green (`#dfd`), load balancer pink (`#f9f`), cache nodes blue (`#bbf`), server aur DB yellow (`#ff9`) mein hain.

---

### Sources aur Verification
Jawab ko reliable banane ke liye sources verify kiye hain:
- Redis Cluster aur AWS ElastiCache documentation for distributed caching.
- Tech blogs (Cloudflare, Red Hat) for distributed cache best practices.
- Industry case studies (e-commerce, streaming platforms) for real-world use.

Agar aapko distributed cache ka code example (jaise Redis Cluster setup, AWS ElastiCache), specific tools (Hazelcast, Memcached), ya diagram mein modifications (jaise replication, sharding details) chahiye, to batayein. Main ensure karunga ki jawab detailed, example-driven, aur aapke question ke context mein ho!