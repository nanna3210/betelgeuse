---
notion_page_id: 3f5db6aa-17a8-8135-be21-c9dcf7e7c42e
---
Yes — **exactly.** `@ResponseStatus` can be used at the controller level when you want to specify the HTTP status without wrapping the return value in `ResponseEntity`.

But there is an important difference in **flexibility**.

---

## 1. Without `@ResponseStatus`

Suppose:

```java
@PostMapping("/orders")
public ResponseEntity<OrderResponse> createOrder() {

    OrderResponse response = ...;

    return ResponseEntity
            .status(HttpStatus.CREATED)
            .body(response);
}
```

Here `ResponseEntity` controls:

```text
┌─────────────────────────────┐
│ HTTP Response               │
│                             │
│ Status  → 201 CREATED       │
│ Headers → ...               │
│ Body    → OrderResponse     │
└─────────────────────────────┘
```

---

## 2. With `@ResponseStatus`

You can instead do:

```java
@PostMapping("/orders")
@ResponseStatus(HttpStatus.CREATED)
public OrderResponse createOrder() {

    return ...;
}
```

Now Spring does:

```text
@ResponseStatus(CREATED)
        │
        ▼
HTTP 201 Created

OrderResponse
        │
        ▼
HTTP response body
```

So yes, you **don't need `ResponseEntity` just to specify the status code**.

---

# 3. When this is a good choice

If the endpoint **always returns the same status**, `@ResponseStatus` is very clean.

For example:

```java
@PostMapping("/orders")
@ResponseStatus(HttpStatus.CREATED)
public OrderResponse createOrder() {
    return orderService.createOrder();
}
```

Every successful invocation returns:

```http
201 Created
```

Similarly:

```java
@DeleteMapping("/orders/{id}")
@ResponseStatus(HttpStatus.NO_CONTENT)
public void deleteOrder(@PathVariable String id) {
    orderService.deleteOrder(id);
}
```

returns:

```http
204 No Content
```

Very clean.

---

# 4. But `ResponseEntity` can do more

Suppose you need different statuses depending on what happens:

```java
@PostMapping("/orders")
public ResponseEntity<OrderResponse> createOrder() {

    if (...) {
        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(...);
    }

    if (...) {
        return ResponseEntity
                .status(HttpStatus.ACCEPTED)
                .body(...);
    }

    return ResponseEntity
            .badRequest()
            .build();
}
```

Now `@ResponseStatus` isn't suitable because it is **static**.

You can't do:

```java
@ResponseStatus(...)
```

and dynamically change the annotation at runtime.

That's where `ResponseEntity` wins.

---

# 5. `ResponseEntity` also controls headers

For example:

```java
return ResponseEntity
        .status(HttpStatus.CREATED)
        .header("Location", "/orders/123")
        .body(orderResponse);
```

You get:

```http
HTTP/1.1 201 Created
Location: /orders/123

{
    ...
}
```

`@ResponseStatus` only gives you the status.

So think:

```text
@ResponseStatus
     │
     └── HTTP status

ResponseEntity
     │
     ├── HTTP status
     ├── headers
     └── body
```

---

# 6. There's another nice use: custom exceptions

You can even put `@ResponseStatus` directly on an exception:

```java
@ResponseStatus(HttpStatus.NOT_FOUND)
public class OrderNotFoundException extends RuntimeException {

    public OrderNotFoundException(String message) {
        super(message);
    }
}
```

Then:

```java
throw new OrderNotFoundException("Order not found");
```

Spring automatically produces:

```http
404 Not Found
```

This can be convenient, although for a larger application I usually prefer centralized exception handling with `@RestControllerAdvice`, because it gives you a consistent error response structure.

---

# 7. For your Order Service

I'd generally structure your controllers like:

```java
@RestController
@RequestMapping("/orders")
public class OrderController {

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public OrderResponse createOrder(
            @RequestBody CreateOrderRequest request) {

        return orderApplicationService.createOrder(request);
    }

    @GetMapping("/{orderId}")
    public OrderResponse getOrder(
            @PathVariable String orderId) {

        return orderApplicationService.getOrder(orderId);
    }

    @DeleteMapping("/{orderId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deleteOrder(
            @PathVariable String orderId) {

        orderApplicationService.deleteOrder(orderId);
    }
}
```

Notice how we **don't automatically use `ResponseEntity` everywhere**.

Use:

```java
@ResponseStatus
```

when the status is fixed and that's all you need.

Use:

```java
ResponseEntity
```

when you need **dynamic status codes, headers, or more control over the response**.

### Easy rule

> **Fixed status → `@ResponseStatus`**  
> **Dynamic/custom response → `ResponseEntity`**