---
notion_page_id: 3f5db6aa-17a8-8117-b69f-f061e097ba82
---
Perfect — this is a **classic path-based routing architecture with ALB**.  
I’ll give you **exactly the diagram you need**, then a short explanation so it sticks.

---

### ✅ Architecture: ALB + Path-based routing + multiple instances per backend

```mermaid
flowchart LR
    User[User / Client] -->|HTTP / HTTPS| ALB[Application Load Balancer]

    ALB -->|/customers| TG1[Target Group<br/>customer-service<br/>Port 8080]
    ALB -->|/movies| TG2[Target Group<br/>movie-service<br/>Port 8090]

    TG1 --> C1[customer-service<br/>Instance 1]
    TG1 --> C2[customer-service<br/>Instance 2]
    TG1 --> C3[customer-service<br/>Instance 3]

    TG2 --> M1[movie-service<br/>Instance 1]
    TG2 --> M2[movie-service<br/>Instance 2]
```

---

## How this works (noob + real-world)

### 1️⃣ All traffic hits the ALB

```
https://myapp.com/customers
https://myapp.com/movies
```

ALB is the **single entry point** 🌍

---

### 2️⃣ ALB checks the PATH

ALB listener rules say:

- `/customers` → **customer-service target group**
    
- `/movies` → **movie-service target group**
    

This is called **path-based routing**.

---

### 3️⃣ Target groups fan out to instances

Each target group:

- has **multiple instances**
    
- all instances run the **same service**
    
- ALB load-balances only to **healthy ones**
    

Example:

```
customer-service → 3 instances
movie-service → 2 instances
```

---

## Why this is a GOOD architecture ✅

- One public endpoint
    
- Services are isolated
    
- Each service scales independently
    
- Clean security (backend only accepts ALB traffic)
    
- Very common in microservices
    

---

## Security group logic (quick but important)

- **ALB SG**
    
    - Allow HTTP/HTTPS from internet
        
- **App SG**
    
    - Allow TCP 8080 (customer)
        
    - Allow TCP 8090 (movie)
        
    - Source = ALB SG
        

---

## One-line takeaway (interview ready 🎯)

> **The ALB receives all traffic and uses path-based routing to forward requests to the correct target group, which load-balances across multiple instances of each backend service.**

If you want next:

- listener rules screenshot-style explanation
    
- autoscaling per service
    
- how this looks in ECS / EKS
    
- what happens when one instance dies
    

Just say 😄