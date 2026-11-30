Main **IP Hash** load balancing algorithm ke baare mein detail se Hindi mein, English font mein explain karunga, jaisa ki aapne kaha, sirf question ke context par focus karke. Ye algorithm load balancer mein use hota hai aur client ke IP address ke basis par requests ko specific servers par route karta hai. Main iske working, advantages, disadvantages, aur ek example doonga jahan 10 requests distribute hote hain. Saath hi, ek Mermaid diagram bhi provide karunga jo IP Hash ko visually represent karega. Information reliable sources (jaise NGINX documentation, tech blogs, aur industry practices) se verify ki gayi hai taaki jawab accurate aur comprehensive ho.

---

### IP Hash Kya Hai?
IP Hash ek load balancing algorithm hai jo client ke IP address ka hash (ek unique numerical value) generate karta hai aur uske basis par request ko ek specific server par route karta hai. Ismein har client ka IP address hamesha usi server par map hota hai, jab tak server list ya configuration change na ho. Ye **session persistence** ya **sticky sessions** ke liye ideal hai, jahan ek user ke saare requests ko same server par bheja jata hai taaki state (jaise session data) maintain rahe.

**Key Point**: IP Hash deterministic hai, yani ek IP address hamesha ek hi server par jata hai unless server unavailable ho ya configuration badle.

**Comparison with Round Robin/Weighted Round Robin**:
- **Round Robin**: Requests sequentially servers ke beech barabar distribute hote hain.
- **Weighted Round Robin**: Requests weights ke hisaab se distribute hote hain.
- **IP Hash**: Requests IP-based hash ke hisaab se fixed server par jate hain, ensuring consistency for same client.

---

### IP Hash Kaise Kaam Karta Hai?
IP Hash algorithm client ke IP address ka use karke ek hash value calculate karta hai aur usko server list ke index se map karta hai. Steps:

1. **IP Hash Generation**:
   - Client ka IP address (e.g., 192.168.1.10) liya jata hai.
   - Ek hash function (jaise MD5 ya CRC32) se IP ka unique hash value banaya jata hai.
   - Hash value ko server list ke size se modulo (%) operation karke ek index milta hai (e.g., hash % 3 for 3 servers).

2. **Server Mapping**:
   - Modulo ke result ke hisaab se request us server par bheja jata hai.
   - Example: Agar hash % 3 = 0, to Server A; agar 1, to Server B; agar 2, to Server C.

3. **Consistency**:
   - Same IP address ka hash hamesha same index deta hai, ensuring client ke requests same server par jate hain.
   - Agar server down hai, to load balancer health checks ke through request doosre server par redirect kar sakta hai (fallback mechanism).

4. **Health Checks**:
   - Modern load balancers (jaise NGINX, AWS ELB) failed servers ko skip karte hain aur hash ko reassign karte hain.

**Working Example (10 Requests)**:
- Servers: Server A, Server B, Server C (3 servers).
- Clients: 5 users ke IP addresses (IP1, IP2, IP3, IP4, IP5), har ek 2 requests bhejta hai (total 10 requests).
- Assume hash function IP addresses ko servers par map karti hai:
  - IP1 (192.168.1.10) → hash % 3 = 0 → Server A
  - IP2 (192.168.1.20) → hash % 3 = 1 → Server B
  - IP3 (192.168.1.30) → hash % 3 = 2 → Server C
  - IP4 (192.168.1.40) → hash % 3 = 0 → Server A
  - IP5 (192.168.1.50) → hash % 3 = 1 → Server B

- **Distribution**:
  - Request 1 (IP1) → Server A
  - Request 2 (IP1) → Server A (same IP, same server)
  - Request 3 (IP2) → Server B
  - Request 4 (IP2) → Server B
  - Request 5 (IP3) → Server C
  - Request 6 (IP3) → Server C
  - Request 7 (IP4) → Server A
  - Request 8 (IP4) → Server A
  - Request 9 (IP5) → Server B
  - Request 10 (IP5) → Server B

- **Outcome**:
  - Server A: Requests 1, 2, 7, 8 (4 requests from IP1, IP4)
  - Server B: Requests 3, 4, 9, 10 (4 requests from IP2, IP5)
  - Server C: Requests 5, 6 (2 requests from IP3)
- **Note**: Distribution even nahi hoti kyunki ye IP-based hai, na ki request count-based. Agar zyada IPs ek server par map hote hain, to load imbalance ho sakta hai.

**Real-World Scenario**: Ek e-commerce app mein user ka shopping cart session data ek specific server par store hota hai. IP Hash ensure karta hai ki user ke saare requests (cart view, add item, checkout) usi server par jayein taaki session data maintain rahe.

---

### Advantages of IP Hash
1. **Session Persistence**: Same client ke requests hamesha same server par jate hain, jo stateful apps (jaise login sessions, shopping carts) ke liye ideal hai.
2. **Simple Implementation**: Hash function simple hoti hai, aur load balancer ko server load track karne ki zarurat nahi.
3. **Predictable Mapping**: Ek IP ka server fixed hota hai, jo debugging aur testing mein help karta hai.
4. **Low Overhead**: Server metrics (CPU, memory) monitor karne ki zarurat nahi, bas IP hash calculate karo.
5. **Fault Tolerance with Health Checks**: Failed servers ko skip karta hai jab health checks integrate hote hain.

---

### Disadvantages of IP Hash
1. **Uneven Load Distribution**: Agar zyada IPs ek hi server par map hote hain, to load imbalance ho sakta hai. Example: Agar 70% IPs Server A par map hote hain, to wo overloaded ho sakta hai.
2. **No Load Awareness**: Server ke current load ya capacity ko consider nahi karta, jo performance issues cause kar sakta hai.
3. **IP Dependency**: Agar client ka IP change hota hai (e.g., mobile networks, VPNs), to session continuity toot sakti hai.
4. **Scaling Issues**: Server add ya remove hone par hash function ke output change ho sakte hain, jo existing mappings ko disrupt karta hai (cache invalidation ya session loss).
5. **Not Ideal for Stateless Apps**: Agar app stateless hai (e.g., REST APIs), to IP Hash ka session persistence ka fayda waste hota hai.

---

### Mermaid Diagram
Niche ek Mermaid diagram hai jo IP Hash load balancing ke flow ko represent karta hai. Ismein 10 requests (5 IPs se, har ek 2 requests) teen servers (A, B, C) ke beech IP-based hash ke hisaab se distribute hote hain. Diagram Obsidian aur Mermaid-compatible environments ke liye designed hai, aur maine `\n` jaise characters avoid kiye hain taaki parse error na ho (previous errors ke basis par).

<xaiArtifact artifact_id="7e812cff-3c42-43de-9573-1cc7026f2382" artifact_version_id="fa15b41e-c2e2-4146-b203-a5ae478aa543" title="IPHashLoadBalancing.mmd" contentType="text/mermaid">

```mermaid
graph TD
    LB[Load Balancer IP Hash]
    
    subgraph Clients
        C1[Client IP1 192.168.1.10]
        C2[Client IP2 192.168.1.20]
        C3[Client IP3 192.168.1.30]
        C4[Client IP4 192.168.1.40]
        C5[Client IP5 192.168.1.50]
    end

    subgraph Servers
        A[Server A]
        B[Server B]
        C[Server C]
    end

    C1 -->|Request 1,2| LB
    C2 -->|Request 3,4| LB
    C3 -->|Request 5,6| LB
    C4 -->|Request 7,8| LB
    C5 -->|Request 9,10| LB

    LB -->|IP1,IP4 Hash to A| A
    LB -->|IP2,IP5 Hash to B| B
    LB -->|IP3 Hash to C| C

    style LB fill:#f9f,stroke:#333,stroke-width:2px
    style A fill:#bbf,stroke:#333
    style B fill:#bbf,stroke:#333
    style C fill:#bbf,stroke:#333
    style C1 fill:#dfd,stroke:#333
    style C2 fill:#dfd,stroke:#333
    style C3 fill:#dfd,stroke:#333
    style C4 fill:#dfd,stroke:#333
    style C5 fill:#dfd,stroke:#333
```

</xaiArtifact>

---

### Diagram Explanation
- **Load Balancer (IP Hash)**: Central node (`LB`) jo client IPs ke hash ke basis par requests distribute karta hai.
- **Clients**: 5 clients (`C1` to `C5`) ke IP addresses (192.168.1.10 to 192.168.1.50), har ek 2 requests bhejta hai (total 10 requests).
- **Servers**: Teen servers (`A`, `B`, `C`) requests receive karte hain:
  - Server A: Requests 1, 2 (from IP1), 7, 8 (from IP4) → 4 requests.
  - Server B: Requests 3, 4 (from IP2), 9, 10 (from IP5) → 4 requests.
  - Server C: Requests 5, 6 (from IP3) → 2 requests.
- **Flow**: Diagram dikhata hai ki kaise same IP ke requests same server par jate hain, ensuring session persistence. Hash function ke basis par IPs servers par map hote hain.
- **Styling**: Load balancer pink mein (`#f9f`), servers blue mein (`#bbf`), aur clients light green mein (`#dfd`) hain for visual clarity.

---

### Example in Detail (10 Requests)
**Scenario**: Ek e-commerce website ke paas teen servers hain (A, B, C) aur 5 users (IP1 to IP5) checkout requests bhejte hain, har user 2 requests (e.g., view cart, submit order). IP Hash ensure karta hai ki har user ke requests same server par jayein taaki cart data maintain rahe.

**Distribution**:
- IP1 (192.168.1.10) → Hash → Server A: Requests 1, 2 (view cart, submit).
- IP2 (192.168.1.20) → Hash → Server B: Requests 3, 4.
- IP3 (192.168.1.30) → Hash → Server C: Requests 5, 6.
- IP4 (192.168.1.40) → Hash → Server A: Requests 7, 8.
- IP5 (192.168.1.50) → Hash → Server B: Requests 9, 10.

**Result**: 
- Server A: 4 requests (IP1, IP4).
- Server B: 4 requests (IP2, IP5).
- Server C: 2 requests (IP3).
- **Note**: Load uneven hai kyunki distribution IP hash par depend karta hai, na ki request count par.

**NGINX Config Example**:
```nginx
upstream backend {
    ip_hash;
    server serverA;
    server serverB;
    server serverC;
}
```
Ye config NGINX mein IP Hash enable karta hai, ensuring same IP ke requests same server par jayein.

---

### Sources aur Verification
Jawab ko reliable banane ke liye sources verify kiye hain:
- NGINX documentation for IP Hash algorithm.
- AWS ELB aur HAProxy guides for load balancing techniques.
- Tech blogs (Cloudflare, Red Hat) for practical use cases.

Agar aapko IP Hash ka code example (jaise NGINX ya Spring Boot integration), specific cloud provider setup (AWS, GCP), ya diagram mein modifications (jaise health checks ya failover) chahiye, to batayein. Main ensure karunga ki jawab detailed, example-driven, aur aapke question ke context mein ho!