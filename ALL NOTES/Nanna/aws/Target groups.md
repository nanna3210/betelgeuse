---
notion_page_id: 3f5db6aa-17a8-81d4-a153-c0183195c93c
---
Perfect timing — **target groups are the missing piece** between ALB and your backend.  
Let’s do this **slow, simple, and AWS-real**.

---

## One-line answer (burn this in 🔥)

> **A target group is a list of backend things the load balancer can send traffic to.**

That’s it.

---

## Who talks to whom (big picture)

```
User → ALB → Target Group → Backend
```

ALB **never talks to EC2 directly**.  
It **only talks to target groups**.

---

## What can be inside a target group?

Targets can be:

- EC2 instances
    
- IP addresses
    
- ECS services
    
- Lambda (special case)
    

So target group = **collection of backends**.

---

## What else does a target group define?

A target group is NOT just a list.

It also defines:

### 🔹 1. Port

Where your app listens:

```
8080
```

---

### 🔹 2. Protocol

Usually:

- HTTP
    
- HTTPS
    
- TCP (for NLB)
    

---

### 🔹 3. Health checks (VERY important)

ALB constantly asks:

```
Hey, are you alive?
```

Example:

```
GET /health
```

If backend fails → ALB stops sending traffic.

---

### 🔹 4. Load balancing rules

ALB spreads traffic across:

- healthy targets only
    
- round-robin style
    

---

## Example (your setup)

You have:

- ALB listening on **80**
    
- Backend apps on **8080–8084**
    

You create:

```
Target Group A → port 8080
Target Group B → port 8081
Target Group C → port 8082
Target Group D → port 8083
Target Group E → port 8084
```

ALB rules:

```
/service1 → TG A
/service2 → TG B
```

---

## Why target groups exist (WHY)

### ❌ Without target groups

ALB would need to:

- know EC2 IPs
    
- know ports
    
- manage health itself
    

That would be messy.

---

### ✅ With target groups

- ALB is clean
    
- Backends scale in/out
    
- Health is automatic
    
- Ports can differ
    

---

## Real-world analogy 🧠

Think of a **call center** 📞

- ALB = receptionist
    
- Target group = department list
    
- Backend = agents
    

Receptionist sends calls only to:

- correct department
    
- agents who are present
    

---

## One mistake beginners make 🚫

Opening backend SG like:

```
8080 from anywhere
```

Correct way:

```
8080 from ALB security group
```

Target group + SG enforce this.

---

## One-line takeaway (interview gold ✨)

> **Target groups tell the load balancer _where_ and _how_ to send traffic, and _who is healthy_.**

---

If you want next:

- health check failures explained
    
- ALB listener rules deep dive
    
- target group vs autoscaling group
    
- NLB vs ALB target groups
    

Say the word 😄
Here you go — **clean Mermaid diagram showing ALB + Target Groups + Backends** 👇

```mermaid
flowchart LR
    User[User / Browser] -->|HTTP :80| ALB[Application Load Balancer]

    ALB -->|Listener Rule /service1| TG1[Target Group :8080]
    ALB -->|Listener Rule /service2| TG2[Target Group :8081]
    ALB -->|Listener Rule /service3| TG3[Target Group :8082]

    TG1 --> App1[Backend App 1<br/>EC2 :8080]
    TG2 --> App2[Backend App 2<br/>EC2 :8081]
    TG3 --> App3[Backend App 3<br/>EC2 :8082]
```

### How to read this (super important)

- **ALB** only forwards traffic to **target groups**
    
- **Target groups** decide:
    
    - which port
        
    - which backend
        
    - health checks
        
- **Backends are never exposed directly**
    

### Mental model

```
User → ALB → Target Group → Healthy Backend
```

If you want, I can:

- add **security groups** to this diagram
    
- show **public vs private subnets**
    
- show **health check flow**
    
- show **autoscaling with target groups**
    

Just say 😄
Got it 👍 — here’s the **correct AWS-style picture**:  
**ONE target group with multiple backend instances**.

```mermaid
flowchart LR
    User[User / Browser] -->|HTTP :80| ALB[Application Load Balancer]

    ALB --> TG[TARGET GROUP<br/>Protocol: HTTP<br/>Port: 8080<br/>Health Check: /health]

    TG --> App1[EC2 Instance 1<br/>App :8080]
    TG --> App2[EC2 Instance 2<br/>App :8080]
    TG --> App3[EC2 Instance 3<br/>App :8080]
    TG --> App4[EC2 Instance 4<br/>App :8080]
```

### How this works (noob-clear)

- **Users** hit the **ALB on port 80**
    
- **ALB** forwards requests to **ONE target group**
    
- **Target group** contains **multiple EC2 instances**
    
- ALB load-balances across **healthy instances only**
    

### Important things to notice 🔍

- All backend instances listen on **the same port (8080)**
    
- Target group performs **health checks**
    
- Instances can scale up/down without ALB changes
    

### Why this is the normal design

- Simple
    
- Scales easily (Auto Scaling Groups)
    
- Clean security rules
    
- Best AWS practice
    

### One-line takeaway 🔥

> **A target group is a pool of identical backends, and the ALB spreads traffic across them.**

If you want next:

- autoscaling + target groups
    
- what happens when one instance fails
    
- health check tuning
    
- ECS/EKS version of this diagram
    

Just say 😄