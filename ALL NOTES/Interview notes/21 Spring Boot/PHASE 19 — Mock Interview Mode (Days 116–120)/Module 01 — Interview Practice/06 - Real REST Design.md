---
notion_page_id: 3f5db6aa-17a8-8161-8da3-da5b433c96db
---
Nanna 🔥 — this is a **VERY important REST API design question**.  
Since you’re building **Spring Boot microservices (booking, payment, registry)**, choosing correctly matters for clean architecture + interviews.

---

# 🎯 Short Answer

There is **NO single “best” option**.

Each is best for a specific scenario.

|Option|Best For|
|---|---|
|Path Variable|Resource identification|
|Request Param|Filtering / Searching / Optional values|
|Request Body|Complex data / Create / Update|
|Request Header|Metadata / Auth / Context info|

Now let’s go deep 👇

---

# 1️⃣ Path Variable

## 📌 What It Is

Used to identify a **specific resource**.

```java
@GetMapping("/bookings/{id}")
public Booking getBooking(@PathVariable Long id)
```

---

## 🧠 When To Use

✔ Fetch specific record  
✔ Delete specific record  
✔ Update specific record  
✔ Hierarchical resources

---

## 🏗 Real Example (Your Booking Service)

```http
GET /bookings/101
DELETE /bookings/101
```

Here `101` identifies the resource.

---

## ❌ When NOT to Use

- For optional values
    
- For filtering
    
- For large data
    

---

# 2️⃣ Request Param

## 📌 What It Is

Used for **filtering, searching, pagination**.

```java
@GetMapping("/bookings")
public List<Booking> getBookings(
    @RequestParam String status,
    @RequestParam int page
)
```

---

## 🧠 When To Use

✔ Filters  
✔ Sorting  
✔ Pagination  
✔ Optional query inputs

---

## 🏗 Real Example

```http
GET /bookings?status=CONFIRMED&page=1
```

Perfect for search APIs.

---

## ❌ When NOT to Use

- For complex JSON
    
- For large data structures
    
- For sensitive information
    

---

# 3️⃣ Request Body (Most Powerful)

## 📌 What It Is

Used to send **complex structured data (JSON/XML)**.

```java
@PostMapping("/bookings")
public Booking createBooking(@RequestBody BookingRequest request)
```

---

## 🧠 When To Use

✔ Create new resource  
✔ Update resource  
✔ Complex data  
✔ Nested objects

---

## 🏗 Real Example (Your System)

```json
POST /bookings
{
  "userId": 1,
  "movieId": 5,
  "seatNumbers": ["A1","A2"],
  "paymentMode": "CARD"
}
```

Cannot send this via path or param.

---

## ❌ When NOT to Use

- For simple filtering
    
- For GET requests (not recommended)
    

---

# 4️⃣ Request Header

## 📌 What It Is

Used for **metadata**, not main data.

```java
@GetMapping("/bookings")
public List<Booking> getBookings(
    @RequestHeader("Authorization") String token
)
```

---

## 🧠 When To Use

✔ Authentication tokens  
✔ Language preference  
✔ Versioning  
✔ Correlation IDs  
✔ Tenant info (multi-tenant apps)

---

## 🏗 Real Example

```http
Authorization: Bearer xxxxx
X-Tenant-ID: india
X-Request-ID: 12345
```

---

# 📊 Comparison Table

|Feature|Path Variable|Request Param|Request Body|Header|
|---|---|---|---|---|
|Identifies resource|✅|❌|❌|❌|
|Filtering|❌|✅|❌|❌|
|Complex JSON|❌|❌|✅|❌|
|Metadata|❌|❌|❌|✅|
|Used in GET|✅|✅|🚫|✅|
|Used in POST|✅|✅|✅|✅|

---

# 🧠 How To Decide (Golden Rule)

Ask yourself:

1. Is this identifying the resource?  
    → Use **Path Variable**
    
2. Is this filtering/searching?  
    → Use **Request Param**
    
3. Is this complex data to create/update?  
    → Use **Request Body**
    
4. Is this metadata/security/context?  
    → Use **Header**
    

---

# 🏗 Real REST Design Example (Full Flow)

### Get booking by ID

```http
GET /bookings/101
```

→ Path Variable

---

### Search bookings

```http
GET /bookings?status=CONFIRMED&page=2
```

→ Request Param

---

### Create booking

```http
POST /bookings
Body: JSON
```

→ Request Body

---

### Auth

```http
Authorization: Bearer token
```

→ Header

---

# 🚨 Common Mistakes

❌ Sending login credentials in query params  
❌ Sending large JSON in query params  
❌ Using header for main business data  
❌ Using body in GET

---

# 🎯 Interview-Ready Answer

> Path variables are used to identify resources. Request parameters are used for filtering and optional query values. Request bodies are used to send complex structured data during create or update operations. Headers are used to send metadata such as authentication tokens or contextual information.

---

# 🔥 Advanced (Microservices Insight)

In distributed systems:

- Path → resource routing
    
- Params → cache-friendly filtering
    
- Body → business logic
    
- Headers → tracing (e.g., X-Request-ID)
    

Very important when using:

- API Gateway
    
- Feign clients
    
- Kafka correlation IDs
    

---

# 🧠 Common & Tricky Interview Questions

1. Can we use @RequestBody in GET?
    
2. Which is more secure: param or header?
    
3. Can we mix path + param?
    
4. Why shouldn’t sensitive data go in URL?
    
5. What is idempotency and how does it relate?
    
6. REST best practice for filtering?
    

---

If you want next:

- 🔥 REST API Design Masterclass
    
- 🔥 Idempotency deep dive
    
- 🔥 HTTP methods explained properly
    
- 🔥 Versioning strategies (header vs URL)
    

Tell me what we unlock next 😎