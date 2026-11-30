---
notion_page_id: 3f5db6aa-17a8-8126-9ec5-db5adc5ff426
---
The `KafkaTemplate` in Spring Kafka provides both synchronous and asynchronous methods for sending messages. While the underlying Kafka producer is asynchronous by design, Spring offers convenient ways to handle both behaviors.

### ⚙️ Asynchronous Behavior (Default)

By default, `KafkaTemplate` operates asynchronously. All `send` methods return a `ListenableFuture<SendResult>`. The send operation itself is non-blocking, and the future allows you to handle the result when the broker acknowledges receipt.

**Key points for async sending:**
- **Return value**: The `send()` method returns immediately with a `ListenableFuture` object.
- **Non-blocking**: You can continue processing other tasks without waiting for the broker's response.
- **Handling results**: You typically attach a callback to the future using `addCallback()` to define `onSuccess` and `onFailure` actions. This is the recommended and efficient way to confirm delivery or handle errors.
- **Internal batching**: The Kafka producer buffers messages and sends them in batches for performance. This means a message might not be sent to the broker immediately, but remains in a buffer. The `flush()` method can force all buffered messages to be sent immediately.

```java
// Asynchronous send with callback
kafkaTemplate.send("topic", "key", "data")
    .addCallback(new ListenableFutureCallback<SendResult<String, String>>() {
        @Override
        public void onSuccess(SendResult<String, String> result) {
            // Handle success
        }
        @Override
        public void onFailure(Throwable ex) {
            // Handle failure
        }
    });
```

### ⏳ Synchronous Behavior (Blocking)

To send messages synchronously, you can block the current thread until the send operation completes by calling `.get()` on the returned `ListenableFuture`. You can also use the explicit synchronous methods named `syncConvertAndSend` provided by `KafkaTemplate`.

**Key points for sync sending:**
- **Blocking call**: Calling `.get()` on the `ListenableFuture` pauses the thread until a result is received or an exception occurs.
- **Certainty**: This is the only way to be **100% certain** that the message was successfully sent (or failed) at the moment of the call. Many server-side errors, like "UnknownTopicOrPartitionException", will only manifest when the future resolves and are not thrown directly by the `send` method itself.
- **Performance impact**: Blocking on each send can significantly reduce throughput, as it eliminates the benefits of asynchronous batching.

```java
try {
    // Blocking send
    SendResult<String, String> result = kafkaTemplate.send("topic", "key", "data").get();
    // Proceed only if successful
} catch (ExecutionException | InterruptedException e) {
    // Handle the error
}
```

### ⚠️ Handling Exceptions

The way errors are handled is crucial to understanding the distinction:
- **Direct exceptions**: Some client-side errors, like serialization failures, are thrown immediately by the `send` method on the calling thread.
- **Future exceptions**: Most server-side or network-related errors are not thrown directly. They are passed to the `onFailure` callback of the asynchronous future or cause the `.get()` method to throw an `ExecutionException`. You must handle these to detect delivery failures reliably.

### 💡 Choosing Between Sync and Async

Your choice depends on the reliability requirements of your application:

| Approach | Method | Reliability | Performance | Use Case |
| :--- | :--- | :--- | :--- | :--- |
| **Async** | `send()` with `addCallback()` | High (if callback logic handles failures) | High | When maximum throughput is needed and failures can be logged/retried later. |
| **Sync** | `send().get()` | Guaranteed (calling thread blocks for result) | Lower (blocking) | When you must guarantee the message is sent before proceeding, like in an API where the response depends on the send result. |

### 📌 Note on Kafka's Asynchronous Nature

It's important to remember that `KafkaTemplate` is a wrapper around the `KafkaProducer`. The producer itself is asynchronous, sending messages in batches. Even a synchronous `KafkaTemplate` operation ultimately uses the asynchronous producer but just waits for its future to complete.

### 📨 Synchronous Request-Reply Communication

For a different type of synchronous interaction, Spring Kafka offers the `ReplyingKafkaTemplate`. This is not for blocking on a send operation, but for implementing a request-reply pattern over Kafka, where a service sends a request and waits for a response on a separate reply topic.

```java
// Using ReplyingKafkaTemplate for request-reply
RequestReplyFuture<String, NotificationDispatchRequest, NotificationDispatchResponse> future =
    replyingKafkaTemplate.sendAndReceive(new ProducerRecord<>(requestTopic, request));
NotificationDispatchResponse response = future.get().value(); // Waits for response
```
This uses a correlation ID to match the reply to the original request and introduces a timeout to avoid waiting indefinitely for a reply.

I hope this detailed explanation helps you choose the right approach for your use case. If you have a specific scenario in mind (like a high-throughput API or a critical data pipeline), I can offer more tailored advice.


Implementing `KafkaTemplate` with `CompletableFuture` gives you more flexibility and control than the traditional `ListenableFuture`. Spring Kafka's `ListenableFuture` can be easily converted to a `CompletableFuture`, enabling powerful non-blocking patterns.

Here's how to implement all three approaches you mentioned:

## 🔄 Converting ListenableFuture to CompletableFuture

Spring Kafka's `send()` returns `ListenableFuture<SendResult>`. You can convert it to `CompletableFuture`:

```java
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.kafka.support.SendResult;
import org.springframework.util.concurrent.ListenableFuture;
import java.util.concurrent.CompletableFuture;

@Service
public class KafkaProducerService {
    
    @Autowired
    private KafkaTemplate<String, String> kafkaTemplate;
    
    public CompletableFuture<SendResult<String, String>> sendMessageAsync(String topic, String key, String message) {
        ListenableFuture<SendResult<String, String>> listenableFuture = 
            kafkaTemplate.send(topic, key, message);
        
        // Convert ListenableFuture to CompletableFuture
        CompletableFuture<SendResult<String, String>> completableFuture = 
            listenableFuture.toCompletableFuture();
        
        return completableFuture;
    }
}
```

## 1️⃣ Using `CompletableFuture` with Async Callbacks

Instead of `addCallback()`, you can chain `whenComplete()` for handling both success and failure:

```java
@Service
public class KafkaProducerService {
    
    @Autowired
    private KafkaTemplate<String, String> kafkaTemplate;
    
    public void sendMessageWithWhenComplete(String topic, String key, String message) {
        CompletableFuture<SendResult<String, String>> future = 
            kafkaTemplate.send(topic, key, message).toCompletableFuture();
        
        // whenComplete handles both success and failure
        future.whenComplete((result, throwable) -> {
            if (throwable != null) {
                // Handle failure
                System.err.println("Failed to send message: " + throwable.getMessage());
                // Log error, retry, or send to DLQ
            } else {
                // Handle success
                System.out.println("Message sent successfully to " + 
                    result.getRecordMetadata().topic() + 
                    "-" + result.getRecordMetadata().partition() + 
                    " @ " + result.getRecordMetadata().offset());
            }
        });
        
        // Continue processing - non-blocking
        System.out.println("Message sent to Kafka async, continuing...");
    }
}
```

## 2️⃣ Using `join()` for Blocking Synchronous Behavior

`join()` blocks the current thread until the future completes, similar to `get()` but throws an unchecked exception:

```java
@Service
public class KafkaProducerService {
    
    @Autowired
    private KafkaTemplate<String, String> kafkaTemplate;
    
    public SendResult<String, String> sendMessageSynchronous(String topic, String key, String message) {
        // Convert to CompletableFuture
        CompletableFuture<SendResult<String, String>> future = 
            kafkaTemplate.send(topic, key, message).toCompletableFuture();
        
        // join() blocks and returns the result
        // Throws CompletionException (unchecked) on failure
        try {
            SendResult<String, String> result = future.join();
            System.out.println("Sync send completed - Offset: " + 
                result.getRecordMetadata().offset());
            return result;
        } catch (CompletionException e) {
            // Handle failure - exception is wrapped
            System.err.println("Sync send failed: " + e.getCause().getMessage());
            throw new RuntimeException("Failed to send message synchronously", e.getCause());
        }
    }
}
```

## 3️⃣ Combining Multiple Operations with `CompletableFuture`

The real power of `CompletableFuture` is chaining multiple async operations:

```java
@Service
public class KafkaProducerService {
    
    @Autowired
    private KafkaTemplate<String, String> kafkaTemplate;
    
    public void sendAndChain(String topic, String key, String message) {
        CompletableFuture<SendResult<String, String>> future = 
            kafkaTemplate.send(topic, key, message).toCompletableFuture();
        
        // Chain multiple operations
        future
            .thenApply(result -> {
                // 1. Transform after success
                System.out.println("Successfully sent to offset: " + 
                    result.getRecordMetadata().offset());
                return result.getRecordMetadata().offset();
            })
            .thenApply(offset -> {
                // 2. Use the offset to do something else
                System.out.println("Sending confirmation with offset " + offset);
                // Could send another message or update DB
                return "Processed offset " + offset;
            })
            .thenAccept(finalResult -> {
                // 3. Final consumption
                System.out.println("Final result: " + finalResult);
            })
            .exceptionally(throwable -> {
                // 4. Handle any failure in the chain
                System.err.println("Error in chain: " + throwable.getMessage());
                return null;
            });
    }
}
```

## 4️⃣ Sending Multiple Messages in Parallel

You can send multiple messages in parallel using `CompletableFuture.allOf()`:

```java
@Service
public class KafkaProducerService {
    
    @Autowired
    private KafkaTemplate<String, String> kafkaTemplate;
    
    public CompletableFuture<Void> sendMultipleMessages(List<MessageData> messages) {
        // Create a CompletableFuture for each message
        List<CompletableFuture<SendResult<String, String>>> futures = messages.stream()
            .map(msg -> kafkaTemplate.send(msg.getTopic(), msg.getKey(), msg.getPayload())
                .toCompletableFuture())
            .collect(Collectors.toList());
        
        // Wait for all to complete
        CompletableFuture<Void> allFutures = CompletableFuture.allOf(
            futures.toArray(new CompletableFuture[0])
        );
        
        // Optional: Log results after all complete
        allFutures.thenRun(() -> {
            System.out.println("All " + futures.size() + " messages sent successfully!");
        });
        
        // Handle any failures
        allFutures.exceptionally(throwable -> {
            System.err.println("At least one message failed: " + throwable.getMessage());
            return null;
        });
        
        return allFutures;
    }
}
```

## 5️⃣ Setting Timeouts with `CompletableFuture`

Prevent indefinite blocking by adding timeouts:

```java
@Service
public class KafkaProducerService {
    
    @Autowired
    private KafkaTemplate<String, String> kafkaTemplate;
    
    public void sendWithTimeout(String topic, String key, String message) {
        CompletableFuture<SendResult<String, String>> future = 
            kafkaTemplate.send(topic, key, message).toCompletableFuture();
        
        try {
            // Wait max 5 seconds for completion
            SendResult<String, String> result = future
                .orTimeout(5, TimeUnit.SECONDS)
                .join();
            
            System.out.println("Message sent within timeout! Offset: " + 
                result.getRecordMetadata().offset());
                
        } catch (CompletionException e) {
            if (e.getCause() instanceof TimeoutException) {
                System.err.println("Kafka send timed out after 5 seconds!");
            } else {
                System.err.println("Kafka send failed: " + e.getCause().getMessage());
            }
        }
    }
}
```

## 6️⃣ Complete Service Implementation with All Patterns

Here's a complete service combining all approaches:

```java
@Service
@Slf4j
public class KafkaProducerService {
    
    @Autowired
    private KafkaTemplate<String, String> kafkaTemplate;
    
    // Async with whenComplete
    public CompletableFuture<Void> sendAsync(String topic, String key, String message) {
        return kafkaTemplate.send(topic, key, message)
            .toCompletableFuture()
            .whenComplete((result, ex) -> {
                if (ex != null) {
                    log.error("Async send failed: {}", ex.getMessage(), ex);
                } else {
                    log.info("Async send success: offset={}", 
                        result.getRecordMetadata().offset());
                }
            })
            .thenAccept(result -> {}); // Convert to CompletableFuture<Void>
    }
    
    // Sync with join
    public SendResult<String, String> sendSync(String topic, String key, String message) {
        try {
            return kafkaTemplate.send(topic, key, message)
                .toCompletableFuture()
                .join(); // Blocks until done
        } catch (CompletionException e) {
            log.error("Sync send failed: {}", e.getCause().getMessage());
            throw new KafkaSendException("Failed to send message", e.getCause());
        }
    }
    
    // Parallel sends with allOf
    public CompletableFuture<Void> sendBatch(Map<String, String> messages) {
        List<CompletableFuture<SendResult<String, String>>> futures = messages.entrySet()
            .stream()
            .map(entry -> kafkaTemplate.send("topic", entry.getKey(), entry.getValue())
                .toCompletableFuture())
            .collect(Collectors.toList());
        
        return CompletableFuture.allOf(futures.toArray(new CompletableFuture[0]))
            .whenComplete((v, ex) -> {
                if (ex != null) {
                    log.error("Batch send had failures: {}", ex.getMessage());
                } else {
                    log.info("All {} messages sent successfully", futures.size());
                }
            });
    }
}

@ResponseStatus(HttpStatus.INTERNAL_SERVER_ERROR)
class KafkaSendException extends RuntimeException {
    public KafkaSendException(String message, Throwable cause) {
        super(message, cause);
    }
}
```

## 📊 Comparison Table

| Method | Blocking | Exception Type | Use Case |
|--------|----------|----------------|----------|
| `whenComplete()` | ❌ No | Checked in callback | Async with side effects |
| `join()` | ✅ Yes | `CompletionException` (unchecked) | Sync operations, testing |
| `get()` | ✅ Yes | `ExecutionException` (checked) | Sync with checked exceptions |
| `orTimeout().join()` | ✅ Yes (with timeout) | `TimeoutException` wrapped | Timeout-sensitive sync |

## 🔥 Best Practices

1. **Always handle exceptions** - Don't call `join()` without try-catch or use `.exceptionally()`
2. **Use timeouts** - Prevent threads from hanging indefinitely with `.orTimeout()`
3. **Consider throughput** - Use async (`whenComplete`) for high-volume scenarios
4. **Monitor performance** - Sync operations significantly reduce throughput
5. **Return `CompletableFuture` from service methods** - Let the caller decide how to handle it

Would you like me to show you how to integrate this with a REST controller for an end-to-end example?