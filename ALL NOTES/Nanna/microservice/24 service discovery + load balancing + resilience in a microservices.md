---
notion_page_id: 3f5db6aa-17a8-8159-ae96-e328ff505c72
---
Super good follow-up 👏 You’re asking about the **core mechanics of service discovery + load balancing + resilience** in a microservices network. Let’s go step by step:

---

## 🔎 1. How do services locate each other inside a network?

- In **container orchestrators** (Docker Compose, Kubernetes), each service gets a **DNS name** (e.g., `accountsdb`, `cards-service`) that other services can call.
    
- In **Spring Cloud Netflix (Eureka)**:
    
    - Every service registers itself with **Eureka Server**.
        
    - Services don’t call each other by IP/port. Instead, they use a **logical name** (e.g., `CARDS-SERVICE`).
        
    - Eureka resolves the name → returns a list of live instances (with IP + port).
        

---

## 🔎 2. How do new service instances enter the network?

- Each instance runs with the same `spring.application.name`.
    
- On startup, it calls **Eureka Server** and registers:
    
    ```
    POST /eureka/apps/CARDS-SERVICE
    { "instance": { "hostName": "10.0.1.25", "port": 8081, ... } }
    ```
    
- Eureka adds it to its **registry table**.
    
- Now clients asking for `CARDS-SERVICE` will see **all registered instances**.
    

👉 If one instance crashes (like your `accounts` service):

- Eureka has a **heartbeat mechanism** (`leaseRenewalIntervalInSeconds`).
    
- If an instance doesn’t renew its lease in time, Eureka marks it **DOWN** and removes it from the registry.
    
- Clients won’t get that instance anymore.
    

---

## 🔎 3. How does load balancing happen?

When a service (say `booking-service`) calls another (`cards-service` with 5 instances):

- Eureka returns **all 5 instances**.
    
- A **client-side load balancer** (Spring Cloud LoadBalancer, previously Ribbon) picks one instance.
    
- Load is distributed using algorithms like:
    
    - **Round-robin** (default, equal rotation).
        
    - **Random**.
        
    - **Weighted response time**.
        

So each call from `booking-service` gets routed to a different `cards-service` instance, keeping load balanced.

---

## 🔎 4. How is info shared between microservices?

- **Registry as the source of truth:**  
    Services don’t talk to each other to share instance info. Instead, they **all talk to Eureka Server**.
    
    - `cards-service` registers its instances with Eureka.
        
    - `booking-service` asks Eureka whenever it needs to call `cards-service`.
        
- This ensures all services have the **same consistent view** of the network.
    

---

## ⚡ Example Flow: 5 instances of `cards-service`

1. All 5 instances register with Eureka:
    
    ```
    CARDS-SERVICE:
      - 10.0.0.11:9000
      - 10.0.0.12:9000
      - 10.0.0.13:9000
      - 10.0.0.14:9000
      - 10.0.0.15:9000
    ```
    
2. `booking-service` calls `CARDS-SERVICE` via a Feign client.
    
3. Eureka gives back the list of 5 instances.
    
4. Spring Cloud LoadBalancer chooses one (say instance 2).
    
5. Next call might go to instance 3 → so traffic is spread equally.
    

---

## ✅ In short

- **Location:** via **service registry** (Eureka/DNS).
    
- **New instances:** register automatically with the registry.
    
- **Failure:** dead instances removed from registry after missed heartbeats.
    
- **Load balancing:** handled by Spring Cloud LoadBalancer on the client side, distributing requests across all healthy instances.
    
- **Info sharing:** happens via the **registry**, not by direct gossip between services.
    

---

👉 Nanna, do you want me to also **draw a diagram of this whole cycle (register → discover → balance → remove dead instance)** so it’s crystal clear visually?