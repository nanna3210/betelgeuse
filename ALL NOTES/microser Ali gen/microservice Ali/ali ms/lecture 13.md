---
notion_page_id: 3f5db6aa-17a8-8160-8740-e6f2b04fd48d
---
Yes — **in this particular class, `@RestControllerAdvice` is actually cleaner** if all your exception handlers are returning REST/JSON responses.

Let's break down all three questions.

---

# 1. `@ControllerAdvice` vs `@RestControllerAdvice`

Your current code:

```java
@Slf4j
@ControllerAdvice
public class GlobalExceptionHandler {

    @ResponseBody
    @ExceptionHandler(Exception.class)
    @ResponseStatus(HttpStatus.INTERNAL_SERVER_ERROR)
    public ErrorDTO handleException(Exception exception) {

        log.error(exception.getMessage(), exception);

        return ErrorDTO.builder()
                .code(HttpStatus.INTERNAL_SERVER_ERROR.getReasonPhrase())
                .message("Unexpected error!")
                .build();
    }
}
```

You could write:

```java
@Slf4j
@RestControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(Exception.class)
    @ResponseStatus(HttpStatus.INTERNAL_SERVER_ERROR)
    public ErrorDTO handleException(Exception exception) {

        log.error(exception.getMessage(), exception);

        return ErrorDTO.builder()
                .code(HttpStatus.INTERNAL_SERVER_ERROR.getReasonPhrase())
                .message("Unexpected error!")
                .build();
    }
}
```

And yes, **this is generally preferable for a REST API**.

---

# 2. Why does `@RestControllerAdvice` remove `@ResponseBody`?

Because:

```java
@RestControllerAdvice
```

is essentially a combination of:

```java
@ControllerAdvice
@ResponseBody
```

Conceptually:

```text
@RestControllerAdvice
        │
        ├── @ControllerAdvice
        │
        └── @ResponseBody
```

So with:

```java
@RestControllerAdvice
```

Spring understands:

> "The methods in this advice return data that should go into the HTTP response body."

Therefore:

```java
@ExceptionHandler(Exception.class)
public ErrorDTO handleException(Exception exception) {
    return ...;
}
```

causes Spring to serialize:

```java
ErrorDTO
```

into JSON.

For example:

```json
{
  "code": "Internal Server Error",
  "message": "Unexpected error!"
}
```

---

# 3. What happens with only `@ControllerAdvice`?

`@ControllerAdvice` itself does **not** mean:

> "Return this object as JSON."

It provides global controller-level behavior.

So:

```java
@ControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(Exception.class)
    public ErrorDTO handleException(Exception exception) {
        return ...;
    }
}
```

Spring may interpret the returned value as something to use for **view resolution** rather than as a response body.

That's why you had:

```java
@ResponseBody
```

You were explicitly saying:

> "Don't treat this returned object as a view. Put it into the HTTP response body."

---

# 4. So these two are effectively equivalent

### Option A

```java
@ControllerAdvice
public class GlobalExceptionHandler {

    @ResponseBody
    @ExceptionHandler(Exception.class)
    public ErrorDTO handleException(Exception exception) {
        return ...;
    }
}
```

### Option B

```java
@RestControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(Exception.class)
    public ErrorDTO handleException(Exception exception) {
        return ...;
    }
}
```

For a REST API, I would normally choose **Option B**.

---

# 5. Now the important part: `@ResponseStatus`

You have:

```java
@ResponseStatus(HttpStatus.INTERNAL_SERVER_ERROR)
```

This is doing something completely different.

It does **not** control whether the response is JSON.

It controls the **HTTP status code**.

Without it, your response could potentially be:

```http
HTTP/1.1 200 OK
```

with:

```json
{
  "code": "Internal Server Error",
  "message": "Unexpected error!"
}
```

That would be terrible API behavior.

You're saying:

> "An exception occurred, therefore this HTTP request failed."

So you want:

```http
HTTP/1.1 500 Internal Server Error
Content-Type: application/json
```

with:

```json
{
  "code": "Internal Server Error",
  "message": "Unexpected error!"
}
```

---

# 6. Think of the three annotations as solving three different problems

This is the easiest way to remember it:

```text
@RestControllerAdvice
        │
        ▼
"These are global REST exception handlers."
        │
        ▼
Return value becomes HTTP response body
```

Then:

```text
@ResponseStatus(500)
        │
        ▼
"What HTTP status should the response have?"
```

And:

```text
@ExceptionHandler(Exception.class)
        │
        ▼
"Which exception should this method handle?"
```

So:

```java
@RestControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(Exception.class)
    @ResponseStatus(HttpStatus.INTERNAL_SERVER_ERROR)
    public ErrorDTO handleException(Exception exception) {
        ...
    }
}
```

means:

> **For any unhandled `Exception`, execute this method, return the `ErrorDTO` as the response body, and return HTTP 500.**

---

# 7. What does Spring actually do?

Suppose your controller does:

```java
@GetMapping("/orders/{id}")
public OrderResponse getOrder(...) {

    throw new RuntimeException("Database connection failed");
}
```

Normally:

```text
Client
  │
  │ GET /orders/123
  ▼
OrderController
  │
  │ RuntimeException
  ▼
Spring exception handling
  │
  ▼
GlobalExceptionHandler
  │
  │ handleException(exception)
  ▼
ErrorDTO
```

Your handler returns:

```java
ErrorDTO
```

Spring's HTTP message conversion then serializes it:

```json
{
    "code": "Internal Server Error",
    "message": "Unexpected error!"
}
```

And:

```java
@ResponseStatus(HttpStatus.INTERNAL_SERVER_ERROR)
```

causes:

```http
500 Internal Server Error
```

So the final response is:

```http
HTTP/1.1 500 Internal Server Error
Content-Type: application/json
```

```json
{
    "code": "Internal Server Error",
    "message": "Unexpected error!"
}
```

---

# 8. Could you remove `@ResponseStatus` too?

**Yes, but then you need another way to specify the status.**

A common alternative is to return `ResponseEntity<ErrorDTO>`:

```java
@RestControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(Exception.class)
    public ResponseEntity<ErrorDTO> handleException(Exception exception) {

        ErrorDTO error = ErrorDTO.builder()
                .code(HttpStatus.INTERNAL_SERVER_ERROR.getReasonPhrase())
                .message("Unexpected error!")
                .build();

        return ResponseEntity
                .status(HttpStatus.INTERNAL_SERVER_ERROR)
                .body(error);
    }
}
```

Now the status is explicitly part of the return value.

Conceptually:

```text
ResponseEntity
      │
      ├── HTTP status
      │      └── 500
      │
      └── body
             └── ErrorDTO
```

---

# 9. Which style should you use?

For your Spring Boot REST API, I'd be comfortable with either:

### Simple

```java
@RestControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(Exception.class)
    @ResponseStatus(HttpStatus.INTERNAL_SERVER_ERROR)
    public ErrorDTO handleException(Exception exception) {
        ...
    }
}
```

### More flexible

```java
@RestControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(Exception.class)
    public ResponseEntity<ErrorDTO> handleException(Exception exception) {
        ...
    }
}
```

I generally prefer `ResponseEntity` once you have **multiple exception types with different status codes**:

```text
OrderNotFoundException  → 404
InvalidOrderException   → 400
UnauthorizedException   → 401
ForbiddenException      → 403
Exception               → 500
```

because the handler itself makes the status very explicit.

---

## One final distinction worth remembering

Don't mix up these concepts:

|Annotation|Purpose|
|---|---|
|`@ControllerAdvice`|Global controller exception/advice mechanism|
|`@RestControllerAdvice`|`@ControllerAdvice` + response-body behavior|
|`@ResponseBody`|Put returned object into HTTP response body|
|`@ExceptionHandler`|Specifies which exception a method handles|
|`@ResponseStatus`|Specifies HTTP status code|
|`ResponseEntity`|Lets you explicitly control status, headers, and body|

So your instinct is correct:

```java
@ControllerAdvice
@ResponseBody
```

can be simplified to:

```java
@RestControllerAdvice
```

for a REST-only exception handler. **But `@ResponseStatus` is solving a completely separate problem, so you normally keep it (or replace it with `ResponseEntity`).**