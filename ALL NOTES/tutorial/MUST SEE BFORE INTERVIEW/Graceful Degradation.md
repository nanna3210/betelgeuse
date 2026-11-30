---
notion_page_id: 3f5db6aa-17a8-8133-ac88-f0f950dd049c
---
This is a very real microservice production pattern.

You want:

- Payment service fails ❌
    
- But user should NOT see error ❌
    
- Order should still be accepted ✅
    
- Order status → `PENDING`
    
- Failure reason saved
    
- Friendly response returned
    

This is called:

# 🚀 Graceful Degradation

Usually implemented using:

- 👉 Resilience4j
    
- Circuit Breaker
    
- Fallback methods
    
- Async processing / retry later
    

---

# 🧠 Real Production Scenario

```text
Order Service
    ↓
Payment Service
```

Suppose:

- payment service down
    
- timeout
    
- network issue
    

Instead of:

```http
500 INTERNAL SERVER ERROR
```

you do:

```text
Order accepted
Status = PENDING
"We received your order and it will be processed shortly."
```

This is excellent UX + resilient architecture.

---

# 🎭 Desired Flow

```text
Client places order
        ↓
Order Service
        ↓
Call Payment Service
        ↓
Payment fails
        ↓
Circuit Breaker fallback
        ↓
Save order as PENDING
        ↓
Store failure reason
        ↓
Return friendly response
```

---

# 🚀 STEP-BY-STEP IMPLEMENTATION

---

# 1️⃣ Add Dependency

```xml
<dependency>
    <groupId>io.github.resilience4j</groupId>
    <artifactId>resilience4j-spring-boot3</artifactId>
</dependency>
```

---

# 2️⃣ Order Entity

```java
@Entity
public class Order {

    @Id
    @GeneratedValue
    private Long id;

    private String productName;

    private String orderStatus;

    private String failureReason;
}
```

---

# 3️⃣ OrderResponse DTO

```java
public class OrderResponse {

    private String status;
    private String message;
}
```

---

# 4️⃣ Payment Client

Example Feign client:

```java
@FeignClient(name = "payment-service")
public interface PaymentClient {

    @PostMapping("/payments")
    String makePayment(@RequestBody PaymentRequest request);
}
```

---

# 5️⃣ Main Service Logic

This is the important part.

```java
@Service
public class OrderService {

    @Autowired
    private OrderRepository orderRepository;

    @Autowired
    private PaymentClient paymentClient;

    @CircuitBreaker(
        name = "paymentService",
        fallbackMethod = "paymentFallback"
    )
    public OrderResponse placeOrder(OrderRequest request) {

        Order order = new Order();
        order.setProductName(request.getProductName());

        // Payment call
        paymentClient.makePayment(
                new PaymentRequest(request.getAmount())
        );

        order.setOrderStatus("CONFIRMED");

        orderRepository.save(order);

        return new OrderResponse(
                "CONFIRMED",
                "Order placed successfully"
        );
    }

    // FALLBACK METHOD
    public OrderResponse paymentFallback(
            OrderRequest request,
            Exception ex
    ) {

        Order order = new Order();

        order.setProductName(request.getProductName());

        order.setOrderStatus("PENDING");

        order.setFailureReason(ex.getMessage());

        orderRepository.save(order);

        return new OrderResponse(
                "PENDING",
                "Order has been received and will be processed shortly."
        );
    }
}
```

---

# 🔥 WHAT HAPPENS HERE

---

# SUCCESS CASE

```text
Payment service working
       ↓
Order status = CONFIRMED
```

---

# FAILURE CASE

```text
Payment service fails
       ↓
Circuit breaker triggers fallback
       ↓
Order status = PENDING
       ↓
Failure reason stored
       ↓
Friendly response returned
```

---

# 🧠 WHY THIS IS POWERFUL

Without graceful degradation:

```text
User sees:
500 INTERNAL SERVER ERROR
```

Bad UX.

---

With graceful degradation:

```text
"Your order is received and will be processed."
```

System remains usable.

---

# ⚙️ Circuit Breaker Config

```yaml
resilience4j:
  circuitbreaker:
    instances:
      paymentService:
        sliding-window-size: 10
        failure-rate-threshold: 50
        wait-duration-in-open-state: 10s
```

---

# 🔥 EVEN BETTER PRODUCTION DESIGN

Usually production systems also:

- send Kafka event
    
- retry payment later
    
- background scheduler
    
- notify user
    

---

# 🎭 Advanced Production Architecture

```text
Place Order
    ↓
Payment Failed
    ↓
Save Order PENDING
    ↓
Publish Kafka Event
    ↓
Retry Payment Later
    ↓
Update Order CONFIRMED
```

This is VERY common in:

- Amazon
    
- Swiggy
    
- Uber
    
- Flipkart
    

---

# 🧠 Important Concept

## Circuit Breaker ≠ Retry

Circuit breaker:

```text
Stops repeated failures
```

Retry:

```text
Retries failed requests
```

Often used together.

---

# 🚀 Better User Response

Instead of exposing failure:

```json
{
   "status": "PENDING",
   "message": "Your order has been received and will be processed shortly."
}
```

---

# ⚠️ VERY IMPORTANT

Never expose internal errors like:

```text
Connection refused
TimeoutException
```

to customers.

Store internally:

```java
order.setFailureReason(ex.getMessage())
```

---

# 🔥 EVEN BETTER (Recommended)

Use ENUM:

```java
public enum OrderStatus {
    CONFIRMED,
    PENDING,
    FAILED
}
```

---

# 🎯 Interview-Ready Answer

> Graceful degradation can be implemented in Spring Boot using Resilience4j Circuit Breaker with fallback methods. When a downstream service like payment fails, instead of returning an error to the user, the fallback method stores the order with a PENDING status and failure reason, then returns a friendly response indicating that the order has been received and will be processed later. This improves system resilience and user experience.

---

# 🚀 Next Level Architecture

I can now show you:

- Retry + Circuit Breaker together
    
- Kafka retry flow
    
- Saga pattern for orders/payments
    
- Dead Letter Queue handling
    
- Outbox pattern
    
- Async order processing architecture
    
- Real Amazon/Uber style flow
    

Just tell me 👍

Perfect — now we are entering **real production-grade order processing architecture**.

This pattern is used in:

- Amazon
    
- Uber
    
- Swiggy
    
- Flipkart
    

because:

> User should never lose the order just because payment service temporarily failed.

---

# 🚀 TARGET FLOW

```text
Place Order
    ↓
Payment Failed
    ↓
Save Order PENDING
    ↓
Publish Kafka Event
    ↓
Retry Payment Later
    ↓
Update Order CONFIRMED
```

This is:

- asynchronous recovery
    
- eventual consistency
    
- resilient microservice architecture
    

---

# 🧠 WHY THIS IS BETTER

Instead of:

```text
payment failed
 ↓
return 500 error
```

we do:

```text
order safely stored
 ↓
retry later automatically
```

Excellent UX + resilient backend.

---

# 🎭 COMPLETE ARCHITECTURE

```text
Client
  ↓
Order Service
  ↓
Try Payment
  ↓
Failure?
  ↓
Save Order(PENDING)
  ↓
Publish Kafka Event
  ↓
Kafka Topic
  ↓
Payment Retry Consumer
  ↓
Retry Payment
  ↓
Success?
  ↓
Update Order(CONFIRMED)
```

---

# 🚀 STEP 1 — Order Entity

---

```java
@Entity
public class Order {

    @Id
    @GeneratedValue
    private Long id;

    private String productName;

    private Double amount;

    @Enumerated(EnumType.STRING)
    private OrderStatus status;

    private String failureReason;
}
```

---

# 🚀 STEP 2 — Order Status Enum

---

```java
public enum OrderStatus {

    PENDING,
    CONFIRMED,
    FAILED
}
```

---

# 🚀 STEP 3 — Kafka Event DTO

---

```java
public class PaymentRetryEvent {

    private Long orderId;

    private Double amount;

    public PaymentRetryEvent() {}

    public PaymentRetryEvent(Long orderId, Double amount) {
        this.orderId = orderId;
        this.amount = amount;
    }
}
```

---

# 🚀 STEP 4 — Payment Client

---

```java
@FeignClient(name = "payment-service")
public interface PaymentClient {

    @PostMapping("/payments")
    String processPayment(
            @RequestBody PaymentRequest request
    );
}
```

---

# 🚀 STEP 5 — Main Order Flow

THIS is the important production logic.

---

```java
@Service
public class OrderService {

    @Autowired
    private OrderRepository orderRepository;

    @Autowired
    private PaymentClient paymentClient;

    @Autowired
    private KafkaTemplate<String, Object> kafkaTemplate;

    public OrderResponse placeOrder(OrderRequest request) {

        Order order = new Order();

        order.setProductName(request.getProductName());
        order.setAmount(request.getAmount());

        try {

            // TRY PAYMENT
            paymentClient.processPayment(
                    new PaymentRequest(request.getAmount())
            );

            // SUCCESS
            order.setStatus(OrderStatus.CONFIRMED);

            orderRepository.save(order);

            return new OrderResponse(
                    "CONFIRMED",
                    "Order placed successfully"
            );

        } catch (Exception ex) {

            // FAILURE
            order.setStatus(OrderStatus.PENDING);

            order.setFailureReason(ex.getMessage());

            Order savedOrder = orderRepository.save(order);

            // PUBLISH RETRY EVENT
            kafkaTemplate.send(
                    "payment-retry-topic",
                    new PaymentRetryEvent(
                            savedOrder.getId(),
                            savedOrder.getAmount()
                    )
            );

            return new OrderResponse(
                    "PENDING",
                    "Order received and will be processed shortly"
            );
        }
    }
}
```

---

# 🔥 WHAT HAPPENS HERE

---

# SUCCESS FLOW

```text
Payment works
 ↓
Order CONFIRMED
 ↓
Response success
```

---

# FAILURE FLOW

```text
Payment fails
 ↓
Order saved as PENDING
 ↓
Kafka event published
 ↓
User still gets successful response
```

---

# 🚀 STEP 6 — Kafka Consumer Retry Logic

Now background retry processing happens.

---

```java
@Service
public class PaymentRetryConsumer {

    @Autowired
    private PaymentClient paymentClient;

    @Autowired
    private OrderRepository orderRepository;

    @KafkaListener(
            topics = "payment-retry-topic",
            groupId = "payment-retry-group"
    )
    public void retryPayment(
            PaymentRetryEvent event
    ) {

        try {

            // RETRY PAYMENT
            paymentClient.processPayment(
                    new PaymentRequest(event.getAmount())
            );

            // UPDATE ORDER
            Order order = orderRepository
                    .findById(event.getOrderId())
                    .orElseThrow();

            order.setStatus(OrderStatus.CONFIRMED);

            order.setFailureReason(null);

            orderRepository.save(order);

            System.out.println(
                    "PAYMENT RETRY SUCCESS"
            );

        } catch (Exception ex) {

            System.out.println(
                    "PAYMENT RETRY FAILED AGAIN"
            );

            // optional:
            // send to retry topic again
            // send to DLT
        }
    }
}
```

---

# 🎭 FULL FLOW VISUALIZATION

```text
User Places Order
        ↓
Payment Service Down
        ↓
Order Saved as PENDING
        ↓
Kafka Event Published
        ↓
User gets:
"Order received"
        ↓
Background Consumer Retries
        ↓
Payment Service Recovers
        ↓
Order Updated to CONFIRMED
```

---

# 🚀 WHY KAFKA IS POWERFUL HERE

Kafka gives:

- durability
    
- retries
    
- async recovery
    
- decoupling
    

Even if:

```text
payment service down for 30 mins
```

events remain safely stored.

---

# 🔥 REAL PRODUCTION IMPROVEMENTS

---

# 1️⃣ Retry Count

Avoid infinite retries.

```java
private Integer retryCount;
```

---

# 2️⃣ Dead Letter Topic (DLT)

After max retries:

```text
payment-retry-dlt
```

for manual investigation.

---

# 3️⃣ Exponential Backoff

Retry later:

```text
1 min
2 min
5 min
30 min
```

---

# 4️⃣ Idempotency Key (VERY IMPORTANT)

Suppose retry succeeds twice.

Without idempotency:

```text
double payment
```

disaster.

---

# 🚀 Add Idempotency Key

```java
private String paymentTransactionId;
```

Payment service checks:

```text
already processed?
```

before charging again.

---

# 🚨 VERY IMPORTANT PRODUCTION LESSON

Never directly retry:

- payment APIs
    
- money transfer
    

without:

```text
idempotency
```

---

# 🎭 Real Amazon Style Architecture

```text
Order API
 ↓
Save Order
 ↓
Outbox Table
 ↓
Kafka Publisher
 ↓
Payment Processor
 ↓
Retry/DLT
 ↓
Order Status Updates
```

---

# ⚠️ PROBLEM IN CURRENT IMPLEMENTATION

This line:

```java
orderRepository.save(order);
kafkaTemplate.send(...);
```

is NOT atomic.

Suppose:

```text
DB save succeeds
BUT Kafka publish fails
```

Then:

```text
PENDING order stuck forever
```

---

# 🚀 REAL SOLUTION → OUTBOX PATTERN

This is why production systems use:

- Outbox Pattern
    
- Debezium
    
- Kafka Connect
    

---

# 🎯 Interview-Ready Answer

> In resilient order-processing systems, failed payments should not immediately fail the order. Instead, the order is stored with a PENDING status, and a Kafka retry event is published asynchronously. A background Kafka consumer retries the payment later and updates the order status to CONFIRMED once payment succeeds. This pattern provides graceful degradation, eventual consistency, and better user experience while avoiding synchronous dependency failures.

---

# 🚀 BEST NEXT STEP

Now you are perfectly ready for:

- Outbox Pattern (VERY IMPORTANT)
    
- Kafka DLT
    
- Idempotency keys
    
- Exactly-once semantics
    
- Saga choreography
    
- Payment retry architecture
    
- Debezium CDC
    

These are elite backend engineering concepts.
Yes — this is exactly the kind of problem where:

👉 [Temporal](https://temporal.io/?utm_source=chatgpt.com)

becomes extremely powerful.

And honestly, for long-running business workflows like:

```text
Place Order
 ↓
Payment Failed
 ↓
Retry Later
 ↓
Update Order
```

Temporal is often MUCH cleaner than manually managing:

- Kafka retry topics
    
- retry schedulers
    
- state machines
    
- distributed coordination
    
- compensation logic
    

---

# 🧠 What Temporal Gives You

Temporal is basically:

# 🚀 Durable Workflow Orchestration

It automatically handles:

- retries
    
- workflow state
    
- timers
    
- recovery
    
- persistence
    
- crash recovery
    
- distributed coordination
    

WITHOUT you manually building:

- Kafka retry infrastructure
    
- retry cron jobs
    
- DB polling
    
- state machines
    

---

# 🎭 Your Current Kafka-Based Flow

Without Temporal:

```text
Place Order
 ↓
Save PENDING
 ↓
Publish Kafka Event
 ↓
Retry Consumer
 ↓
Retry Logic
 ↓
DLT
 ↓
Status Update
```

A lot of moving parts.

---

# 🚀 Temporal Simplifies It To

```text
Workflow
 ↓
Try Payment
 ↓
Retry automatically
 ↓
Success?
 ↓
Confirm Order
```

Temporal manages the complexity.

---

# 🧠 Why Temporal Is Powerful

Temporal persists workflow state DURABLY.

Even if:

- service crashes
    
- pod restarts
    
- JVM dies
    
- network fails
    

workflow resumes automatically.

---

# 🎭 Traditional Problem

Suppose:

```text
payment retry scheduled after 30 mins
```

But your app crashes.

Without Temporal:

```text
retry lost
```

unless you build durable retry storage.

---

# ✅ Temporal

Stores workflow history in durable storage automatically.

---

# 🚀 REAL TEMPORAL FLOW

```text
Order Workflow Started
       ↓
Try Payment Activity
       ↓
Payment Failed
       ↓
Temporal automatically retries
       ↓
Payment Service Recovers
       ↓
Retry succeeds
       ↓
Order Confirmed
```

---

# 🔥 BEST PART

You write NORMAL Java code.

Temporal handles:

- durability
    
- retries
    
- timers
    
- state recovery
    

---

# 🚀 SIMPLE TEMPORAL EXAMPLE

---

# Workflow Interface

```java
@WorkflowInterface
public interface OrderWorkflow {

    @WorkflowMethod
    String placeOrder(OrderRequest request);
}
```

---

# Workflow Implementation

```java
public class OrderWorkflowImpl
        implements OrderWorkflow {

    private final PaymentActivity paymentActivity =
            Workflow.newActivityStub(
                    PaymentActivity.class,
                    ActivityOptions.newBuilder()
                            .setStartToCloseTimeout(
                                    Duration.ofSeconds(5)
                            )
                            .setRetryOptions(
                                    RetryOptions.newBuilder()
                                            .setMaximumAttempts(5)
                                            .build()
                            )
                            .build()
            );

    @Override
    public String placeOrder(OrderRequest request) {

        try {

            paymentActivity.processPayment(
                    request.getAmount()
            );

            return "ORDER CONFIRMED";

        } catch (Exception ex) {

            return "ORDER PENDING";
        }
    }
}
```

---

# Payment Activity

```java
@ActivityInterface
public interface PaymentActivity {

    void processPayment(Double amount);
}
```

---

# Activity Implementation

```java
public class PaymentActivityImpl
        implements PaymentActivity {

    @Override
    public void processPayment(Double amount) {

        // call payment service

        // throw exception if failed
    }
}
```

---

# 🔥 WHAT TEMPORAL AUTOMATICALLY HANDLES

Without you building:

- Kafka retry topics
    
- retry scheduler
    
- polling jobs
    
- persistence logic
    

Temporal gives:

- durable retries
    
- exponential backoff
    
- workflow persistence
    
- crash recovery
    
- execution history
    

---

# 🎭 Temporal Retry Example

Suppose:

- payment service down for 1 hour
    

Temporal:

```text
retry...
retry...
retry...
retry...
```

workflow survives entire time.

Even across:

- pod restarts
    
- deployments
    
- crashes
    

---

# 🚀 HUGE ADVANTAGE OVER DIY KAFKA RETRIES

With Kafka approach YOU manage:

- retry topic
    
- retry timing
    
- duplicate handling
    
- state tracking
    
- coordination
    
- retries
    
- ordering
    

Temporal manages all of this.

---

# 🧠 Temporal Is Especially Good For

|Use Case|Good Fit?|
|---|---|
|Order processing|YES|
|Payment retries|YES|
|Long-running workflows|YES|
|Saga orchestration|YES|
|Human approval flows|YES|
|Multi-step business workflows|YES|

---

# ⚠️ But Temporal Is NOT Magic

Temporal introduces:

- new infrastructure
    
- workflow engine
    
- operational complexity
    
- learning curve
    

---

# 🚀 When Kafka Still Makes Sense

Kafka is still better for:

- event streaming
    
- analytics
    
- pub/sub
    
- huge throughput event pipelines
    
- decoupled event architectures
    

---

# 🧠 VERY IMPORTANT DISTINCTION

|Kafka|Temporal|
|---|---|
|Event streaming|Workflow orchestration|
|Fire-and-forget events|Durable workflow execution|
|Consumer manages state|Temporal manages state|
|You build retries|Built-in retries|
|You manage coordination|Built-in orchestration|

---

# 🎭 Modern Architecture

Many companies use BOTH:

```text
Kafka → Event Streaming
Temporal → Business Workflow Orchestration
```

Very common.

---

# 🚀 Your Payment Use Case

For:

- order lifecycle
    
- payment retry
    
- compensation
    
- saga orchestration
    

Temporal is honestly a VERY strong fit.

Especially cleaner than manually building:

- retry topics
    
- DLT
    
- schedulers
    
- polling
    

---

# 🎯 Interview-Ready Answer

> Temporal is a durable workflow orchestration engine that simplifies long-running distributed business workflows such as order processing and payment retries. Instead of manually implementing Kafka retry topics, schedulers, and state management, Temporal automatically provides workflow persistence, retries, timers, crash recovery, and orchestration using normal application code. It is especially useful for saga workflows, payment retries, and resilient distributed transaction coordination.

---

# 🚀 BEST NEXT TOPICS

Now the truly elite topics are:

- Temporal Saga pattern
    
- Compensation workflows
    
- Temporal vs Camunda
    
- Temporal vs Kafka
    
- Workflow replay
    
- Deterministic workflows
    
- Temporal race condition handling
    
- Idempotency in Temporal
    
- Temporal worker architecture
    

These are senior/staff-level distributed systems topics.

That’s the key insight about Temporal.

With Temporal, you usually **don’t need to publish a “payment retry event” to Kafka just to retry later**.

Because:

# 🚀 Temporal itself becomes the durable retry orchestrator

It stores:

- workflow state
    
- retry state
    
- timers
    
- execution history
    

internally.

---

# 🧠 In Your Kafka Design

YOU manually handled:

```text
Payment Failed
 ↓
Publish Retry Event
 ↓
Kafka stores retry request
 ↓
Consumer retries later
```

Kafka was acting as:

- durable retry storage
    
- delayed execution mechanism
    
- workflow coordinator
    

---

# 🚀 In Temporal

Temporal itself handles:

```text
Payment Failed
 ↓
Workflow state persisted
 ↓
Temporal schedules retry
 ↓
Worker retries automatically later
```

NO retry event topic needed.

---

# 🎭 Think Like This

---

# Kafka Approach

You are building:

```text
retry engine
```

yourself.

---

# Temporal Approach

Temporal already IS:

```text
the retry engine
```

---

# 🔥 MOST IMPORTANT DIFFERENCE

With Kafka:

- events are durable
    
- BUT workflow logic is YOUR responsibility
    

With Temporal:

- workflow itself is durable
    

---

# 🚀 Example

Suppose payment service down for 2 hours.

---

# Kafka Version

You need:

- retry topic
    
- retry consumer
    
- retry scheduler
    
- backoff logic
    
- DLT
    
- state tracking
    

---

# Temporal Version

You simply configure:

```java
RetryOptions.newBuilder()
    .setMaximumAttempts(100)
    .build()
```

Temporal persists:

- retry state
    
- next retry time
    
- workflow execution state
    

automatically.

---

# 🎭 What Actually Happens Internally

Suppose:

```text
processPayment()
```

fails.

Temporal records event in workflow history:

```text
PaymentActivity FAILED
Retry scheduled after 5 mins
```

This history is stored durably in Temporal DB.

---

# 🚀 Then Later

Temporal worker automatically re-executes:

```text
processPayment()
```

No Kafka retry event needed.

---

# 🔥 Temporal Replaces These Components

|Traditional System|Temporal Replaces|
|---|---|
|Retry topic|Built-in retry|
|Retry scheduler|Durable timers|
|Retry DB table|Workflow persistence|
|Polling job|Workflow execution|
|State machine|Workflow engine|

---

# 🎭 Full Comparison

---

# Kafka Retry Architecture

```text
Payment Failed
 ↓
Save PENDING
 ↓
Publish Kafka Retry Event
 ↓
Consumer listens
 ↓
Retry later
 ↓
Update DB
```

---

# Temporal Architecture

```text
Payment Failed
 ↓
Temporal persists workflow state
 ↓
Temporal schedules retry
 ↓
Worker retries automatically
 ↓
Workflow continues
```

Much cleaner.

---

# 🧠 But Then Where DOES Kafka Fit?

Excellent question.

Kafka still useful for:

---

# 1️⃣ Business Events

Example:

```text
OrderConfirmedEvent
PaymentCompletedEvent
InventoryReservedEvent
```

These are domain events.

---

# 2️⃣ Analytics/Event Streaming

```text
clickstream
metrics
recommendations
audit logs
```

---

# 3️⃣ Inter-Service Event Distribution

Many consumers interested in same event.

---

# 🚀 Temporal Is NOT Meant For

High-throughput event streaming.

Kafka still better there.

---

# 🎭 Real Enterprise Pattern

Many companies use BOTH:

```text
Temporal → workflow orchestration
Kafka → business event streaming
```

---

# 🚀 Real Production Example

---

# Temporal Workflow

```text
Place Order
 ↓
Retry Payment Until Success
 ↓
Reserve Inventory
 ↓
Send Email
```

---

# Kafka Events

```text
OrderConfirmedEvent
 ↓
Analytics Service
Notification Service
Recommendation Engine
Fraud Detection
```

---

# 🔥 MOST IMPORTANT MENTAL MODEL

---

# Kafka

```text
event transport system
```

---

# Temporal

```text
workflow state machine engine
```

---

# 🧠 Another Important Thing

Temporal retries are:

- durable
    
- exactly coordinated
    
- replayable
    
- observable
    

without you managing:

- offset tracking
    
- retry ordering
    
- consumer coordination
    

---

# 🚨 But Be Careful

Temporal retries are GREAT for:

- workflows
    
- orchestration
    
- business processes
    

NOT ideal for:

- millions/sec streaming pipelines
    
- pure event firehose systems
    

Kafka dominates there.

---

# 🎭 Your Payment Example

Without Temporal:

```text
retry infrastructure = YOUR problem
```

With Temporal:

```text
retry infrastructure = TEMPORAL'S problem
```

Huge difference.

---

# 🎯 Interview-Ready Answer

> In a Kafka-based retry architecture, developers manually implement retry topics, retry consumers, delayed retries, and workflow coordination. Temporal eliminates the need for retry events by persisting workflow execution state internally. When an activity such as payment processing fails, Temporal automatically records the failure, schedules retries durably, and resumes execution later without requiring Kafka retry topics or polling jobs. Kafka is still commonly used alongside Temporal for business event streaming and analytics.