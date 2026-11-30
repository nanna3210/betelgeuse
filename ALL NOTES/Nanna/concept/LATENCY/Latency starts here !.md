---
notion_page_id: 3f5db6aa-17a8-812d-ae04-e30ff331340a
---
Nice — this is a big but practical topic. I’ll give you:

1. A clear definition of REST call **latency** and its components
    
2. Target numbers / healthy latency guidance for Spring Boot (realistic ranges)
    
3. Concrete things to **measure** and **how** to measure them (commands / tools)
    
4. Actionable **ways to reduce** latency (client + server + infra)
    
5. A prioritized **debug checklist** to run when latency is high
    

I’ll keep it hands-on so you can start applying it immediately.

# What is latency of a REST call?

**Latency** = the elapsed time between issuing a request and receiving the response.  
For a typical HTTP(S) REST call it usually includes (ordered roughly by occurrence):

- **DNS lookup** (if not cached)
    
- **TCP connect** (and TLS handshake for HTTPS)
    
- **Network transit** (client ↔ server) — round-trip time (RTT)
    
- **Server queuing** (request waits for a thread/connection)
    
- **Request parsing** (web server / servlet container)
    
- **Authentication/authorization** checks (JWT, OAuth calls, DB lookups)
    
- **Application logic** (business code)
    
- **Downstream calls** (DB, caches, other services, remote APIs)
    
- **Serialization** (JSON->POJO and back; object mapping cost)
    
- **Response transmission** back over network
    

Total latency = client-side overhead + network RTTs + server processing + downstream latencies.

# Healthy latency targets (guidance — depends on app type)

These are **rules of thumb** for a reasonably tuned Spring Boot service:

- **Internal microservice calls** (within same data center / VPC):
    
    - median (p50): **< 20–50 ms**
        
    - p95: **< 150–300 ms**
        
    - p99: **< 300–800 ms**
        
- **External/public HTTP APIs** (internet-facing):
    
    - median: **< 50–200 ms**
        
    - p95: **< 500–1000 ms**
        
    - p99: **< 1–2 s**
        
- **Latency-sensitive endpoints** (real-time UIs): aim for **< 100 ms median** and **p95 < 300 ms**.
    

> These vary by payload complexity, DB ops, network distance. If your endpoints do DB joins, heavy calculations or call many downstream services, expect higher latencies.

# What to measure (metrics you must collect)

Always measure _percentiles_ — averages hide spikes.

- **p50 / p90 / p95 / p99 response time**
    
- **Request rate (RPS)** and errors per second
    
- **Throughput** (responses/sec), **latency per endpoint**
    
- **CPU**, **memory**, **GC pause time**, **thread counts**
    
- **DB latency** and slow query counts
    
- **Connection pool usage** (DB / HTTP client)
    
- **Network RTT** (from client to server)
    
- **Queue/wait time** (time waiting for a thread from server pool)
    
- **Downstream call latencies** (DB, external APIs, caches)
    
- **Error rates** and **timeouts**
    

# How to measure (quick commands & tools)

- **curl** with timings:
    

```bash
curl -w "@-" -o /dev/null -s "https://api.example.com/endpoint" <<'EOF'
time_namelookup: %{time_namelookup}\n
time_connect: %{time_connect}\n
time_appconnect: %{time_appconnect}\n
time_pretransfer: %{time_pretransfer}\n
time_starttransfer: %{time_starttransfer}\n
time_total: %{time_total}\n
EOF
```

`time_starttransfer` is time-to-first-byte; `time_total` is total.

- **ab / wrk / JMeter / Gatling** for load testing and percentiles (wrk and Gatling are good for p95/p99).
    
- **Spring Boot Actuator + Micrometer** → expose `http.server.requests` metric (supports percentiles). Push to Prometheus + Grafana.
    
- **Tracing**: Zipkin, Jaeger or OpenTelemetry to see span breakdowns (DB vs app vs network).
    
- **Apm / profilers**: New Relic, Datadog, Elastic APM, or Java Flight Recorder / async-profiler to find hot methods.
    
- **Database**: enable slow query log (MySQL/Postgres), use `pg_stat_statements` or performance schema.
    
- **Network**: `ping` (RTT), `traceroute`, `tcptraceroute`, `mtr`.
    

# Common root causes and how to check them

1. **High DB latency**
    
    - Check slow query log, number of queries per request, missing indexes.
        
    - Use `EXPLAIN` and fix queries or add indexes.
        
2. **Blocking thread pool / thread starvation**
    
    - Check active threads (JVM thread dump) and server thread pool usage (Tomcat/Jetty).
        
    - Look for synchronous blocking calls (DB/HTTP) on request threads.
        
3. **Connection pool exhaustion**
    
    - DB connection pool (HikariCP) maxed out → threads wait and queue.
        
    - Monitor `active` vs `idle` connections.
        
4. **Too many downstream network calls**
    
    - Each external call adds latency and risk. Use tracing to see per-call cost.
        
5. **Large payloads or slow serialization**
    
    - Measure request/response size. JSON mapping (Jackson) can be heavy for large objects.
        
6. **GC pauses**
    
    - Monitor GC pause times and frequency. Long pauses increase tail latency.
        
7. **High CPU / resource contention**
    
    - CPU saturated → higher processing times.
        
8. **Cold starts / JVM warmup**
    
    - Cold caches or JIT warmup cause initial slow responses—measure after warmup.
        
9. **Network problems / high RTT**
    
    - Check ping/traceroute and cloud network metrics.
        
10. **Synchronous/blocking architecture where async needed**
    
    - Blocking I/O under high concurrency causes queuing and high latency.
        
11. **I/O / disk bottleneck**
    
    - If service writes to disk or swap, check IO wait.
        

# How to reduce latency — practical techniques

**A. Client / Transport**

- Use **HTTP Keep-Alive** and connection pooling to avoid repeated TCP/TLS handshakes.
    
- Use **HTTP/2** for multiplexing small requests.
    
- Enable **gzip/deflate** compression for large JSON (trade CPU vs network).
    
- Use CDN / edge caching for static or cacheable responses.
    
- Reduce payload size (fields, pagination, sparse fieldsets).
    

**B. Server / Application**

- **Cache** aggressively (in-memory caches like Caffeine or external like Redis) for read-heavy endpoints.
    
- Use **comparingCacheFirst** patterns: return cached responses for idempotent reads.
    
- **Avoid N+1** DB problems; batch requests.
    
- Tune **connection pools** (HikariCP) and HTTP client pools.
    
- Use **prepared statements** and DB indices.
    
- Move heavy processing to **background jobs** / asynchronous flows (message queue).
    
- Consider **non-blocking/reactive** stack (Spring WebFlux) if you have high concurrency & many I/O ops.
    
- Offload large file transfers to object storage and return pre-signed URLs.
    
- Use **circuit breakers** to avoid cascading latency due to failing downstream services.
    
- **Profile & optimize** hot methods (avoid expensive operations in request path).
    
- Use a **binary/compact format** (e.g., Protobuf) if both sides can support it and bandwidth is costly.
    

**C. Infra / Ops**

- Co-locate services and DB (same AZ or VPC) to reduce RTT.
    
- Horizontal scale: add more instances behind a load balancer.
    
- Use autoscaling policies based on latency and queue length.
    
- Use **read replicas** for database reads.
    
- Use **faster disks / instance types** if I/O bound.
    
- Ensure **TLS session reuse** or use ALB/NGINX termination.
    

# Spring Boot specific tips

- Add **Spring Boot Actuator + Micrometer** to capture `http.server.requests` with percentiles:
    

```yaml
management:
  endpoints:
    web:
      exposure:
        include: health, metrics, prometheus
  metrics:
    distribution:
      percentiles: [0.5, 0.9, 0.95, 0.99]
```

- Use **spring-boot-starter-actuator**, and attach Prometheus + Grafana.
    
- Use **Spring Cloud Sleuth** / OpenTelemetry to capture traces across services.
    
- For JDBC use **HikariCP** and tune `maximumPoolSize`, `connectionTimeout`, `minimumIdle`.
    
- For Jackson: avoid expensive features, reuse `ObjectMapper`, and prefer streaming for large payloads.
    
- Enable **HTTP compression** via `server.compression.enabled=true`.
    
- Profile the app with **Java Flight Recorder** to find hotspots.
    

# Prioritized debugging checklist (when latency is high)

1. **Measure endpoint percentiles** (p50/p95/p99). Identify slow endpoints.
    
2. **Reproduce** with curl + timings and a short load test on staging.
    
3. **Trace one slow request** end-to-end with OpenTelemetry/Zipkin to see span timings.
    
4. **Check server metrics**: CPU, memory, GC, thread counts, open file descriptors.
    
5. **Check connection pools** (DB & HTTP client) for saturation.
    
6. **Inspect slow SQL**: slow query log, `EXPLAIN`.
    
7. **Collect thread dump** to find blocked threads or threadpool exhaustion.
    
8. **Profile** during the problem (async-profiler or JFR) to find hot code.
    
9. **Look at network**: ping/traceroute, check host/network interface metrics.
    
10. Apply fixes incrementally (caching, SQL index, pool tuning), retest and measure.
    

# Example: quick instrumentation to see request percentiles (Micrometer + Prometheus)

Add Actuator and Micrometer; configure percentiles for `http.server.requests`. Then in Grafana plot p50/p95/p99 for routes. This will quickly reveal whether the issue is server-side or in a downstream call.

# Final quick checklist you can run now

- `curl -w` to measure times (DNS/connect/starttransfer/total)
    
- Check actuator `/actuator/metrics/http.server.requests` (if enabled)
    
- Check DB slow query log and `pg_stat_activity` / `SHOW PROCESSLIST`
    
- Inspect application logs for timeouts and stack traces
    
- Collect one thread dump and one GC log during the spike
    

---

If you want, I can:

- Give a **copy-pasteable Actuator + Micrometer** config and an example Prometheus query for p95/p99.
    
- Show a **sample tracing setup** with OpenTelemetry and a minimal example to visualize spans.
    
- Help **analyze one specific slow endpoint** if you paste the actuator metrics / trace breakdown / slow SQL.
    

Which of those would help you next?