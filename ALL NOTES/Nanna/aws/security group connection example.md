---
notion_page_id: 3f5db6aa-17a8-8174-b0d6-dd7c53e8dd10
---
Ahhh okay — this is a **classic AWS interview / on-the-job task**, and it’s confusing until you see the traffic flow.  
Let’s explain it **from the ALB security group point of view**, super clear, no jargon overload.

---

## First: who is who (very important)

You have **two security groups**:

### 1️⃣ **ALB Security Group**

Attached to:

> **Application Load Balancer**

This controls:

> “Who can talk TO the load balancer”

---

### 2️⃣ **Application (EC2) Security Group**

Attached to:

> **Your backend app servers (EC2 / ECS / EKS)**

This controls:

> “Who can talk TO my app”

---

## The rules you mentioned (translated to English)

### 🔹 Rule 1 (on ALB SG)

```
Inbound:
HTTP (80)
Source: Anywhere (0.0.0.0/0)
```

Means:

> “Anyone on the internet is allowed to send HTTP requests to the ALB.”

This is normal — the ALB is **public-facing** 🌍

---

### 🔹 Rule 2 (on Application SG)

```
Inbound:
Custom TCP (8080)
Source: ALB Security Group
```

Means:

> “ONLY traffic coming from the ALB is allowed to reach my app on port 8080.”

This is **very important for security** 🔒

---

## Why this setup exists (this is the WHY)

### What people _should NOT_ do 🚫

```
App SG:
8080 from 0.0.0.0/0
```

This would mean:

> “Anyone on the internet can hit my backend directly.”

❌ Very bad.

---

## Correct traffic flow (step by step)

### 1️⃣ User opens website

```
Browser → ALB (port 80)
```

Allowed because:

- ALB SG allows HTTP from anywhere
    

---

### 2️⃣ ALB forwards request

```
ALB → EC2 (port 8080)
```

Allowed because:

- App SG allows port 8080
    
- Source = ALB SG
    

---

### 3️⃣ Direct access is blocked

```
Internet → EC2:8080 ❌ BLOCKED
```

Because:

- App SG does NOT allow internet
    
- Only ALB SG is trusted
    

---

## Visual diagram (burn this in 🔥)

```
Internet
   ↓ 80
[ ALB ]
   ↓ 8080
[ App / EC2 ]
```

Security Groups enforce this path.

---

## Why “source = ALB security group” is powerful

Security groups are **stateful** and **identity-based**.

It means:

> “I don’t care about IPs.  
> I trust anything that belongs to THIS ALB.”

Even if:

- ALB IP changes
    
- scales up/down
    
- uses multiple IPs
    

Your app stays safe.

---

## Why port 8080?

Totally your app choice:

- 8080 = common backend port
    
- 80/443 = ALB
    
- separation = clean architecture
    

---

## One-line takeaway (this is interview gold ✨)

> **The ALB is public, the application is private, and security groups enforce that only the ALB can talk to the app.**

---

If you want next:

- outbound rules explained
    
- how health checks work with SGs
    
- difference between SG and NACL
    
- HTTPS (443) version of this setup
    

Just say it 😄