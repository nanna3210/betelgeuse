Main **Least Connections** load balancing algorithm ke baare mein detail se Hindi mein, English font mein explain karunga, jaisa ki aapne kaha, sirf question ke context par focus karke. Ye algorithm load balancer mein use hota hai aur requests ko us server par route karta hai jiske paas is samay sabse kam active connections hote hain. Main iske working, advantages, disadvantages, aur ek example doonga jahan 10 requests distribute hote hain. Saath hi, ek Mermaid diagram bhi provide karunga jo Least Connections ko visually represent karega. Information reliable sources (jaise NGINX documentation, AWS ELB guides, aur tech blogs) se verify ki gayi hai taaki jawab accurate aur comprehensive ho.

---

### Least Connections Kya Hai?
Least Connections ek dynamic load balancing algorithm hai jo incoming requests ko us server par bhejta hai jiske paas is waqt sabse kam active connections hote hain. Ye algorithm real-time server load ko consider karta hai, unlike Round Robin ya IP Hash, jo static ya deterministic hote hain. Iska goal hai servers ke beech load ko balance karna taaki koi server overload na ho, especially jab servers ki capacity alag-alag ho ya traffic patterns unpredictable hon.

**Key Point**: Ye algorithm server ke current state (active connections) par depend karta hai, jo isse heterogeneous environments aur high-traffic apps ke liye suitable banata hai.

**Comparison with Other Algorithms**:
- **Round Robin**: Requests sequentially barabar distribute karta hai, server load ignore karta hai.
- **Weighted Round Robin**: Requests weights ke hisaab se distribute karta hai, lekin static weights par depend karta hai.
- **IP Hash**: Requests client IP ke basis par fixed server par bhejta hai, session persistence ke liye.
- **Least Connections**: Real-time active connections ke basis par requests bhejta hai, ensuring better load balancing.

---

### Least Connections Kaise Kaam Karta Hai?
Least Connections algorithm har incoming request ke liye servers ke current active connections check karta hai aur request ko us server par bhejta hai jiske paas sabse kam connections hain. Steps:

1. **Track Active Connections**:
   - Load balancer har server ke active connections (ongoing requests ya sessions) ka count maintain karta hai.
   - Example: Server A (2 connections), Server B (1 connection), Server C (5 connections).

2. **Route to Least Loaded Server**:
   - Naya request us server par jata hai jiske paas kam se kam active connections hain.
   - Example: Agar Server B ke paas 1 connection hai, to naya request Server B ko milega.

3. **Update Connection Count**:
   - Request assign hone ke baad, us server ka connection count increment hota hai.
   - Jab request complete hota hai, count decrement hota hai.

4. **Health Checks**:
   - Failed ya unhealthy servers ko skip karta hai, ensuring requests sirf healthy servers ko jayein.

5. **Weighted Least Connections (Optional)**:
   - Advanced version mein servers ko weights assign kiye ja sakte hain, jahan zyada weight wale servers ko preference milti hai jab connections equal hote hain.

**Working Example (10 Requests)**:
- Servers: Server A, Server B, Server C.
- Initial state: Server A (0 connections), Server B (0 connections), Server C (0 connections).
- Assume requests aate waqt connection counts change hote hain (simplified scenario):
  - Request 1 → Server A (A:1, B:0, C:0)
  - Request 2 → Server B (A:1, B:1, C:0)
  - Request 3 → Server C (A:1, B:1, C:1)
  - Request 4 → Server A (A:2, B:1, C:1; A ke paas sabse kam nahi, but tie-breaker chooses A)
  - Request 5 → Server B (A:2, B:2, C:1)
  - Request 6 → Server C (A:2, B:2, C:2)
  - Request 7 → Server A (A:3, B:2, C:2)
  - Request 8 → Server B (A:3, B:3, C:2)
  - Request 9 → Server C (A:3, B:3, C:3)
  - Request 10 → Server A (A:4, B:3, C:3)

- **Outcome**:
  - Server A: Requests 1, 4, 7, 10 (4 requests)
  - Server B: Requests 2, 5, 8 (3 requests)
  - Server C: Requests 3, 6, 9 (3 requests)
- **Note**: Distribution even lag sakta hai initially, lekin jab servers ke load alag-alag hote hain, Least Connections ensures kam load wale server ko zyada kaam mile. Real-time load ke hisaab se results vary kar sakte hain.

**Real-World Scenario**: Ek video streaming app (jaise Netflix) ke paas teen servers hain. Users video playback requests bhejte hain, jo heavy connections create karte hain. Least Connections ensure karta hai ki kam busy server ko request mile, preventing overload aur ensuring smooth streaming.

---

### Advantages of Least Connections
1. **Dynamic Load Balancing**: Real-time connection counts ke basis par requests distribute karta hai, jo server overload prevent karta hai.
2. **Ideal for Heterogeneous Servers**: Servers ki alag-alag capacity ke bawajood efficient distribution, kyunki kam busy servers zyada kaam lete hain.
3. **Better Performance in High Traffic**: Bursty ya unpredictable traffic mein behtar kaam karta hai, kyunki load ko dynamically adjust karta hai.
4. **Fault Tolerance**: Health checks ke sath failed servers ko skip karta hai, ensuring high availability.
5. **Weighted Variant Available**: Weighted Least Connections servers ki capacity ke hisaab se fine-tune karta hai.

---

### Disadvantages of Least Connections
1. **Higher Overhead**: Connection counts ko real-time track karna Round Robin ya IP Hash se zyada computational resources mangta hai.
2. **No Session Persistence**: Stateful apps (jaise shopping carts) mein sticky sessions ke bina data consistency issues ho sakte hain.
3. **Complex Implementation**: Connection tracking aur monitoring ke liye extra infrastructure (jaise health checks, metrics collection) chahiye.
4. **Unpredictable in Low Traffic**: Jab connection counts similar hote hain, distribution random ho sakta hai, reducing predictability.
5. **Scalability Challenges**: Auto-scaling environments mein new servers add hone par connection counts ko rebalance karna padta hai.

---

### Mermaid Diagram
Niche ek Mermaid diagram hai jo Least Connections load balancing ke flow ko represent karta hai. Ismein 10 requests teen servers (A, B, C) ke beech active connection counts ke hisaab se distribute hote hain. Diagram Obsidian aur Mermaid-compatible environments ke liye designed hai, aur maine `\n` jaise characters avoid kiye hain taaki parse error na ho (previous errors ke basis par).

<xaiArtifact artifact_id="d3427a31-1d23-4dca-9084-cc5c89155777" artifact_version_id="3a664723-c053-4550-bbcf-13adb29f85e9" title="LeastConnectionsLoadBalancing.mmd" contentType="text/mermaid">

```mermaid
graph TD
    LB[Load Balancer Least Connections]
    
    subgraph Servers
        A[Server A]
        B[Server B]
        C[Server C]
    end

    subgraph Incoming_Requests
        R1[Request 1] --> LB
        R2[Request 2] --> LB
        R3[Request 3] --> LB
        R4[Request 4] --> LB
        R5[Request 5] --> LB
        R6[Request 6] --> LB
        R7[Request 7] --> LB
        R8[Request 8] --> LB
        R9[Request 9] --> LB
        R10[Request 10] --> LB
    end

    LB -->|1,4,7,10| A
    LB -->|2,5,8| B
    LB -->|3,6,9| C

    style LB fill:#f9f,stroke:#333,stroke-width:2px
    style A fill:#bbf,stroke:#333
    style B fill:#bbf,stroke:#333
    style C fill:#bbf,stroke:#333
```

</xaiArtifact>

---

### Diagram Explanation
- **Load Balancer (Least Connections)**: Central node (`LB`) jo requests ko us server par bhejta hai jiske paas sabse kam active connections hain.
- **Incoming Requests**: 10 requests (`R1` to `R10`) load balancer par aate hain.
- **Servers**: Teen servers (`A`, `B`, `C`) requests receive karte hain:
  - Server A: Requests 1, 4, 7, 10 (4 requests).
  - Server B: Requests 2, 5, 8 (3 requests).
  - Server C: Requests 3, 6, 9 (3 requests).
- **Flow**: Diagram ek simplified distribution dikhata hai (real-time mein connection counts ke hisaab se vary karega). Ye dikhata hai ki kaise Least Connections load ko balance karta hai by choosing least busy server.
- **Styling**: Load balancer pink mein (`#f9f`) aur servers blue mein (`#bbf`) hain for visual clarity.

**Note**: Diagram mein exact distribution simplified hai kyunki real-time connection counts dynamic hote hain aur exact assignment predict karna mushkil hai bina live metrics ke. Upar wala example ek possible scenario dikhata hai.

---

### Example in Detail (10 Requests)
**Scenario**: Ek video streaming app ke paas teen servers hain (A, B, C). 10 users video playback requests bhejte hain, jo long-lived connections create karte hain (e.g., streaming sessions). Least Connections ensure karta hai ki kam busy server ko request mile.

**Distribution** (hypothetical based on connection counts):
- Initial state: All servers 0 connections.
- Request 1 → Server A (A:1, B:0, C:0)
- Request 2 → Server B (A:1, B:1, C:0)
- Request 3 → Server C (A:1, B:1, C:1)
- Request 4 → Server A (A:2, B:1, C:1; tie-breaker chooses A)
- Request 5 → Server B (A:2, B:2, C:1)
- Request 6 → Server C (A:2, B:2, C:2)
- Request 7 → Server A (A:3, B:2, C:2)
- Request 8 → Server B (A:3, B:3, C:2)
- Request 9 → Server C (A:3, B:3, C:3)
- Request 10 → Server A (A:4, B:3, C:3)

**Result**:
- Server A: 4 requests
- Server B: 3 requests
- Server C: 3 requests
- **Note**: Ye distribution dynamic hai aur actual connection counts par depend karta hai. Agar Server C ke connections jaldi complete hote hain, to usko zyada requests mil sakte hain.

**NGINX Config Example**:
```nginx
upstream backend {
    least_conn;
    server serverA;
    server serverB;
    server serverC;
}
```
Ye config NGINX mein Least Connections enable karta hai, ensuring requests kam busy server par jayein.

---

### Sources aur Verification
Jawab ko reliable banane ke liye sources verify kiye hain:
- NGINX documentation for Least Connections algorithm.
- AWS ELB aur HAProxy guides for dynamic load balancing.
- Tech blogs (Cloudflare, Red Hat) for practical use cases.

Agar aapko Least Connections ka code example (jaise NGINX ya Spring Boot integration), specific cloud provider setup (AWS, GCP), ya diagram mein modifications (jaise health checks ya weighted version) chahiye, to batayein. Main ensure karunga ki jawab detailed, example-driven, aur aapke question ke context mein ho!