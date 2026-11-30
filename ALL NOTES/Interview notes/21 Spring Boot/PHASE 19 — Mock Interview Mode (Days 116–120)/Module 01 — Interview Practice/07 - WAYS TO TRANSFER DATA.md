---
notion_page_id: 3f5db6aa-17a8-8125-932a-d5c55602ddb7
---
Nanna 🔥 since you're building **Spring Boot microservices**, let’s go beyond:

- Path Variable
    
- Request Param
    
- Request Body
    
- Request Header
    

There are **many other ways** to send data in web systems.

---

# 🌍 Complete Ways to Send Data in Web Applications

We’ll cover:

1. Cookies
    
2. Form Data (x-www-form-urlencoded / multipart)
    
3. Matrix Variables
    
4. Session
    
5. WebSocket Messages
    
6. File Upload
    
7. Message Queue (Kafka/RabbitMQ)
    
8. gRPC
    
9. GraphQL
    

---

# 1️⃣ Cookies

Used to store small client-side data.

### 📌 Example

```http
Set-Cookie: sessionId=abc123
```

### 🧠 Used For

- Session tracking
    
- Remember login
    
- Preferences
    

---

### 🧩 Mermaid Flow

```mermaid
sequenceDiagram
    participant Client
    participant Server

    Client->>Server: Login Request
    Server-->>Client: Set-Cookie: sessionId=abc123
    Client->>Server: Next Request (Cookie sent automatically)
```

---

# 2️⃣ Form Data

### 🔹 application/x-www-form-urlencoded

Used in simple HTML forms.

```http
username=nanna&password=123
```

### 🔹 multipart/form-data

Used for file upload.

---

### 🧩 Mermaid

```mermaid
sequenceDiagram
    participant Browser
    participant Server

    Browser->>Server: POST form data
    Server-->>Browser: Response
```

---

# 3️⃣ Matrix Variables (Rare but Exists)

```java
@GetMapping("/cars;color=red;year=2020")
```

Used inside path segments.

---

# 4️⃣ Session (Server Side Storage)

Instead of sending data each time:

Server stores data in memory or Redis.

```mermaid
sequenceDiagram
    participant Client
    participant Server
    participant Redis

    Client->>Server: Login
    Server->>Redis: Store session
    Server-->>Client: sessionId
    Client->>Server: Request + sessionId
    Server->>Redis: Fetch session
```

---

# 5️⃣ WebSocket

Real-time bi-directional communication.

Used in:

- Chat apps
    
- Live booking status
    
- Notifications
    

```mermaid
sequenceDiagram
    participant Client
    participant Server

    Client->>Server: WebSocket handshake
    Server-->>Client: Connection established
    Client-->>Server: Send live message
    Server-->>Client: Push response
```

---

# 6️⃣ File Upload

```java
@PostMapping("/upload")
public void upload(@RequestParam MultipartFile file)
```

Used in:

- Profile pictures
    
- Documents
    
- Media systems
    

---

# 7️⃣ Message Queue (Kafka)

Since you're working with Kafka 🔥

Instead of HTTP:

```java
kafkaTemplate.send("booking-topic", bookingData);
```

---

### 🧩 Mermaid (Microservice Communication)

```mermaid
sequenceDiagram
    participant BookingService
    participant Kafka
    participant PaymentService

    BookingService->>Kafka: Publish Booking Event
    Kafka-->>PaymentService: Consume Event
```

Used for:

- Async communication
    
- Event-driven systems
    
- High scalability
    

---

# 8️⃣ gRPC

Binary protocol using HTTP/2.

Faster than REST.

Used in:

- Internal microservices
    
- High-performance systems
    

```mermaid
sequenceDiagram
    participant ServiceA
    participant ServiceB

    ServiceA->>ServiceB: gRPC Call (binary)
    ServiceB-->>ServiceA: Response
```

---

# 9️⃣ GraphQL

Instead of multiple endpoints:

```graphql
query {
  booking(id: 1) {
    user {
      name
    }
  }
}
```

Client controls what data to fetch.

---

# 📊 Complete Architecture View

```mermaid
flowchart LR
    A[Client] -->|URL| B[Path Variable]
    A -->|Query| C[Request Param]
    A -->|JSON| D[Request Body]
    A -->|Metadata| E[Header]
    A -->|Cookie| F[Cookie]
    A -->|Form| G[Form Data]
    A -->|WebSocket| H[WebSocket]
    A -->|Binary| I[gRPC]
    A -->|Event| J[Kafka]
```

---

# 🎯 How To Choose?

|Scenario|Best Option|
|---|---|
|Identify resource|Path|
|Filter/search|Param|
|Create/update|Body|
|Authentication|Header|
|Session tracking|Cookie|
|File upload|Multipart|
|Async communication|Kafka|
|Real-time|WebSocket|
|Internal microservices|gRPC|
|Flexible queries|GraphQL|

---

# 🔥 In Your System (Recommended)

For your booking microservices:

- REST → Main APIs
    
- Headers → Auth + tracing
    
- Kafka → Booking → Payment async
    
- Multipart → User documents
    
- WebSocket → Live seat updates (future feature)
    

---

# 🧠 Interview-Ready Answer

> Besides path variables, request parameters, headers, and body, data can also be sent using cookies, form-data, sessions, WebSockets, message queues like Kafka, gRPC, and GraphQL. The choice depends on whether communication is synchronous, asynchronous, real-time, internal service-to-service, or client-server.

---

If you want next:

- 🔥 REST vs gRPC vs GraphQL comparison
    
- 🔥 Sync vs Async architecture
    
- 🔥 Designing a scalable booking API
    
- 🔥 API Gateway deep dive
    

What do we unlock next, architect? 😎