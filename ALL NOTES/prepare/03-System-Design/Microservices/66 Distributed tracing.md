---
notion_page_id: 3f5db6aa-17a8-813d-8d8e-e1941aacc00b
---
Great question 👍.  
Distributed tracing is one of the **most critical observability techniques** in microservices, since each request may pass through dozens of services, and we need to trace it end-to-end.

Here are the **main ways to achieve distributed tracing in microservices**:

---

## 1. **Using OpenTelemetry (OTel)**

- **What it is**: An open-source CNCF project that provides standardized APIs and SDKs for collecting traces, metrics, and logs.
    
- **How it works**:
    
    - Injects **trace IDs** into requests (usually via HTTP headers).
        
    - Each microservice propagates these IDs when calling other services.
        
    - Collects spans from services and exports them to a backend like **Jaeger, Zipkin, Tempo, or Datadog**.
        
- **Why important**: OpenTelemetry is becoming the industry standard and supports multiple backends.
    

---

## 2. **Using Jaeger**

- **What it is**: A CNCF project originally by Uber, designed for end-to-end distributed tracing.
    
- **How it works**:
    
    - Services instrumented with tracing libraries (e.g., OpenTelemetry, OpenTracing) report spans to Jaeger.
        
    - Jaeger backend stores and visualizes the request flow (trace).
        
- **Use case**: Helps identify latency bottlenecks and service dependencies.
    

---

## 3. **Using Zipkin**

- **What it is**: A distributed tracing system created by Twitter.
    
- **How it works**:
    
    - Uses instrumentation libraries to collect trace data.
        
    - Propagates context using **B3 headers** (`X-B3-TraceId`, `X-B3-SpanId`, etc.).
        
    - Stores traces and provides a UI to visualize request paths.
        
- **Why useful**: Lightweight and simpler than Jaeger; good for smaller systems.
    

---

## 4. **Using Service Mesh (Istio / Linkerd / Consul)**

- **What it is**: A sidecar-based infrastructure layer for service-to-service communication.
    
- **How it helps**:
    
    - Automatically injects **trace headers** into requests without changing service code.
        
    - Works with tracing backends like **Jaeger, Zipkin, Tempo**.
        
- **Best for**: Teams that don’t want to add tracing code manually in services.
    

---

## 5. **Spring Cloud Sleuth (Java/Spring Boot ecosystem)**

- **What it is**: A Spring project for distributed tracing.
    
- **How it works**:
    
    - Auto-instruments Spring Boot apps.
        
    - Propagates trace IDs and span IDs across services.
        
    - Can export traces to Zipkin/Jaeger/OpenTelemetry.
        
- **Why useful**: Minimal effort for Spring microservices.
    

---

## 6. **Commercial Tools**

- **Examples**: Datadog APM, New Relic, Dynatrace, AWS X-Ray, Azure Application Insights.
    
- **How they help**:
    
    - Provide turnkey tracing, metrics, and logs in one platform.
        
    - Add advanced analytics, AI-driven anomaly detection, and alerts.
        
- **Use case**: Enterprise-scale monitoring with less setup effort.
    

---

✅ **Critical Sections to Deep Dive** if you study this topic:

1. **Trace context propagation** → how trace IDs are injected and passed across services.
    
2. **Span lifecycle** → parent/child spans, latency breakdown.
    
3. **Sampling strategies** → head-based vs tail-based sampling.
    
4. **Storage backends** → how traces are stored, queried, and visualized.
    
5. **Overhead & performance impact** → balancing observability with system performance.
    

---

👉 Nanna, do you want me to create a **step-by-step example (Spring Boot microservices + Sleuth + Zipkin/Jaeger)** to show how distributed tracing actually works in practice?

Exactly 👍 — the five approaches I listed (OpenTelemetry, Jaeger, Zipkin, Service Mesh, Spring Cloud Sleuth, and commercial APMs) are **not all used together**, they’re more like **alternatives or complementary layers**, depending on your stack and needs.

Here’s how they relate:

---

### 🔹 1. **OpenTelemetry (OTel)**

- Think of it as the **standard instrumentation framework**.
    
- It doesn’t store traces itself → it exports to a backend (Jaeger, Zipkin, Tempo, Datadog, etc.).
    
- ✅ Use OTel if you want vendor-neutral tracing.
    

---

### 🔹 2. **Jaeger**

- A **backend + UI** for storing and visualizing traces.
    
- Needs traces to be **collected** by OTel, Sleuth, or service mesh.
    
- ✅ Use Jaeger when you want a strong open-source visualization tool.
    

---

### 🔹 3. **Zipkin**

- Similar to Jaeger → backend + UI.
    
- Lighter weight but older; uses **B3 headers** by default.
    
- ✅ Use Zipkin when you want simplicity and minimal setup.
    

---

### 🔹 4. **Service Mesh (Istio, Linkerd, Consul)**

- Provides **automatic tracing context propagation** without modifying service code.
    
- Still needs a backend like **Jaeger/Zipkin/Tempo** to store traces.
    
- ✅ Use a service mesh if you already use it for traffic management/security and want tracing with less code instrumentation.
    

---

### 🔹 5. **Spring Cloud Sleuth** (specific to Spring Boot)

- Provides **automatic instrumentation for Spring Boot apps**.
    
- Can export traces to Zipkin/Jaeger/OpenTelemetry.
    
- ✅ Use Sleuth if you’re in the Spring ecosystem.
    

---

### 🔹 6. **Commercial APMs (Datadog, New Relic, Dynatrace, AWS X-Ray, etc.)**

- These are **all-in-one solutions** (instrumentation + backend + UI).
    
- ✅ Use if you want enterprise-level features and don’t mind cost/vendor lock-in.
    

---

📌 So the stack usually looks like this:

- **Instrumentation**: OpenTelemetry OR Sleuth OR service mesh
    
- **Backend**: Jaeger OR Zipkin OR commercial APM
    
- **Visualization/UI**: Provided by Jaeger, Zipkin, or APM dashboard
    

---

👉 Would you like me to **map them into a decision table** (e.g., when to choose which) so it’s crystal clear which tool you’d pick in different scenarios?


Great question 👌 — if we look at **real-world adoption, industry demand, and community backing** (2025 trends), the ranking of distributed tracing tools/approaches would be roughly:

---

## 🔥 Popularity & Demand Ranking (2025)

### 1️⃣ **OpenTelemetry (OTel)** – 🚀 Hottest & Standardized

- The **CNCF standard** → everyone’s moving towards OTel.
    
- Supported by cloud providers (AWS, GCP, Azure) and commercial APMs.
    
- Fastest growing, most in-demand skill for tracing/observability.
    

---

### 2️⃣ **Commercial APMs (Datadog, Dynatrace, New Relic, AWS X-Ray)**

- Enterprises pay big for end-to-end monitoring.
    
- Huge demand in **enterprise jobs**.
    
- Often built **on top of OpenTelemetry** internally.
    

---

### 3️⃣ **Jaeger**

- CNCF project, battle-tested, widely used with Kubernetes.
    
- Big in companies running **self-hosted observability stacks**.
    
- Still highly demanded because of its integration with OTel.
    

---

### 4️⃣ **Zipkin**

- Still relevant but **declining in popularity**.
    
- Many old Spring Boot microservices used it (via Sleuth).
    
- Today, most teams migrate to Jaeger/OTel.
    

---

### 5️⃣ **Spring Cloud Sleuth**

- Once very popular in Spring Boot world.
    
- But now **deprecated in favor of Micrometer Tracing + OpenTelemetry**.
    
- Still worth knowing because **legacy apps still use it**.
    

---

### 6️⃣ **Service Mesh (Istio, Linkerd)**

- Strong in Kubernetes-native orgs, but not as widely adopted everywhere.
    
- Companies that already run Istio often use it for tracing.
    
- Demand is **niche**: more in DevOps/SRE roles than pure backend devs.
    

---

✅ **Summary order (most to least demand):**  
**OpenTelemetry → Commercial APMs → Jaeger → Zipkin → Sleuth → Service Mesh**

---

👉 Nanna, do you want me to also make a **visual ranking chart** (like popularity vs demand graph) so you can instantly compare them?