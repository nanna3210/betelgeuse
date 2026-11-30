CQRS (Command Query Responsibility Segregation) ek design pattern hai jo software architecture, khaaskar microservices ya complex applications mein use hota hai. Ye pattern command (write operations jaise create, update, delete) aur query (read operations jaise fetch data) ko alag-alag handle karne ka tareeka provide karta hai. Main isko detail se explain karunga, including kya problems solve karta hai, kaise resolution deta hai, kaise implement karna hai, aur Spring Boot ke examples. Ye pattern Greg Young ne popular kiya, aur ye Domain-Driven Design (DDD) ke sath closely related hai.

### CQRS Kya Problem Solve Karta Hai?
CQRS pattern traditional CRUD (Create, Read, Update, Delete) approach ke limitations ko address karta hai, jahan read aur write operations ek hi model ya database use karte hain. Ye problems jo CQRS solve karta hai:

1. **Scalability Issues**: Traditional systems mein reads (jaise data fetch) bahut zyada hote hain compared to writes (jaise data update). Ek hi database ya model use karne se reads aur writes dono ko ek sath scale karna padta hai, jo inefficient hai. Example: Ek e-commerce app mein users products browse karte hain (high reads), lekin purchases kam hote hain (low writes). Ye imbalance system ko slow kar deta hai.
   
2. **Performance Bottlenecks**: Reads aur writes ke requirements alag hote hain. Writes mein complex business logic aur validations hote hain, jabki reads simple aur fast hone chahiye. Ek hi model use karne se writes ke complexity se reads bhi affect hote hain. Example: Banking app mein transaction update (write) heavy hota hai, lekin balance check (read) fast hona chahiye.

3. **Domain Model Complexity**: Monolithic ya traditional apps mein ek hi entity model (jaise ORM entities) reads aur writes dono ke liye use hota hai, jo model ko bloated aur complicated banata hai. Writes ke liye rich behavior (methods, validations) chahiye, jabki reads ke liye simple DTOs sufficient hote hain. Ye code maintainability ko hurt karta hai.

4. **Consistency aur Persistence Problems**: Distributed systems (jaise microservices) mein strong consistency (ACID) maintain karna mushkil hota hai, especially CAP Theorem ke constraints ke sath. Ek hi database use karne se writes ke dauraan reads inconsistent data dikha sakte hain. Example: High-traffic apps mein writes ke locks se reads block ho sakte hain.

5. **Data Store Limitations**: Ek hi data store (jaise relational DB) reads aur writes dono ke liye optimal nahi hota. Reads ke liye NoSQL ya caches behtar hote hain, jabki writes ke liye relational DB.

Ye problems large-scale apps mein common hote hain, jaise e-commerce, banking, ya social media, jahan reads writes se 10-100 times zyada hote hain.

### CQRS Kaise Resolution Provide Karta Hai?
CQRS resolution deta hai by segregating command aur query sides, jo alag-alag models, databases, aur infrastructures use kar sakte hain. Ye kaise kaam karta hai:

1. **Separation of Concerns**: Command side (writes) business logic handle karta hai aur state change karta hai, jabki Query side (reads) sirf data fetch karta hai. Ye models ko simple rakhta hai – command side mein rich domain models, query side mein flat DTOs.

2. **Independent Scaling**: Reads aur writes alag se scale ho sakte hain. Example: Reads ke liye replicas ya caches (Redis) use karo, writes ke liye master database. Ye performance improve karta hai.

3. **Optimized Data Stores**: Command side relational DB (jaise PostgreSQL) use kar sakta hai for ACID, jabki query side NoSQL (jaise MongoDB) ya denormalized views for fast reads. Ye persistence problems solve karta hai by allowing different schemas.

4. **Eventual Consistency**: CQRS often Event Sourcing ke sath use hota hai, jahan commands events generate karte hain jo query side ko update karte hain. Ye strong consistency ki zarurat ko eventual consistency se replace karta hai, jo distributed systems ke liye practical hai.

5. **Better Maintainability**: Alag sides hone se code clean hota hai, aur teams independently kaam kar sakte hain (write team complex logic par, read team performance par).

Resolution ka result hai improved scalability, performance, aur flexibility, bina traditional CRUD ke limitations ke.

### CQRS Kaise Implement Karna Hai?
CQRS implement karne ke steps:

1. **Define Command aur Query Models**:
   - Command: Write operations ke liye (jaise CreateOrderCommand).
   - Query: Read operations ke liye (jaise GetOrderQuery).

2. **Separate Handlers**:
   - Command Handlers: Business logic execute karte hain aur state update karte hain.
   - Query Handlers: Data fetch karte hain bina state change kiye.

3. **Use Different Data Stores (Optional)**:
   - Write side: Relational DB for consistency.
   - Read side: Denormalized DB ya cache for speed.

4. **Synchronization**: Write side events generate karta hai (jaise using Kafka) jo read side ko update karte hain for eventual consistency.

5. **Frameworks**: Simple implementation mein manual code, advanced mein Axon Framework ya MediatR use karo.

6. **Error Handling**: Commands mein validations, queries mein caching.

Implementation often Event Sourcing ke sath combine hota hai, jahan writes events store karte hain aur reads projections build karte hain.

### Spring Boot ke Examples
Spring Boot mein CQRS implement karne ke do tareeke: Manual (simple apps ke liye) aur Axon Framework (advanced ke liye). Yaha dono examples hain e-commerce app ke context mein (Order Management).

#### 1. Manual CQRS Implementation in Spring Boot
Ye simple hai, bina external frameworks ke. Dependencies: spring-boot-starter-web, spring-boot-starter-data-jpa, h2-database.

**Command Side (Write)**:
- **OrderCommand.java** (Command DTO):
  ```java
  public class OrderCommand {
      private String product;
      private int quantity;
      // Getters/Setters
  }
  ```

- **OrderCommandHandler.java** (Service):
  ```java
  @Service
  public class OrderCommandHandler {
      @Autowired
      private OrderRepository orderRepository; // JPA Repo for Write DB

      public void handle(OrderCommand command) {
          // Business logic aur validation
          Order order = new Order(command.getProduct(), command.getQuantity());
          orderRepository.save(order);
          // Event publish (optional, for sync with read side)
      }
  }
  ```

- **OrderController.java** (for Commands):
  ```java
  @RestController
  @RequestMapping("/orders")
  public class OrderController {
      @Autowired
      private OrderCommandHandler handler;

      @PostMapping
      public ResponseEntity<String> createOrder(@RequestBody OrderCommand command) {
          handler.handle(command);
          return ResponseEntity.ok("Order created");
      }
  }
  ```

**Query Side (Read)**:
- **OrderQuery.java** (Query DTO):
  ```java
  public class OrderQuery {
      private String orderId;
      // Getters/Setters
  }
  ```

- **OrderQueryHandler.java** (Service):
  ```java
  @Service
  public class OrderQueryHandler {
      @Autowired
      private OrderReadRepository readRepository; // Separate Repo for Read DB or View

      public OrderDTO handle(OrderQuery query) {
          // Simple query
          return readRepository.findById(query.getOrderId()).map(OrderDTO::fromEntity).orElse(null);
      }
  }
  ```

- **OrderQueryController.java**:
  ```java
  @RestController
  @RequestMapping("/orders")
  public class OrderQueryController {
      @Autowired
      private OrderQueryHandler handler;

      @GetMapping("/{id}")
      public ResponseEntity<OrderDTO> getOrder(@PathVariable String id) {
          OrderQuery query = new OrderQuery();
          query.setOrderId(id);
          return ResponseEntity.ok(handler.handle(query));
      }
  }
  ```

**Synchronization**: Write side events publish karta hai (jaise Kafka use karke), jo read side ko update karta hai.

#### 2. CQRS with Axon Framework in Spring Boot
Axon Framework CQRS aur Event Sourcing ke liye built-in support deta hai. Dependencies: axon-spring-boot-starter.

**Aggregate (Command Side)**:
- **OrderAggregate.java**:
  ```java
  @Aggregate
  public class OrderAggregate {
      @AggregateIdentifier
      private String orderId;

      @CommandHandler
      public OrderAggregate(CreateOrderCommand command) {
          AggregateLifecycle.apply(new OrderCreatedEvent(command.getOrderId(), command.getProduct()));
      }

      @EventSourcingHandler
      public void on(OrderCreatedEvent event) {
          this.orderId = event.getOrderId();
      }
  }
  ```

**Query Side**:
- **OrderQueryHandler.java**:
  ```java
  @Component
  public class OrderQueryHandler {
      @QueryHandler
      public OrderDTO handle(GetOrderQuery query) {
          // Fetch from projection or read DB
          return new OrderDTO(query.getOrderId(), "ProductX");
      }
  }
  ```

**Commands aur Queries**:
- CreateOrderCommand.java, GetOrderQuery.java (simple POJOs with @TargetAggregateIdentifier for commands).

**Controller**:
- **OrderController.java**:
  ```java
  @RestController
  public class OrderController {
      @Autowired
      private CommandGateway commandGateway;
      @Autowired
      private QueryGateway queryGateway;

      @PostMapping("/orders")
      public void createOrder(@RequestBody CreateOrderCommand command) {
          commandGateway.send(command);
      }

      @GetMapping("/orders/{id}")
      public OrderDTO getOrder(@PathVariable String id) {
          return queryGateway.query(new GetOrderQuery(id), OrderDTO.class).join();
      }
  }
  ```

Ye example Axon ke sath events handle karta hai for sync between command aur query sides.

CQRS implement karne se pahle app ke scale aur complexity consider karo. Agar simple app hai, to traditional CRUD sufficient ho sakta hai.