---
notion_page_id: 3f5db6aa-17a8-8170-86d2-ed4de8d2ad64
---
🔥 Excellent question. This is where **ports + ALB + security groups** finally make sense.

I’ll go **very practical**, no theory fluff.

---

## 1️⃣ Why “HTTP” in one rule and “Custom TCP” in another?

### Key idea first (important):

> **Security Groups don’t care about apps, they care about PORTS + PROTOCOLS**

---

### 🔹 ALB Security Group → **HTTP (80)**

When you choose:

```
Protocol: HTTP
Port: 80
```

You’re saying:

> “This thing understands HTTP requests on port 80.”

Browsers:

- speak **HTTP/HTTPS**
    
- expect **80 or 443**
    

So:

```
Internet → ALB : 80 (HTTP)
```

That’s why ALB uses **HTTP (80)** or **HTTPS (443)**.

---

### 🔹 App Security Group → **Custom TCP (8080)**

Your backend app:

- does NOT care about “HTTP vs HTTPS” at SG level
    
- it just **listens on a port**
    

Security Group sees:

```
TCP traffic on port 8080
```

So you allow:

```
Protocol: TCP
Port: 8080
Source: ALB SG
```

👉 “Custom TCP” just means **any app-level protocol over TCP** (HTTP included).

---

## 2️⃣ Why 80 on ALB and 8080 on backend?

Because:

- **ALB = public entry point**
    
- **Backend = internal service**
    

Typical pattern:

```
ALB  → listens on 80 / 443
App  → listens on 8080 (or anything)
```

This separation:

- improves security
    
- avoids port conflicts
    
- keeps backend hidden
    

---

## 3️⃣ Important: ALB does NOT care what port your app runs on

ALB has:

- **Listener port** (what users hit)
    
- **Target port** (where ALB forwards traffic)
    

Example:

```
Listener: 80
Target Group: 8080
```

So:

```
User → ALB:80 → EC2:8080
```

---

## 4️⃣ Now your big question: multiple backend ports (8080–8084)

### Scenario:

You have:

- 5 backend services
    
- same EC2 or different EC2s
    
- listening on:
    

```
8080
8081
8082
8083
8084
```

### Option 1 (BEST PRACTICE): One port per service + multiple target groups

You create:

```
Target Group A → port 8080
Target Group B → port 8081
Target Group C → port 8082
...
```

ALB rules:

```
/service1 → TG 8080
/service2 → TG 8081
```

Security Group (App SG):

```
TCP 8080-8084
Source: ALB SG
```

✅ Clean  
✅ Secure  
✅ Scales well

---

### Option 2 (Not great): Open everything wide

```
TCP 8080-8084
Source: 0.0.0.0/0
```

❌ Very bad  
❌ Backend exposed  
❌ Never do this

---

## 5️⃣ Why not use HTTP instead of TCP for backend SG?

You _can_ choose HTTP in SG, but:

- SG doesn’t inspect HTTP headers
    
- it still ends up as TCP underneath
    

So AWS recommends:

> **Use TCP for backend SG rules**

---

## 6️⃣ One picture to lock it in 🧠

```
Internet
   ↓ HTTP 80
[ ALB ]
   ↓ TCP 8080-8084
[ Backend Services ]
```

---

## 7️⃣ One-line takeaway (interview-ready 🎯)

> **ALB speaks HTTP/HTTPS to users, but forwards raw TCP traffic to backend services running on internal ports.**

---

If you want next:

- path-based routing demo
    
- health checks vs security groups
    
- ALB vs NLB port handling
    
- ECS / EKS version of this
    

Just say it 😄