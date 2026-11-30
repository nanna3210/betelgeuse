---
notion_page_id: 3f5db6aa-17a8-8125-bc47-f0b6900dbefb
---
To run your **business layer** and **data layer together** in a clean way, you need to understand how they interact under **DDD + Dependency Inversion + Dependency Injection**. Let’s break it down:

## 🧩 Layers in Play

- **Business Layer**
    
    - Contains your domain logic (Aggregates, Entities, Value Objects, Domain Services).
        
    - Defines **interfaces (ports)** for persistence, but doesn’t know about the database.
        
- **Data Layer**
    
    - Implements those interfaces (adapters).
        
    - Knows about the database (Postgres, Mongo, etc.).
        
    - Provides concrete repositories.
        

## 🔄 How They Run Together

1. **Define an interface in the business layer**
    
    java
    
    ```
    public interface OrderRepository {
        void save(Order order);
        Order findById(String id);
    }
    ```
    
2. **Implement it in the data layer**
    
    java
    
    ```
    public class PostgresOrderRepository implements OrderRepository {
        public void save(Order order) {
            // SQL insert/update logic
        }
        public Order findById(String id) {
            // SQL select logic
        }
    }
    ```
    
3. **Inject the implementation into the business layer**
    
    java
    
    ```
    public class OrderService {
        private final OrderRepository repo;
        public OrderService(OrderRepository repo) {
            this.repo = repo;
        }
        public void placeOrder(Order order) {
            repo.save(order);
        }
    }
    ```
    
4. **Wire them together at startup (composition root)**
    
    java
    
    ```
    OrderRepository repo = new PostgresOrderRepository();
    OrderService service = new OrderService(repo);
    service.placeOrder(new Order(...));
    ```
    

## 📊 Why This Works

|Aspect|**Traditional**|**DDD + DI**|
|---|---|---|
|Business layer|Imports DB directly|Imports only interface|
|Data layer|Passive|Implements interface|
|Coupling|Tight|Loose|
|Flexibility|Hard to swap DB|Easy to swap DB|

## 🚀 Running Together in Practice

- In **Spring Boot**, you’d annotate the repository with `@Repository` and inject it into the service with `@Autowired` or constructor injection.
    
- In **NestJS/Angular**, you’d use providers and dependency injection containers.
    
- In **plain Java**, you wire them manually in the `main()` method or a factory class.
    

So the business layer and data layer run together because:

- **Business layer defines contracts (interfaces).**
    
- **Data layer fulfills contracts (implementations).**
    
- **DI container wires them at runtime.**
    

 Exactly — you’ve got the right intuition. In **DDD + Hexagonal Architecture (Ports & Adapters)**:

## 📌 Placement of Ports and Adapters

- **Ports**
    
    - Defined in the **domain (business) layer**.
        
    - They are **interfaces** that describe what the domain needs (e.g., `OrderRepository`, `PaymentGateway`).
        
    - The domain layer depends only on these abstractions.
        
- **Adapters**
    
    - Implemented in the **infrastructure (down-level) layer**.
        
    - They provide the actual connection to external systems (databases, APIs, message brokers).
        
    - Example: `PostgresOrderRepository` implements `OrderRepository`.
        

## 🔄 Flow

- **Business Layer (Core)** → calls a port (interface).
    
- **Infrastructure Layer (Adapter)** → implements that port and delegates to the actual DB/API.
    
- **Dependency Injection** wires them together at runtime.
    

## 🧩 Example

java

```
// Domain Layer (Port)
public interface OrderRepository {
    void save(Order order);
    Optional<Order> findById(Long id);
}
```

java

```
// Infrastructure Layer (Adapter)
@Repository
public interface PostgresOrderRepository 
        extends JpaRepository<Order, Long>, OrderRepository {
    // JpaRepository gives you ready-made methods
    List<Order> findByStatus(String status);
}
```

java

```
// Business Layer Service
@Service
public class OrderService {
    private final OrderRepository repo;
    public OrderService(OrderRepository repo) {
        this.repo = repo;
    }
    public void placeOrder(Order order) {
        repo.save(order);
    }
}
```

## 📊 Why This Matters

|Layer|Responsibility|Example|
|---|---|---|
|**Domain (Ports)**|Define contracts|`OrderRepository` interface|
|**Infrastructure (Adapters)**|Implement contracts|`PostgresOrderRepository`|
|**Application/Service**|Use contracts|`OrderService`|

- Ports live **up in the domain**.
    
- Adapters live **down in infrastructure**.
    
- The dependency arrow points **upward** (infra → domain), completing **Dependency Inversion**.
    

So yes: **Ports = domain layer, Adapters = infrastructure layer.** That’s how you keep your business logic pure and infrastructure swappable.

Would you like me to sketch a **visual diagram of Ports & Adapters** (Hexagonal architecture diagram) so you can see how the arrows flip between layers?