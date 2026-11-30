---
notion_page_id: 3f5db6aa-17a8-8166-be64-c70cee01121e
---
**Short answer:**  
**Kafka with Spring Boot is asynchronous by default.**

However, there are places where it can appear synchronous depending on how you write your code. Let's understand it properly.

---

# 1. Traditional REST Communication (Synchronous)

Suppose you have two services.

```
Order Service  ----HTTP----> Payment Service
```

```java
@RestController
public class OrderController {

    @Autowired
    RestTemplate restTemplate;

    @PostMapping("/order")
    public String placeOrder() {

        restTemplate.postForObject(
                "http://payment/pay",
                request,
                String.class);

        return "Order Completed";
    }
}
```

### What happens?

```
Client
   |
   v
Order Service
   |
   |---- waits ---->
   |
Payment Service
   |
   |----response---->
   |
Order Service
   |
Client
```

The Order Service **blocks** until Payment Service responds.

This is synchronous communication.

---

# 2. Kafka Communication (Asynchronous)

Now replace HTTP with Kafka.

```
Order Service
      |
      | publish message
      v
   Kafka Topic
      |
      v
Payment Service
```

Spring Boot Producer

```java
@Autowired
private KafkaTemplate<String, String> kafkaTemplate;

public void placeOrder() {

    kafkaTemplate.send("orders", "Order Created");

    System.out.println("Order API finished");
}
```

Consumer

```java
@KafkaListener(topics = "orders")
public void consume(String message) {

    System.out.println(message);
}
```

---

### Execution

```
Client
   |
Order Service
   |
send()
   |
Kafka
   |
API returns immediately
   |
-----------------------------
Later...
Kafka
   |
Payment Service consumes
```

Notice something important:

The client doesn't wait for Payment Service.

Payment Service may consume

- immediately
    
- after 1 second
    
- after 5 minutes
    

The producer doesn't care.

This is asynchronous communication.

---

# 3. Is `KafkaTemplate.send()` itself synchronous?

Not exactly.

```java
kafkaTemplate.send(topic, message);
```

This method **returns immediately** with a `CompletableFuture`.

```java
CompletableFuture<SendResult<String, String>> future =
        kafkaTemplate.send("orders", order);
```

So Spring Boot says

> "I have handed your message to the Kafka producer. I'll let you know later whether it succeeded."

That is asynchronous.

---

# 4. If you do this...

```java
kafkaTemplate
        .send("orders", order)
        .get();
```

Now `.get()` waits.

```
Producer
   |
send()
   |
wait...
wait...
wait...
Kafka ACK
   |
continue
```

Now you've made it synchronous.

---

# 5. Default Behavior

```
kafkaTemplate.send()
```

returns

```
CompletableFuture<SendResult<K,V>>
```

No waiting.

Producer thread continues.

---

# 6. What happens internally?

Producer thread

```
send()
```

↓

Message goes into an internal Kafka producer buffer.

↓

Background I/O thread sends messages to the broker.

↓

Broker stores message.

↓

Broker sends ACK.

↓

`CompletableFuture` completes.

So even after `send()` returns, the actual network transmission often happens on a background thread.

---

# 7. Consumer Side

Consumer is also asynchronous.

```java
@KafkaListener(topics="orders")
public void consume(String msg){
    ...
}
```

Spring starts dedicated listener container threads.

```
Kafka Broker
      |
      |
Listener Thread
      |
consume()
```

Your REST API thread is completely unrelated.

---

# 8. End-to-End Flow

```
Client
   |
POST /order
   |
Order Service
   |
KafkaTemplate.send()
   |
returns immediately
   |
HTTP Response sent to client
   |
------------------------------
Kafka Broker stores message
   |
Consumer wakes up
   |
Payment Service
   |
Database
```

Everything after the HTTP response can happen independently.

---

# 9. Can Kafka be used synchronously?

Yes, but it defeats much of the purpose of using Kafka.

Example:

```java
SendResult<String, String> result =
        kafkaTemplate.send("orders", order)
                     .get();   // Waits for broker acknowledgment
```

This only waits for the **broker to acknowledge receipt**, **not** for the consumer to process the message.

If you wanted to wait for the consumer to finish processing, you'd need an additional request-response mechanism (for example, a reply topic using Spring Kafka's request-reply support), which is a different pattern.

---

# Summary

|Operation|Synchronous?|Reason|
|---|---|---|
|`RestTemplate.postForObject()`|✅ Yes|Caller waits for response|
|`kafkaTemplate.send()`|❌ No|Returns immediately with a `CompletableFuture`|
|`kafkaTemplate.send().get()`|✅ Yes (to broker ACK)|Caller blocks until Kafka acknowledges the write|
|`@KafkaListener`|❌ No|Runs on separate listener threads and processes messages independently|

### Interview answer

> **Kafka is fundamentally an asynchronous messaging system. In Spring Boot, `KafkaTemplate.send()` is non-blocking and returns a `CompletableFuture`, allowing the producer to continue without waiting. It only becomes synchronous if you explicitly block on the returned future (for example, by calling `.get()`), and even then you're only waiting for the broker's acknowledgment—not for the consumer to process the message.**