---
notion_page_id: 3f5db6aa-17a8-81af-9078-e977206a1005
---
Ahhh nice, now we’re talking **ECS Service Connect** — this is the **modern upgrade over raw Cloud Map DNS** and it _does_ involve a sidecar proxy 🔥

Let’s break it down clearly.

---

# 🚀 What is ECS Service Connect?

**Service Connect = Cloud Map + Managed Sidecar Proxy**

It makes **service-to-service communication easier, safer, and observable** without changing your app code much.

Instead of your app talking directly to DNS-resolved IPs, traffic goes through a **local proxy sidecar** that AWS injects automatically.

---

# 🧠 Why Service Connect Exists

Traditional Cloud Map:

- DNS returns multiple IPs
    
- Your app handles retries / load balancing
    
- No built-in metrics or traffic control
    

Service Connect adds:

✅ Automatic client-side load balancing  
✅ Retries & timeouts  
✅ Metrics in CloudWatch  
✅ Short names like `http://payment`  
✅ No manual sidecar management

---

# 🧩 Architecture Overview

Without Service Connect:

```
movie-service → DNS → payment.netflux.local → task IP
```

With Service Connect:

```
movie-service container
        │
        ▼
   local proxy (sidecar)
        │
        ▼
AWS managed Service Connect network
        │
        ▼
payment-service proxy → payment container
```

Each task gets a **Service Connect proxy container** injected automatically.

You don’t build or manage this container.

---

# 🌐 Namespace Still Matters

Service Connect still uses a **Cloud Map namespace**, but you don’t directly use DNS names.

Example namespace:

```
netflux
```

Services become reachable as:

```
http://payment
http://booking
```

No `.local`, no ports in many cases.

---

# 🔧 How to Enable ECS Service Connect

### Step 1 — Create Cloud Map Namespace

ECS → Service discovery → Create namespace  
Example:

```
netflux
```

---

### Step 2 — Enable Service Connect in ECS Service

When creating or updating ECS Service:

**Service Connect configuration → Enable**

You’ll configure:

|Setting|Example|
|---|---|
|Namespace|`netflux`|
|Service name|`payment`|
|Port name|`http`|
|Discovery name|`payment`|
|Client aliases|`payment`|

---

### Step 3 — Define Port Name in Task Definition

In container definition:

|Field|Value|
|---|---|
|Container port|8080|
|Port name|`http` (important!)|

Service Connect uses this name to wire networking.

---

# 🧪 How Services Call Each Other Now

Inside **movie-service** container:

```java
http://payment:8080/pay
```

NOT:

```
payment.netflux.local
```

The request goes to **localhost proxy**, which routes to healthy tasks.

---

# 📊 Extra Benefits You Get

|Feature|Cloud Map only|Service Connect|
|---|---|---|
|DNS discovery|✅|✅|
|Load balancing|Basic|Advanced|
|Retries|❌|✅|
|Metrics|❌|✅|
|Traffic shaping|❌|Limited|
|Sidecar managed by AWS|❌|✅|

---

# ⚠ Important Requirements

✔ Tasks must use **awsvpc** network mode (Fargate default)  
✔ Same namespace for services that talk  
✔ Security groups must allow traffic between services  
✔ Port name must be defined in task definition

---

# 🎯 When to Use Service Connect

Use it when:

- Microservices talk to each other a lot
    
- You want observability
    
- You don’t want to manage Envoy/Linkerd/Istio
    

It’s basically **AWS’s lightweight service mesh**.

---

If you want, next I can show:  
👉 Full example: movie-service calling payment-service via Service Connect  
👉 How to see Service Connect metrics in CloudWatch