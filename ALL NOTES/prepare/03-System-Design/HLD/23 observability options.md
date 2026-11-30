---
notion_page_id: 3f5db6aa-17a8-8191-a8c6-f5c4fd1f69c2
---
Perfect 👍 Let’s structure this in a **decision-oriented guide** so you can see:

- **What you need (logs, metrics, traces)**
    
- **Which tool solves it**
    
- **What alternatives exist**
    
- **When to use which**
    

---

# 🧭 Observability Guide for Microservices

## 1. **Logs (What happened?)**

👉 Purpose: Debugging, error investigation, request history.

- **Tool options:**
    
    - **Grafana Loki + Promtail** → lightweight, cloud-native, good if you’re already on Grafana.
        
    - **ELK (Elasticsearch + Logstash + Kibana)** → powerful search, mature ecosystem, heavier infra.
        
    - **Splunk** → enterprise, costly but feature-rich.
        

🔀 **Alternatives:**

- Loki vs ELK vs Splunk = _choose one centralized log solution_.
    
- If you’re a startup → Loki (lightweight).
    
- If enterprise → Splunk or ELK.
    

⏳ **When to use:**

- From day 1 in microservices (otherwise logs get lost across containers).
    

---

## 2. **Metrics (How much, how often?)**

👉 Purpose: System health, performance, capacity planning.

- **Inside microservices:**
    
    - **Micrometer** → abstraction library in Spring Boot.
        
- **Collection + Visualization:**
    
    - **Prometheus + Grafana** → open-source, most common.
        
    - **Splunk APM, Datadog, New Relic** → commercial.
        

🔀 **Alternatives:**

- Prometheus vs Splunk APM vs Datadog.
    
- Micrometer is standard for JVM apps, then choose a backend.
    

⏳ **When to use:**

- Early stage for monitoring service health.
    
- Needed before scaling (alerts, dashboards).
    

---

## 3. **Traces (Where did the request go?)**

👉 Purpose: Follow a request across microservices (REST, gRPC, Kafka).

- **Tool options:**
    
    - **Zipkin** → simple, lightweight.
        
    - **Jaeger** → CNCF standard, better for scale.
        
    - **Tempo (Grafana)** → integrates well with Loki + Grafana.
        
    - **Splunk APM** → commercial, advanced analytics.
        

🔀 **Alternatives:**

- Zipkin (simple POC) → Jaeger (standard) → Tempo (Grafana-native).
    

⏳ **When to use:**

- As soon as you have >2 microservices.
    
- Critical for debugging latency & bottlenecks.
    

---

## 4. **Context Propagation (Keep IDs across async calls)**

👉 Purpose: Ensure logs, metrics, and traces **are linked**.

- **Tools/Libraries:**
    
    - **Spring Cloud Sleuth (legacy)** → used in Spring Boot ≤2.x.
        
    - **Micrometer Tracing + OpenTelemetry (modern)** → standard.
        
- Works with: WebClient, Kafka, gRPC, Feign.
    

⏳ **When to use:**

- Always in distributed systems (without it, you can’t connect logs & traces).
    

---

## 5. **Correlation ID (Business context)**

👉 Purpose: Track business flows (e.g., `orderId=1234`) in addition to technical traceId.

- Injected at API Gateway or first service.
    
- Added into logs + propagated across services.
    

⏳ **When to use:**

- From the start → makes logs/traces meaningful for business.
    

---

## 6. **Log → Trace → Metrics Navigation**

👉 Purpose: Unified observability.

- **Grafana stack (Loki + Prometheus + Tempo + Grafana)** → free, open-source, tightly integrated.
    
- **Splunk APM (logs + metrics + traces)** → enterprise all-in-one.
    

---

# 🔀 Tool Map by Function

|Function|Open Source Choice|Enterprise Choice|When to Use|
|---|---|---|---|
|**Logs**|Loki + Promtail + Grafana|ELK, Splunk|Always (day 1)|
|**Metrics**|Micrometer + Prometheus + Grafana|Splunk APM, Datadog|Early stage (monitoring health)|
|**Traces**|Zipkin / Jaeger / Tempo|Splunk APM, New Relic|After 2+ microservices|
|**Context Propagation**|Micrometer Tracing + OTel|Splunk APM built-in|Always in async flows|
|**Correlation ID**|Custom header (X-Correlation-Id)|Same|Always (business tracking)|

---

## 🚦 Recommended Path for You

- If you want **lightweight, open-source, Kubernetes-friendly stack** →  
    **Loki + Prometheus + Tempo + Grafana + Micrometer + OpenTelemetry**.
    
- If you are in **enterprise with budget** →  
    **Splunk APM (logs + metrics + traces)** or **Datadog** → less infra work, more $$$.
    

---

Would you like me to now **draw a layered architecture diagram** showing:  
**(Requests → Logging → Metrics → Tracing → Grafana/Splunk dashboards)** with arrows showing when each tool kicks in?