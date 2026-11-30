---
notion_page_id: 3f5db6aa-17a8-8193-82f4-ea64dc5475bf
---
# refactored code 
```java
@RestController  
@RequestMapping ("/orders")  
@RequiredArgsConstructor  
public class OrderController {  
    private final OrderService orderService;  
          
@PostMapping  
    public ResponseEntity<UUID> createOrder(  
          @RequestParam UUID customerId,  
          @RequestParam BigDecimal amount  
    ) {  
       UUID orderId = orderService.createOrder ( customerId , amount );  
       return ResponseEntity  
             .status( HttpStatus.CREATED)  
             .body(orderId);  
    }  
	}
```

```java
@Service  
@RequiredArgsConstructor  
public class OrderService {  
    private final OrderRepository    orderRepository;  
    private final OrderEventProducer orderEventProducer;  
          
      
@Transactional  
    public UUID createOrder( UUID customerId,  
          BigDecimal amount) {  
       Order order = new Order();  
       order.setCustomerId(customerId);  
       order.setAmount(amount);  
       order.setStatus( OrderStatus.CREATED);  
       Order savedOrder = orderRepository.save(order);  
       OrderCreatedEvent event =  
             new OrderCreatedEvent(  
                   savedOrder.getId(),  
                   savedOrder.getCustomerId(),  
                   savedOrder.getAmount()  
             );  
       orderEventProducer.publish(event);  
       return savedOrder.getId();  
    }  
}
```