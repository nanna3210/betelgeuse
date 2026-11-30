---
notion_page_id: 3f5db6aa-17a8-81f9-96b6-ce1a1f90a8ca
---
Connecting **MDC (Mapped Diagnostic Context)** with **OpenTelemetry** allows **logs, traces, and spans to be correlated automatically**.

This is a **very important observability pattern used in production microservices**.

---

# 1️⃣ What We Want to Achieve

Goal: When a request happens

- OpenTelemetry generates
    
    - **Trace ID**
        
    - **Span ID**
        

We want those IDs to appear in **logs automatically**.

Example log:

```text
2026-03-17 10:15:22 [traceId=abc123 spanId=456xyz] Payment started
```

Now:

- Logs → searchable
    
- Traces → visible in tracing UI
    
- Both linked together
    

---

# 2️⃣ Architecture Flow

```mermaid
flowchart LR
Client --> SpringBootApp
SpringBootApp --> OpenTelemetry
OpenTelemetry --> TraceContext
TraceContext --> MDC
MDC --> Logger
Logger --> Loki
OpenTelemetry --> Tempo
```

Meaning:

```
Trace ID → MDC → Log
Span ID  → MDC → Log
```

---

# 3️⃣ What MDC Does

`MDC` is a **thread-local map used by logging frameworks**.

Example:

```java
MDC.put("traceId", "abc123");
```

Then log pattern can include:

```
%X{traceId}
```

---

# 4️⃣ How OpenTelemetry Helps

OpenTelemetry automatically stores the **trace context** in the current thread.

You can fetch it using:

```java
Span.current().getSpanContext()
```

---

# 5️⃣ Java Example: Connecting MDC with OpenTelemetry

### Step 1 — Get Trace and Span IDs

```java
import io.opentelemetry.api.trace.Span;
import io.opentelemetry.api.trace.SpanContext;
import org.slf4j.MDC;

public class TraceMdcUtil {

    public static void injectTraceIdsToMDC() {

        SpanContext context = Span.current().getSpanContext();

        if (context.isValid()) {

            MDC.put("traceId", context.getTraceId());
            MDC.put("spanId", context.getSpanId());
        }
    }
}
```

---

### Step 2 — Call It Before Logging

Example inside service:

```java
public void processPayment() {

    TraceMdcUtil.injectTraceIdsToMDC();

    log.info("Payment processing started");
}
```

---

# 6️⃣ Configure Logback Pattern

`logback.xml`

```xml
<pattern>
%d{yyyy-MM-dd HH:mm:ss} 
traceId=%X{traceId} 
spanId=%X{spanId} 
%-5level %logger - %msg%n
</pattern>
```

Output:

```text
2026-03-17 10:20:11 traceId=4bf92f spanId=7f8a9b INFO Payment started
```

---

# 7️⃣ Real Production Flow

Example request:

```
User → API Gateway → Order Service → Payment Service
```

Trace context travels:

```
traceId = 4bf92f
```

Logs:

```
[traceId=4bf92f] Order received
[traceId=4bf92f] Payment initiated
[traceId=4bf92f] Inventory updated
```

Tracing UI:

- Jaeger
    
- Grafana Tempo
    

You click a trace → see spans → open logs → same traceId.

---

# 8️⃣ Even Better Way (Spring Boot)

If using

- Spring Boot 3
    
- OpenTelemetry
    

You usually don't write code manually.

Libraries automatically bridge logs.

Examples:

- `opentelemetry-logback-mdc`
    
- `micrometer-tracing`
    

Spring Boot automatically injects:

```
traceId
spanId
```

into MDC.

---

# 9️⃣ Real Industry Observability Stack

```mermaid
flowchart LR
App --> OpenTelemetrySDK
OpenTelemetrySDK --> OTelCollector
OTelCollector --> Tempo
OTelCollector --> Loki
OTelCollector --> Prometheus
Grafana --> Tempo
Grafana --> Loki
Grafana --> Prometheus
```

Tools used:

- OpenTelemetry
    
- Grafana Loki
    
- Prometheus
    
- Grafana
    

---

# 10️⃣ Real-Time Example

Customer complains:

> Order failed at payment.

Engineer opens Grafana.

Search:

```
traceId = 4bf92f
```

Now they see:

```
Order service logs
Payment service logs
Kafka events
Trace waterfall
```

Everything linked by **traceId in MDC**.

---

# Interview Ready Answer

**MDC is used to attach contextual information like traceId and spanId to logs. OpenTelemetry generates trace and span IDs for distributed tracing, and these IDs are injected into MDC so that logs can be correlated with traces in observability platforms like Grafana, Jaeger, or Loki.**

---

If you'd like, I can also show something **extremely powerful used by senior backend engineers**:

### 🔥 **The complete lifecycle of a request in OpenTelemetry (Span → Context → Propagation → Collector → Backend)**

This explains **how traceId travels across microservices automatically** — one of the most important observability concepts.