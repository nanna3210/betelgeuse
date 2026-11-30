---
notion_page_id: 3f5db6aa-17a8-81a5-aa32-f369b72baffd
---
Great question 🚀 This is at the heart of **service-to-service communication in microservices**.

---

## 🔍 How one microservice discovers another

In a microservices world, you don’t want hardcoded hostnames/ports (because containers/instances change). Instead, you use **Service Discovery**.

There are a few main approaches:

---

### 1. **Service Registry (e.g., Eureka, Consul, Zookeeper)**

- Each microservice **registers itself** with a registry when it starts.
    
- The registry keeps track of all services, their names, and addresses.
    
- When one service (say `booking-service`) needs another (say `payment-service`), it queries the registry.
    

👉 With Spring Cloud Eureka:

- `payment-service` registers itself as `PAYMENT-SERVICE`.
    
- `booking-service` can just call `http://PAYMENT-SERVICE/api/payments` (logical name).
    
- Eureka + Ribbon/LoadBalancer resolves it to the actual IP/port.
    

**Flow:**

```
payment-service ---> registers with Eureka
booking-service ---> asks Eureka ---> gets address ---> calls payment-service
```

---

### 2. **API Gateway**

- Instead of discovering each other directly, services talk to an **API Gateway**.
    
- Gateway knows how to route requests to the right backend service.
    
- Example: `http://api-gateway/payments` → forwarded to `payment-service`.
    

This way, services don’t need to discover each other directly. They just call the gateway.

---

### 3. **Service Mesh (e.g., Istio, Linkerd)**

- Discovery, routing, retries, etc. are handled by a **sidecar proxy** (like Envoy).
    
- Services just call each other by name (`http://payment-service`), and the mesh resolves/reroutes.
    

---

### 4. **DNS-based Discovery (simpler setups, like Docker Compose / Kubernetes)**

- In Docker Compose, services are automatically discoverable by **service name** (DNS).
    
    - Example: `jdbc:mysql://accountsdb:3306/accountsdb` → no need for Eureka.
        
- In Kubernetes, services are exposed as DNS names:
    
    - `http://payment-service.default.svc.cluster.local`
        

---

## ✅ In Spring Boot + Spring Cloud Netflix Eureka (your stack)

Here’s the usual setup:

1. **Eureka Server** (service registry).
    
2. Each microservice includes `spring-cloud-starter-netflix-eureka-client`.
    
3. In `application.yml`:
    
    ```yaml
    eureka:
      client:
        service-url:
          defaultZone: http://eureka-server:8761/eureka/
    spring:
      application:
        name: payment-service
    ```
    
    → registers with Eureka.
    
4. Another service (`booking-service`) can call:
    
    ```java
    @FeignClient(name = "payment-service")
    public interface PaymentServiceClient {
        @PostMapping("/api/payments")
        PaymentResponse makePayment(@RequestBody PaymentRequest request);
    }
    ```
    
    - Here, `payment-service` is the **logical service name**, not a hostname.
        
    - Eureka + LoadBalancer resolves the real address.
        

---

⚡ **Summary:**

- Microservices discover each other via:
    
    - **Service Registry (Eureka, Consul)** → most common in Spring Cloud.
        
    - **API Gateway** → central entry point.
        
    - **DNS (Docker Compose, Kubernetes)** → simpler setups.
        
    - **Service Mesh** → advanced setups.
        

---

👉 Do you want me to draw you a **diagram of Eureka-based discovery** so you can visualize how registration + lookup + call happens?Great question 🚀 This is at the heart of **service-to-service communication in microservices**.

---

## 🔍 How one microservice discovers another

In a microservices world, you don’t want hardcoded hostnames/ports (because containers/instances change). Instead, you use **Service Discovery**.

There are a few main approaches:

---

### 1. **Service Registry (e.g., Eureka, Consul, Zookeeper)**

- Each microservice **registers itself** with a registry when it starts.
    
- The registry keeps track of all services, their names, and addresses.
    
- When one service (say `booking-service`) needs another (say `payment-service`), it queries the registry.
    

👉 With Spring Cloud Eureka:

- `payment-service` registers itself as `PAYMENT-SERVICE`.
    
- `booking-service` can just call `http://PAYMENT-SERVICE/api/payments` (logical name).
    
- Eureka + Ribbon/LoadBalancer resolves it to the actual IP/port.
    

**Flow:**

```
payment-service ---> registers with Eureka
booking-service ---> asks Eureka ---> gets address ---> calls payment-service
```

---

### 2. **API Gateway**

- Instead of discovering each other directly, services talk to an **API Gateway**.
    
- Gateway knows how to route requests to the right backend service.
    
- Example: `http://api-gateway/payments` → forwarded to `payment-service`.
    

This way, services don’t need to discover each other directly. They just call the gateway.

---

### 3. **Service Mesh (e.g., Istio, Linkerd)**

- Discovery, routing, retries, etc. are handled by a **sidecar proxy** (like Envoy).
    
- Services just call each other by name (`http://payment-service`), and the mesh resolves/reroutes.
    

---

### 4. **DNS-based Discovery (simpler setups, like Docker Compose / Kubernetes)**

- In Docker Compose, services are automatically discoverable by **service name** (DNS).
    
    - Example: `jdbc:mysql://accountsdb:3306/accountsdb` → no need for Eureka.
        
- In Kubernetes, services are exposed as DNS names:
    
    - `http://payment-service.default.svc.cluster.local`
        

---

## ✅ In Spring Boot + Spring Cloud Netflix Eureka (your stack)

Here’s the usual setup:

1. **Eureka Server** (service registry).
    
2. Each microservice includes `spring-cloud-starter-netflix-eureka-client`.
    
3. In `application.yml`:
    
    ```yaml
    eureka:
      client:
        service-url:
          defaultZone: http://eureka-server:8761/eureka/
    spring:
      application:
        name: payment-service
    ```
    
    → registers with Eureka.
    
4. Another service (`booking-service`) can call:
    
    ```java
    @FeignClient(name = "payment-service")
    public interface PaymentServiceClient {
        @PostMapping("/api/payments")
        PaymentResponse makePayment(@RequestBody PaymentRequest request);
    }
    ```
    
    - Here, `payment-service` is the **logical service name**, not a hostname.
        
    - Eureka + LoadBalancer resolves the real address.
        

---

⚡ **Summary:**

- Microservices discover each other via:
    
    - **Service Registry (Eureka, Consul)** → most common in Spring Cloud.
        
    - **API Gateway** → central entry point.
        
    - **DNS (Docker Compose, Kubernetes)** → simpler setups.
        
    - **Service Mesh** → advanced setups.
        

---

👉 Do you want me to draw you a **diagram of Eureka-based discovery** so you can visualize how registration + lookup + call happens?