---
notion_page_id: 3f5db6aa-17a8-8101-a348-cb5a998e8491
---
A **NAT Gateway** in AWS is a **managed network service** that allows **resources in a private subnet** (like EC2 instances) to **access the internet or other AWS services**, **without allowing the internet to initiate connections back to them**.

---

## Why NAT Gateway is needed (real problem)

Imagine this setup in a VPC:

- **Public Subnet**
    
    - Load Balancer
        
    - Bastion Host
        
- **Private Subnet**
    
    - Application servers
        
    - Database servers
        

👉 Private subnet instances:

- ❌ should **NOT** be directly accessible from the internet
    
- ✅ still need to:
    
    - download OS updates
        
    - pull Docker images
        
    - call external APIs
        
    - access AWS services (S3, ECR, etc.)
        

This is exactly what **NAT Gateway** solves.

---

## What NAT Gateway does

✔ Allows **outbound internet traffic**  
❌ Blocks **inbound internet traffic**

So:

- Private EC2 → Internet → ✅ Allowed
    
- Internet → Private EC2 → ❌ Blocked
    

---

## How NAT Gateway works (flow)

1. EC2 instance in **private subnet** sends traffic to the internet
    
2. Route table of private subnet sends `0.0.0.0/0` to **NAT Gateway**
    
3. NAT Gateway:
    
    - replaces **private IP** with its **public Elastic IP**
        
4. Internet responds
    
5. NAT Gateway maps the response back to the private IP
    

```
Private EC2 → NAT Gateway → Internet
Internet → NAT Gateway → Private EC2
```

---

## Where NAT Gateway lives

- NAT Gateway is created in a **public subnet**
    
- It **must** have:
    
    - an **Elastic IP**
        
    - a route to an **Internet Gateway**
        

---

## Route table example

### Public Subnet Route Table

```
0.0.0.0/0 → Internet Gateway
```

### Private Subnet Route Table

```
0.0.0.0/0 → NAT Gateway
```

---

## NAT Gateway vs NAT Instance

|Feature|NAT Gateway|NAT Instance|
|---|---|---|
|Managed by AWS|✅|❌|
|Highly available|✅|❌|
|Auto scaling|✅|❌|
|Maintenance|None|You manage|
|Cost|Higher|Lower|
|Security groups|❌|✅|

👉 **AWS recommends NAT Gateway** for production.

---

## Important characteristics

- 🔒 No inbound connections from internet
    
- 🚀 Highly available (within an AZ)
    
- 📈 Scales automatically up to **45 Gbps**
    
- 💰 Charged per hour + per GB of data
    
- ❌ Cannot use Security Groups
    
- ✅ Uses Network ACLs
    

---

## Very common interview one-liner

> **NAT Gateway allows instances in a private subnet to access the internet without exposing them to inbound traffic.**

---

## Simple analogy

Think of NAT Gateway like:

- A **company receptionist**
    
- Employees can call outside
    
- Outsiders **cannot directly call employees**
    

---

If you want, I can also explain:

- **NAT vs Internet Gateway**
    
- **NAT Gateway vs VPC Endpoint**
    
- **Is NAT a router?**
    
- **Cost optimization alternatives**
    

Just tell me 👍