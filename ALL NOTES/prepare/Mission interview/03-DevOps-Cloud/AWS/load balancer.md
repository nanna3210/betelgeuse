---
notion_page_id: 3f5db6aa-17a8-81b5-b1d2-f7fb6b0e0603
---
Sure 👍  
I’ll explain **ALB, NLB, GWLB again**, but this time **visually + simply**, using **Mermaid diagrams** and **real-world mapping**.

---

## 1️⃣ Application Load Balancer (ALB) – _Layer 7 (HTTP/HTTPS)_

👉 **ALB understands web traffic**  
👉 It can read **URL paths, headers, hostnames**

### Mermaid diagram

```mermaid
flowchart TD
    Client[Client / Browser / Mobile App]
    ALB[Application Load Balancer]
    Order[Order Service<br/>Spring Boot]
    Payment[Payment Service<br/>Spring Boot]
    User[User Service<br/>Spring Boot]

    Client -->|HTTP / HTTPS| ALB
    ALB -->|/orders| Order
    ALB -->|/payments| Payment
    ALB -->|/users| User
```

### Key idea

ALB looks **inside the HTTP request**:

```http
GET /orders/123
```

and decides:

```
→ send to Order Service
```

### Use ALB when:

- REST APIs
    
- Spring Boot microservices
    
- Angular + backend
    
- Path-based routing
    
- SSL termination
    

🧠 **Think:** _Smart traffic police_

---

## 2️⃣ Network Load Balancer (NLB) – _Layer 4 (TCP/UDP)_

👉 **NLB does NOT understand HTTP**  
👉 It only sees **IP + Port**

### Mermaid diagram

```mermaid
flowchart TD
    Client[Client]
    NLB[Network Load Balancer]
    DB1[(PostgreSQL)]
    DB2[(PostgreSQL Replica)]

    Client -->|TCP 5432| NLB
    NLB --> DB1
    NLB --> DB2
```

### Key idea

NLB does **not care** about:

- URLs
    
- Headers
    
- JSON
    

It only knows:

```
TCP connection → forward fast
```

### Use NLB when:

- PostgreSQL / MySQL
    
- Kafka
    
- MQTT
    
- Game servers
    
- Need **ultra-low latency**
    
- Need **real client IP**
    

🧠 **Think:** _Dumb but very fast switch_

---

## 3️⃣ Gateway Load Balancer (GWLB) – _Layer 3/4 (Security)_

👉 **GWLB is NOT for apps**  
👉 Used to insert **security appliances**

### Mermaid diagram

```mermaid
flowchart TD
    Internet[Internet]
    GWLB[Gateway Load Balancer]
    Firewall[Firewall / IDS / IPS]
    VPCApps[Private VPC Apps]

    Internet --> GWLB
    GWLB --> Firewall
    Firewall --> VPCApps
```

### Key idea

All traffic is:

```
INSPECTED → ALLOWED → FORWARDED
```

Used by:

- Firewalls
    
- Intrusion Detection
    
- Deep packet inspection
    

### Use GWLB when:

- Enterprise security
    
- Compliance
    
- Central firewall for multiple VPCs
    

🧠 **Think:** _Security checkpoint_

---

## 🔥 One combined diagram (real AWS setup)

```mermaid
flowchart TD
    User[User / Browser]
    ALB[ALB]
    NLB[NLB]
    GWLB[GWLB]
    App[Spring Boot App]
    DB[(PostgreSQL)]
    FW[Firewall]

    User --> ALB
    ALB --> App
    App --> NLB
    NLB --> DB
    User --> GWLB
    GWLB --> FW
    FW --> ALB
```

---

## ⚡ Quick comparison (easy memory)

|Feature|ALB|NLB|GWLB|
|---|---|---|---|
|OSI Layer|7|4|3/4|
|Understands HTTP|✅ Yes|❌ No|❌ No|
|Routing by URL|✅ Yes|❌ No|❌ No|
|Speed|Fast|Fastest|Fast|
|Used by developers|✅ Very common|Sometimes|Rare|
|Main use|Web apps|Databases, Kafka|Security|

---

## 🧠 Final memory trick

- 🌐 **ALB = Brain (smart routing)**
    
- ⚡ **NLB = Muscle (speed)**
    
- 🛡 **GWLB = Guard (security)**
    

---

If you want next, I can:

- 🔹 Draw **ALB + EC2 Auto Scaling**
    
- 🔹 Show **ALB headers inside Spring Boot**
    
- 🔹 Compare **ALB vs API Gateway**
    
- 🔹 Do **hands-on ALB setup steps**
    

Just tell me 👌

Short answer: **NO** ❌  
A Spring Boot app **does NOT “connect to” a Network Load Balancer (NLB)**.

Let me explain this **clearly**, because this is a very important architectural point.

---

## 🔑 Core rule (remember this)

👉 **Load balancers sit IN FRONT of services, not inside them**

Your Spring Boot app:

- **Listens on a port**
    
- **Does not know** whether traffic came directly or via ALB/NLB
    

---

## 1️⃣ Correct architecture (most common)

### Spring Boot behind **ALB**

```mermaid
flowchart TD
    Client[Client / Browser]
    ALB[Application Load Balancer]
    App[Spring Boot App<br/>Port 8080]

    Client --> ALB
    ALB --> App
```

✔ Spring Boot just runs:

```text
server.port=8080
```

✔ ALB forwards traffic to it

---

## 2️⃣ When NLB is used (still NOT inside Spring Boot)

### Example: Database access

```mermaid
flowchart TD
    App[Spring Boot App]
    NLB[Network Load Balancer]
    DB[(PostgreSQL)]

    App -->|JDBC| NLB
    NLB --> DB
```

Here:

- Spring Boot **connects to a DB**
    
- DB happens to be **behind an NLB**
    
- App thinks it’s just a hostname
    

Example JDBC URL:

```text
jdbc:postgresql://db-nlb.amazonaws.com:5432/appdb
```

👉 App **does not know it’s an NLB**  
👉 It just sees a **network endpoint**

---

## 3️⃣ Why you NEVER “connect Spring Boot to ALB/NLB”

Because:

- Load balancers are **entry points**
    
- Apps should not depend on traffic routing logic
    
- Keeps architecture **scalable & replaceable**
    

❌ Wrong thinking:

```
Spring Boot → ALB → Client
```

✅ Correct thinking:

```
Client → ALB → Spring Boot
```

---

## 4️⃣ Real-world AWS patterns (very important)

### Pattern A – Web app (90% cases)

```text
Client → ALB → Spring Boot (EC2 / ECS / EKS)
```

### Pattern B – Microservice → Database

```text
Spring Boot → RDS (or via NLB / RDS Proxy)
```

### Pattern C – Kafka / TCP services

```text
Spring Boot → NLB → Kafka
```

---

## 5️⃣ How Spring Boot “sees” load balancers

Spring Boot only sees:

```text
hostname + port
```

It does NOT see:

- Path rules
    
- Target groups
    
- Health checks
    

Those are **AWS-side concerns**

---

## 6️⃣ Headers difference (ALB vs NLB)

### ALB adds headers:

```http
X-Forwarded-For
X-Forwarded-Proto
X-Forwarded-Port
```

Spring Boot can read them:

```yaml
server:
  forward-headers-strategy: framework
```

### NLB does NOT add HTTP headers

Because it’s **Layer 4**

---

## 7️⃣ Simple rule to remember forever 🧠

> **Apps connect to services**  
> **Clients connect to load balancers**

---

## 🎯 For YOU (Spring Boot developer)

Use:

- **ALB** → expose your Spring Boot APIs
    
- **NLB** → only if your app needs raw TCP services (DB, Kafka)
    
- **Never hardcode ALB/NLB logic in app code**
    

---

If you want next, I can:

- 🔹 Show **Spring Boot behind ALB headers**
    
- 🔹 Draw **Auto Scaling + ALB**
    
- 🔹 Explain **RDS Proxy vs NLB**
    
- 🔹 Do **hands-on ALB setup**
    

Just say the word 👍