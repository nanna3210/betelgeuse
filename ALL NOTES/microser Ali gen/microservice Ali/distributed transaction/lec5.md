---
notion_page_id: 3f5db6aa-17a8-81f1-b9ab-d6156611e31f
---
# code

```java
spring:  
  
  application:  
    name: payment-service  
  
  kafka:  
    bootstrap-servers: localhost:9092  
  
    consumer:  
      group-id: payment-service  
  
      key-deserializer: org.apache.kafka.common.serialization.StringDeserializer  
  
      value-deserializer: org.springframework.kafka.support.serializer.JacksonJsonDeserializer  
      properties:  
        spring.json.trusted.packages: com.example.nanna  
        spring.json.value.default.type: com.example.nanna.events.OrderCreatedEvent  
server:  
  port: 8081
```

```java
spring:  
  
  application:  
    name: order-service  
  
  kafka:  
    bootstrap-servers: localhost:9092  
  
    producer:  
      key-serializer: org.apache.kafka.common.serialization.StringSerializer  
      value-serializer: org.springframework.kafka.support.serializer.JacksonJsonSerializer  
  
      acks: all  
  
      properties:  
        enable.idempotence: true  
        max.in.flight.requests.per.connection: 5
```


```java 
  
@Service  
@RequiredArgsConstructor  
public class OrderService {  
    private final OrderEventProducer orderEventProducer;  
    public void createOrder() {  
       UUID orderId = UUID.randomUUID();  
       UUID customerId = UUID.randomUUID();  
       OrderCreatedEvent event =  
             new OrderCreatedEvent(  
                   orderId,  
                   customerId,  
                   BigDecimal.valueOf(1500)  
             );  
       orderEventProducer.publish(event);  
    }  
}
```

```java
@Component  
@RequiredArgsConstructor  
public class OrderEventProducer {  
    private final KafkaTemplate <String, OrderCreatedEvent > kafkaTemplate;  
    public CompletableFuture < SendResult <String, OrderCreatedEvent> > publish(  
          OrderCreatedEvent event  
    ) {  
       return kafkaTemplate.send(  
             "order-events",  
             event.orderId().toString(),  
             event  
       );  
    }  
}
```

```java
@RestController  
@RequestMapping ("/orders")  
@RequiredArgsConstructor  
public class OrderController {  
    private final OrderService orderService;  
    @PostMapping  
    public ResponseEntity <Void> createOrder() {  
       orderService.createOrder();  
       return ResponseEntity.accepted().build();  
    }  
}
```

```java
  
public record OrderCreatedEvent(  
       UUID orderId,  
       UUID customerId,  
       BigDecimal amount  
) {  
}
```

# in payment service 
```java 
  
@Component  
@Slf4j  
public class OrderEventConsumer {  
    @KafkaListener (  
          topics = "order-events",  
          groupId = "payment-service"  
    )  
    public void consume( OrderCreatedEvent event) {  
       log.info(  
             "Received OrderCreatedEvent: orderId={}, customerId={}, amount={}",  
             event.orderId(),  
             event.customerId(),  
             event.amount()  
       );  
       // Later:  
       // process payment    }  
}
```