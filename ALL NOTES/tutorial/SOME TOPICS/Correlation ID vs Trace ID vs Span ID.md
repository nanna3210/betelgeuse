---
notion_page_id: 3f5db6aa-17a8-8157-b55a-ce3171d39b77
---
## Correlation ID vs Trace ID vs Span ID (Distributed Tracing)

In **modern microservices observability**, requests are tracked using a hierarchy of IDs.

```
Correlation ID
      │
      └── Trace ID
             │
             ├── Span ID (service 1)
             ├── Span ID (service 2)
             └── Span ID (service 3)
```

These identifiers help **logs, metrics, and traces connect together**.

---

# 1️⃣ Correlation ID

### What it is

A **request identifier used mainly for logs** to connect log entries across services.

### Example

```
X-Correlation-ID: 8f23e9
```

### Purpose

- Link logs from different services
    
- Debug request flow through log systems (ELK, Loki, Splunk)
    

### Example Logs

```
[CID:8f23e9] Order created
[CID:8f23e9] Payment initiated
[CID:8f23e9] Inventory reserved
```

---

# 2️⃣ Trace ID

### What it is

A **unique identifier for an entire distributed trace**.

A **trace = complete request journey across services**.

```
TraceID: 4bf92f3577b34da6a3ce929d0e0e4736
```

Tools that use Trace ID:

- Jaeger
    
- Zipkin
    
- Grafana Tempo
    

---

### Example Request Flow

```mermaid
flowchart LR
Client --> Gateway
Gateway --> OrderService
OrderService --> PaymentService
PaymentService --> InventoryService
```

All services share the **same Trace ID**.

```
TraceID = abc123
```

---

# 3️⃣ Span ID

### What it is

A **span represents a single operation inside a trace**.

Each service call creates a **new span**.

```
TraceID: abc123
 ├── SpanID: 111 (API Gateway)
 ├── SpanID: 222 (Order Service)
 ├── SpanID: 333 (Payment Service)
 └── SpanID: 444 (Inventory Service)
```

---

### Visual Structure

```mermaid
flowchart TD
Trace[Trace ID: abc123]

Span1[Span: API Gateway]
Span2[Span: Order Service]
Span3[Span: Payment Service]
Span4[Span: Inventory Service]

Trace --> Span1
Span1 --> Span2
Span2 --> Span3
Span3 --> Span4
```

---

# Example Trace in Jaeger

A tracing UI (like Jaeger) shows:

```
TraceID: abc123
│
├─ Gateway span (20 ms)
│
├─ Order Service span (40 ms)
│
├─ Payment Service span (120 ms)
│
└─ Inventory Service span (30 ms)
```

This helps detect **slow services**.

---

# Real-Time Example (E-commerce Order)

User places order:

```
POST /orders
```

Trace information:

```
TraceID: T1
Span1: API Gateway
Span2: Order Service
Span3: Payment Service
Span4: Inventory Service
Span5: Kafka Producer
```

Engineers can see:

```
Payment Service took 2.3 seconds
```

→ Bottleneck identified instantly.

---

# Relationship Between Them

|ID|Scope|Purpose|
|---|---|---|
|Correlation ID|Entire request|Log correlation|
|Trace ID|Distributed request|Tracing visualization|
|Span ID|Individual operation|Measure service performance|

---

# Modern Observability Flow

```mermaid
flowchart LR
Client --> App
App --> OpenTelemetry
OpenTelemetry --> Collector
Collector --> Jaeger
Collector --> Loki
Collector --> Prometheus
```

Tools involved:

- OpenTelemetry
    
- Grafana Loki
    
- Prometheus
    

---

# How Logs + Traces Connect

Example log:

```
timestamp=10:12
trace_id=abc123
span_id=222
service=payment
message="Payment started"
```

Now logs can be linked to the **trace visualization**.

---

# Important Industry Insight

In modern systems:

```
Correlation ID ≈ Trace ID
```

Because tracing frameworks automatically propagate the Trace ID.

So many companies **stop generating separate correlation IDs**.

---

# Interview-Ready Answer

**Trace ID identifies an entire distributed request across services.  
Span ID represents a single operation within that trace.  
Correlation ID is used in logging systems to link logs belonging to the same request, and in many modern systems the Trace ID itself is used as the correlation ID.**

---

✅ If you'd like, I can also show you the **complete OpenTelemetry request lifecycle** (the exact path a request takes from application → collector → Loki/Tempo/Prometheus).  
That architecture is **one of the most asked backend interview topics now.**