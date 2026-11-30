# API Versioning

API versioning is the practice of allowing **different versions of an API to coexist** when you make changes that could break existing clients.

For example, today you have:

```http
GET /orders/123
```

and it returns:

```json
{
  "orderId": "123",
  "status": "PAID"
}
```

Later, you want to change it to:

```json
{
  "id": "123",
  "orderStatus": "PAID",
  "customer": {
    "id": "C101"
  }
}
```

An old mobile app may still expect:

```json
orderId
status
```

If you suddenly change the response, the old app can break.

That's where **API versioning** comes in.

---

# 1. Why do we need API versioning?

Imagine:

```text
                    ORDER SERVICE
                         │
              ┌──────────┴──────────┐
              │                     │
           Mobile App            Web App
           v1 client             v2 client
              │                     │
              ▼                     ▼
           API v1                 API v2
```

You don't necessarily want to force every consumer to upgrade simultaneously.

Instead:

```text
Old clients ──► API v1
New clients ──► API v2
```

This allows you to evolve your API without immediately breaking consumers.

---

# 2. What counts as a breaking change?

Not every API change requires a new version.

### Usually non-breaking

Adding a new optional response field:

```json
{
  "orderId": "123",
  "status": "PAID",
  "restaurantName": "Pizza Palace"
}
```

An old client that only reads:

```text
orderId
status
```

can generally continue working.

Other examples:

- Adding a new endpoint
    
- Adding an optional request field
    
- Adding a new optional response field
    
- Adding a new resource
    

---

### Usually breaking

Changing:

```json
{
  "orderId": "123"
}
```

to:

```json
{
  "id": "123"
}
```

because clients expecting `orderId` break.

Other examples:

```text
Removing a field
Renaming a field
Changing a field's type
Changing the meaning of a field
Changing required request fields
Changing URL semantics
Changing authentication requirements
```

These are situations where a new API version may be appropriate.

---

# 3. The major API versioning approaches

There are four common approaches you'll encounter.

```text
1. URI / URL versioning
2. Query parameter versioning
3. Header versioning
4. Media-type versioning
```

Let's look at each.

---

# 4. URI / URL versioning

Probably the easiest to understand.

```http
GET /api/v1/orders/123
```

and:

```http
GET /api/v2/orders/123
```

The version is explicitly part of the URL.

### Spring Boot

You might have:

```java
@GetMapping("/api/v1/orders/{id}")
public OrderV1Response getOrderV1(
        @PathVariable String id) {
    ...
}
```

and:

```java
@GetMapping("/api/v2/orders/{id}")
public OrderV2Response getOrderV2(
        @PathVariable String id) {
    ...
}
```

So:

```text
/api/v1/orders/123
        │
        └── Version 1

/api/v2/orders/123
        │
        └── Version 2
```

### Advantages

Very easy for:

- developers
    
- API documentation
    
- debugging
    
- logging
    
- browser testing
    

You can literally see the version in the URL.

### Disadvantage

The URL now represents both:

```text
resource + representation/version
```

Some API designers prefer the URL to identify only the resource.

---

# 5. Query parameter versioning

Another approach:

```http
GET /orders/123?version=1
```

and:

```http
GET /orders/123?version=2
```

The resource URL stays:

```text
/orders/123
```

while the version is supplied as a query parameter.

Conceptually:

```text
/orders/123
     │
     └── ?version=2
```

This is easy to implement, but less common than URL or header approaches.

---

# 6. Header versioning

Now we get closer to what you were asking about earlier.

Instead of putting the version in the URL:

```http
GET /orders/123
```

the client sends:

```http
Accept-Version: 1
```

or some custom version header.

For example:

```http
GET /orders/123
Accept-Version: 2
```

The URL remains:

```text
/orders/123
```

and the version is determined from the HTTP headers.

---

# 7. Media-type versioning

This is the approach related to:

```text
application/vnd.api.v1+json
```

The client sends:

```http
GET /orders/123
Accept: application/vnd.api.v1+json
```

For v2:

```http
GET /orders/123
Accept: application/vnd.api.v2+json
```

The important thing is that the version is now part of the **media type**.

For example:

```text
application/vnd.api.v1+json
                         │
                         └── JSON representation
```

and:

```text
application/vnd.api.v2+json
                         │
                         └── JSON representation
```

---

# 8. Why `Accept`?

Remember the difference:

```text
Accept
```

means:

> "What representation do I want back?"

Whereas:

```text
Content-Type
```

means:

> "What representation am I sending?"

For example:

```http
POST /orders
Content-Type: application/vnd.api.v1+json
Accept: application/vnd.api.v2+json
```

This could mean:

> "I'm sending the request using the v1 representation, but I want the response using the v2 representation."

That's why HTTP media types can be useful for API versioning.

---

# 9. Spring Boot example

You could have:

```java
@GetMapping(
    value = "/orders/{id}",
    produces = "application/vnd.api.v1+json"
)
public OrderV1Response getOrderV1(
        @PathVariable String id) {

    return ...;
}
```

and:

```java
@GetMapping(
    value = "/orders/{id}",
    produces = "application/vnd.api.v2+json"
)
public OrderV2Response getOrderV2(
        @PathVariable String id) {

    return ...;
}
```

Now the client sends:

```http
GET /orders/123
Accept: application/vnd.api.v1+json
```

and Spring selects the v1 endpoint.

For v2:

```http
GET /orders/123
Accept: application/vnd.api.v2+json
```

Spring selects v2.

Conceptually:

```text
                         GET /orders/123
                                │
                         Accept header
                                │
                  ┌─────────────┴─────────────┐
                  │                           │
                  ▼                           ▼
       application/vnd.api.v1+json  application/vnd.api.v2+json
                  │                           │
                  ▼                           ▼
            OrderV1Response            OrderV2Response
```

---

# 10. Comparing the approaches

|Approach|Example|Easy to understand|Common|
|---|---|--:|--:|
|URL|`/api/v1/orders`|⭐⭐⭐⭐⭐|⭐⭐⭐⭐⭐|
|Query parameter|`/orders?version=1`|⭐⭐⭐⭐|⭐⭐|
|Custom header|`X-API-Version: 1`|⭐⭐⭐|⭐⭐|
|Media type|`Accept: application/vnd.api.v1+json`|⭐⭐|⭐⭐⭐|

There isn't one universally "correct" approach.

The important thing is **consistency**.

---

# 11. API versioning vs application/domain versioning

This is particularly important for the DDD project you're building.

Suppose you have:

```text
order-domain-core
```

with:

```java
Order
OrderItem
Money
Restaurant
```

You generally **don't want to create**:

```text
OrderV1
OrderV2
OrderV3
```

inside your domain simply because your REST API changed.

Instead:

```text
             REST API
                │
       ┌────────┴────────┐
       ▼                 ▼
 OrderV1Response   OrderV2Response
       │                 │
       └────────┬────────┘
                ▼
       Application Service
                │
                ▼
          Domain Model
                │
                ▼
             Order
```

The API representation can evolve independently from the domain model.

That's an important architectural principle.

---

# 12. In your Order Service

Imagine your current API:

```http
GET /orders/100
```

returns:

```json
{
  "orderId": "100",
  "status": "PAID"
}
```

Then you release V2:

```json
{
  "id": "100",
  "orderStatus": "PAID",
  "restaurant": {
    "id": "R10",
    "name": "Pizza Palace"
  }
}
```

You could have:

```text
                    Order Domain
                         │
                         ▼
                       Order
                         │
               ┌─────────┴─────────┐
               ▼                   ▼
          V1 Mapper             V2 Mapper
               │                   │
               ▼                   ▼
        OrderV1Response      OrderV2Response
```

Both versions can use the **same domain model**.

That's much cleaner than duplicating the domain.

---

# 13. One thing you should NOT do

Don't think:

```text
API v1 = domain v1
API v2 = domain v2
```

These are different concerns.

You might have:

```text
API v1
API v2
API v3
```

while still having:

```text
one Order domain model
```

because the API is simply exposing different representations of the same business concepts.

---

# 14. Versioning is also a lifecycle problem

Creating v2 doesn't mean v1 should live forever.

Typically:

```text
v1 released
   │
   ▼
v2 released
   │
   ▼
v1 deprecated
   │
   ▼
clients migrate
   │
   ▼
v1 retired
```

For example:

```text
2026 ─────── v1
             │
2027 ─────── v1 + v2
                   │
2028 ───────────── v2
```

A mature API should have a **deprecation and migration strategy**, not just create `v2` whenever something changes.

---

# 15. The most important thing to remember

When you see:

```java
produces = "application/vnd.api.v1+json"
```

connect it to API versioning like this:

```text
HTTP request
     │
     │ Accept: application/vnd.api.v1+json
     ▼
Spring MVC
     │
     │ content negotiation
     ▼
V1 representation
     │
     ▼
JSON response
```

Whereas URL versioning is:

```text
GET /api/v1/orders/123
             │
             ▼
        V1 endpoint
```

Both are mechanisms for solving the same fundamental problem:

> **How can I evolve my API without breaking existing consumers?**

For the DDD/Spring Boot order service you're building, I would particularly pay attention to the separation between **API DTOs/versioning → application service → domain model**. That's where API versioning fits naturally into the architecture you're currently studying.