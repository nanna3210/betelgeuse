---
notion_page_id: 3f5db6aa-17a8-81f5-8c8d-f594ab9f8911
---
Great question — this one trips up even experienced AWS folks because **both use the words “target group” but they solve different problems**.

I’ll explain it **from zero**, then give you a **clear comparison table**, then a **when to use which** answer.

---

## First: zoom out (big picture)

### Application Load Balancer (ALB)

- Old-school, classic load balancing
    
- You manage:
    
    - VPC
        
    - subnets
        
    - security groups
        
    - listeners
        
    - target groups
        

### VPC Lattice

- Newer, **managed service networking**
    
- Built for **microservices**
    
- You do **NOT** manage:
    
    - load balancers
        
    - listeners
        
    - routing infra
        
- AWS handles it for you
    

So the target groups belong to **two different worlds**.

---

## 1️⃣ ALB Target Group (what you already know)

### What it is

An **ALB target group** is:

> A list of backend targets (EC2, ECS, IPs) that an ALB sends traffic to.

### Key traits

- Tightly coupled to **one ALB**
    
- You must configure:
    
    - listener rules
        
    - ports
        
    - health checks
        
- Traffic usually comes from:
    
    - internet
        
    - another VPC
        
    - on-prem (via ALB)
        

### Typical use

```
Internet → ALB → Target Group → EC2/ECS
```

---

## 2️⃣ VPC Lattice Target Group (very different idea)

### What it is

A **VPC Lattice target group** is:

> A backend service that can be discovered and accessed by other services **inside AWS**, without a load balancer.

Think:

> “Service-to-service networking as a managed service.”

---

### Key traits

- **NOT tied to an ALB**
    
- No listeners, no ports exposed publicly
    
- Uses **service names**, not URLs
    
- Built-in:
    
    - service discovery
        
    - auth (IAM)
        
    - retries
        
    - observability
        

Traffic looks like:

```
customer-service → movie-service
```

No ALB involved.

---

## 3️⃣ Core difference (plain English)

|ALB Target Group|VPC Lattice Target Group|
|---|---|
|Internet-facing|Internal service-to-service|
|Needs ALB|No load balancer to manage|
|Path/host routing|Service name routing|
|You manage infra|AWS manages infra|
|Per-ALB scope|Shared across VPCs|
|Great for users|Great for microservices|

---

## 4️⃣ Traffic flow comparison (this makes it click)

### ALB target group flow

```
User
 ↓
Application Load Balancer
 ↓
Target Group
 ↓
Backend instances
```

---

### VPC Lattice target group flow

```
Service A
 ↓
VPC Lattice
 ↓
Target Group
 ↓
Service B instances
```

No internet. No public endpoint.

---

## 5️⃣ Your earlier example (customer-service & movie-service)

### With ALB only

- ALB routes:
    
    - `/customers` → customer TG
        
    - `/movies` → movie TG
        
- Services talk **through HTTP calls + ALB**
    

---

### With VPC Lattice

- ALB handles **external traffic**
    
- **Internal calls use Lattice**
    

Example:

```
Internet → ALB → customer-service
customer-service → (VPC Lattice) → movie-service
```

This is **modern AWS best practice**.

---

## 6️⃣ When should YOU use which?

### Use **ALB Target Group** when:

- traffic comes from users
    
- you need public access
    
- browser-based traffic
    
- classic web apps
    

---

### Use **VPC Lattice Target Group** when:

- microservices talking to each other
    
- zero-trust networking
    
- no public exposure
    
- you want AWS-managed service discovery
    

---

## 7️⃣ Interview-ready one-liner 🎯

> **ALB target groups are for load balancing external traffic, while VPC Lattice target groups are for managed, internal service-to-service communication without managing load balancers.**

---

If you want next (very high value):

- ALB + VPC Lattice combined architecture diagram
    
- why Lattice replaces service mesh (App Mesh)
    
- security comparison (SG vs IAM auth)
    
- cost considerations
    

Just say 😄 