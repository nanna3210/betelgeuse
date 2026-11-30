---
notion_page_id: 3f5db6aa-17a8-81c7-9ecc-cc0932ac3380
---
Great question 👍 This is a core concept in **microservices + service discovery** (like Eureka, Consul, Zookeeper, etc.).

Let’s break it down:

---

## 🔹 1. **Client-side Service Discovery**

👉 Here, the **client** is responsible for finding the actual instance of the service it wants to call.

**How it works:**

1. The service (say `OrderService`) registers itself with the **service registry** (like Eureka).
    
2. The client (say `PaymentService`) queries the registry (Eureka) to get the list of available instances of `OrderService`.
    
3. The client uses a **load-balancing library** (e.g., Ribbon, Spring Cloud LoadBalancer, Netflix OSS) to pick one instance (say `OrderService-1`) and make the call.
    

**Diagram:**

```
PaymentService → (queries) → Eureka → (returns list of instances) → PaymentService 
    ↳ (client decides instance via load balancer) → OrderService
```

**Pros:**

- Simple to implement with client libraries like Ribbon.
    
- Each client is in control of its load balancing strategy.
    

**Cons:**

- Every client needs to know how to query the registry + implement load balancing logic.
    
- More coupling between clients and the discovery mechanism.
    

**Example:**  
Netflix OSS (Eureka + Ribbon) uses client-side service discovery.

---

## 🔹 2. **Server-side Service Discovery**

👉 Here, the **client doesn’t talk to the service registry at all**. Instead, it sends requests to a **load balancer (or API gateway)**, and _that_ load balancer queries the registry and decides which instance to use.

**How it works:**

1. The service (say `OrderService`) registers itself with the service registry (Eureka/Consul).
    
2. The client (say `PaymentService`) sends a request to a **load balancer / gateway** (like NGINX, Zuul, Spring Cloud Gateway).
    
3. The **load balancer** queries the registry to find available instances and routes the request to the chosen one.
    

**Diagram:**

```
PaymentService → (request) → Load Balancer/API Gateway → (queries registry) → OrderService
```

**Pros:**

- Clients stay simple (no discovery logic needed).
    
- Centralized load balancing logic.
    
- Works better for external clients (e.g., browsers/mobile apps calling microservices via API gateway).
    

**Cons:**

- Extra hop (slight latency).
    
- Load balancer becomes a single point of failure if not scaled.
    

**Example:**

- Kubernetes (via kube-proxy + DNS).
    
- AWS ELB / Nginx + Consul.
    
- Spring Cloud Gateway with Eureka.
    

---

## 🔑 Quick Comparison

|Aspect|Client-side Discovery|Server-side Discovery|
|---|---|---|
|Who queries registry?|The **client**|The **load balancer/gateway**|
|Load balancing done by|Client library (Ribbon, SC LoadBalancer)|Centralized load balancer|
|Client complexity|High (needs registry + LB logic)|Low (just call gateway)|
|Latency|Faster (direct call)|Slightly more (extra hop)|
|Example|Eureka + Ribbon|Kubernetes Services, API Gateway|

---

👉 In Spring Cloud Netflix Eureka:

- **Client-side discovery** = using Eureka + Ribbon (or Spring Cloud LoadBalancer).
    
- **Server-side discovery** = when you put an **API Gateway** (like Spring Cloud Gateway / Zuul) in front of services.
    

---

Do you want me to show you **how Eureka + Ribbon (client-side)** vs **Eureka + Spring Cloud Gateway (server-side)** would look in real Spring Boot configs?