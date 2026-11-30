---
notion_page_id: 3f5db6aa-17a8-8167-8dd9-c1a40204cf25
---

Great question 🔥

At its core, **distributed tracing** is built on **three key components**:

---

### 1️⃣ **Trace**

- A **trace** represents the _entire journey of a request_ as it flows through multiple services.
    
- Example: A user clicks “Book Ticket” → request goes through `API Gateway → Booking Service → Payment Service → Notification Service`.
    
- All of this together is **one trace**.
    

---

### 2️⃣ **Span**

- A **span** is a single unit of work within a trace.
    
- Each service call, DB query, or external API request becomes a **span**.
    
- Spans contain metadata like operation name, start time, duration, and tags.
    
- Example:
    
    - `BookingService.saveBooking()` → one span
        
    - `PaymentService.chargeCard()` → another span
        

---

### 3️⃣ **Context Propagation**

- Mechanism that ensures trace and span information **travels across service boundaries**.
    
- Uses **trace IDs and span IDs** passed in headers (e.g., `traceparent`, `b3`, `x-amzn-trace-id`).
    
- Without context propagation, every service would log separately and you couldn’t **reconstruct the full request flow**.
    

---

✅ **In short:**

- **Trace** → The whole request flow
    
- **Span** → A single operation in that flow
    
- **Context Propagation** → The glue that links spans across services
    

---

👉 Nanna, would you like me to also give you a **real example with Spring Boot + Sleuth/OTel headers** so you can see how trace IDs actually propagate between microservices?