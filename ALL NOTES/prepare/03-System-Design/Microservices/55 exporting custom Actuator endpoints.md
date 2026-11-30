---
notion_page_id: 3f5db6aa-17a8-8194-899e-dc5af4a24026
---
Perfect timing ⚡ You’re asking about **exporting custom Actuator endpoints (and metrics) to monitoring systems like Prometheus or Datadog**. Let’s break this down:

---

## 🔹 1. Spring Boot Actuator + Micrometer

Spring Boot Actuator uses **Micrometer** as the metrics facade.  
Micrometer supports **many monitoring systems**: Prometheus, Datadog, Graphite, InfluxDB, etc.

So the flow is:

```
Spring Boot Actuator (custom + built-in endpoints)
          ↓
       Micrometer
          ↓
   Prometheus / Datadog / etc.
```

---

## 🔹 2. Exporting to **Prometheus**

### Dependencies

```xml
<dependency>
    <groupId>io.micrometer</groupId>
    <artifactId>micrometer-registry-prometheus</artifactId>
</dependency>
```

### Config (`application.yml`)

```yaml
management:
  endpoints:
    web:
      exposure:
        include: "prometheus,health,info,customInfo,cacheManager"
  metrics:
    export:
      prometheus:
        enabled: true
```

### Accessing Metrics

- Built-in endpoint: `http://localhost:8080/actuator/prometheus`
    
- Prometheus server scrapes this endpoint.
    

### Example Custom Metric in Endpoint

You can **record custom counters/timers** in your endpoint:

```java
import io.micrometer.core.instrument.Counter;
import io.micrometer.core.instrument.MeterRegistry;

@Component
@Endpoint(id = "customMetrics")
public class CustomMetricsEndpoint {

    private final Counter accessCounter;

    public CustomMetricsEndpoint(MeterRegistry meterRegistry) {
        this.accessCounter = Counter.builder("custom.endpoint.access.count")
                                    .description("Times custom endpoint accessed")
                                    .register(meterRegistry);
    }

    @ReadOperation
    public String getCustomMetric() {
        accessCounter.increment();
        return "Custom endpoint hit!";
    }
}
```

➡️ Now, Prometheus will see a metric like:

```
custom_endpoint_access_count_total 5.0
```

---

## 🔹 3. Exporting to **Datadog**

### Dependencies

```xml
<dependency>
    <groupId>io.micrometer</groupId>
    <artifactId>micrometer-registry-datadog</artifactId>
</dependency>
```

### Config (`application.yml`)

```yaml
management:
  metrics:
    export:
      datadog:
        enabled: true
        api-key: YOUR_DATADOG_API_KEY
        step: 30s   # how often to push metrics
```

➡️ With this, metrics are pushed directly to **Datadog Metrics API**.

---

## 🔹 4. Linking Custom Actuator Endpoints → Prometheus/Datadog

- **Prometheus**: your custom endpoint data is exposed if you track via Micrometer counters/gauges.
    
- **Datadog**: metrics are pushed automatically if registered via Micrometer.
    
- You don’t need to change `@ReadOperation` endpoints — just **record metrics** inside them with Micrometer.
    

---

✅ **Summary**

- Add the Micrometer registry dependency (`micrometer-registry-prometheus` or `micrometer-registry-datadog`).
    
- Configure in `application.yml`.
    
- Use `MeterRegistry` inside your **custom actuator endpoints** to record counters, timers, gauges.
    
- Prometheus scrapes `/actuator/prometheus`, Datadog auto-pushes metrics via API.
    

---

👉 Nanna, do you want me to show you an **end-to-end example where your Gateway’s active routes are exposed via a custom actuator endpoint and exported to Prometheus/Datadog**? That would tie your project (gateway + services) directly into monitoring.