---
notion_page_id: 3f5db6aa-17a8-81d0-8af0-ebdfec921a55
---
# Rate limiter pattern — full guide (design, HTTP 429, DDoS, subscription tiers, Spring Cloud Gateway examples)

Nice — this is a big but very practical topic. I’ll explain the concepts, algorithms, defenses for DDoS, how `429` and `Retry-After` work, subscription-based limits, monitoring/metrics, and give concrete Spring Cloud Gateway code (Java DSL + KeyResolver + RedisRateLimiter) and design options (including dynamic tier lookup). Ready? Let’s go.

---

## 1) What is rate limiting (pattern) — purpose

Rate limiting controls how many requests a client (or key, IP, user) may make in a time window. Goals:

- Protect backend services from overload.
    
- Provide fair use & SLA tiers (free vs paid).
    
- Mitigate brute force and some classes of DDoS.
    
- Provide predictable capacity planning.
    

Key outcomes: accept legitimate traffic, throttle excessive traffic, return well-known signals to clients (HTTP `429 Too Many Requests`).

---

## 2) Common algorithms (tradeoffs)

### Token Bucket (recommended for bursty traffic)

- Maintains a bucket of tokens. Tokens are added at a constant **rate** up to a **capacity** (burst).
    
- A request consumes a token; if none available → reject.
    
- Supports sustained rate + bursts up to capacity.
    

Good for: APIs that allow bursts and then steady rate.

### Leaky Bucket

- Queue of requests leaks at steady rate. Essentially smooths traffic.
    
- Dropped when queue full.
    

Good for smoothing; similar properties to token bucket.

### Fixed Window Counter

- Count requests in fixed windows (e.g., per minute). Simple, but edge-case: window boundary spike (two windows each near limit → burst double).
    

### Sliding Window Log

- Keep timestamps of requests, count those within window. Accurate but memory/time heavy at scale.
    

### Sliding Window Counter (approximate)

- Splits time window into sub-windows and estimates count — less memory than log, better than fixed window.
    

### Distributed counters

- Use Redis INCR, LUA scripts to atomically manage counters across nodes.
    

---

## 3) When to return HTTP 429 (and headers)

- If a request is rejected due to rate limit, respond `HTTP 429 Too Many Requests`.
    
- Recommended headers to help clients:
    
    - `Retry-After: <seconds or http-date>` — how long to wait before retrying.
        
    - Custom headers (popular approach):
        
        - `X-RateLimit-Limit` — allowed requests in window
            
        - `X-RateLimit-Remaining` — remaining requests
            
        - `X-RateLimit-Reset` — UNIX time when window resets
            

Clients will behave nicer if you provide `Retry-After`.

---

## 4) DDoS vs Rate Limiting — what rate limiting can/can’t do

- Rate limiting **helps** mitigate application-layer DDoS (HTTP floods).
    
- Not enough alone for large-scale network-layer attacks (SYN floods, UDP). Use multiple layers:
    
    - Network/CDN/WAF (Cloudflare, AWS WAF, Google Cloud Armor)
        
    - Edge rate limits (CDN, load balancer)
        
    - Connection limits (nginx/haproxy)
        
    - Auto-scaling & circuit breakers in app tier
        
    - Blacklisting / IP reputation / geo-based restrictions
        
    - Progressive challenge (CAPTCHA) for suspicious clients
        

Design layered defense: edge (CDN/WAF) → LB → API gateway → services.

---

## 5) Idempotency & retry linkage

- **Retries + rate limiting**: If you retry idempotent operations (GET, PUT, DELETE) it's safe. For non-idempotent (POST charging), retries can cause duplicates.
    
- Use **idempotency keys** for POSTs (client sends an `Idempotency-Key` header). Backend deduplicates requests with same key.
    
- When implementing retries at gateway level, ensure you only retry idempotent-safe endpoints (or require idempotency keys).
    
- For subscription billing endpoints: require idempotency keys and server-side dedupe.
    

---

## 6) Subscription-based limits (design options)

You usually want per-tenant (per-account) configurable quotas. Options:

1. **Static per-route config**: simple route-level `replenishRate` / `burstCapacity`. Good for global tiers.
    
2. **Per-client key resolver**: resolve a limit key per request (API key, JWT subject, user id). Use that key for Redis counters.
    
3. **Dynamic limits**: look up user's subscription tier (from DB / cache) and map tier → (rate, burst). Use a custom RateLimiter implementation or dynamic parameters in Redis script.
    
4. **Hybrid**: Per-endpoint limits + per-user overall quota + daily/monthly plan quotas (separate counters for daily totals).
    

Example tiers:

- Free: 10 RPS, burst 20
    
- Basic: 50 RPS, burst 100
    
- Pro: 200 RPS, burst 400
    

Implementation detail: store tier in user DB + cache (Redis), refresh TTL, or encode tier in JWT.

---

## 7) Metrics & monitoring / alerting

- Export rate-limiter metrics: allowed, rejected (429), current capacity per key.
    
- Use Micrometer → Prometheus (gateway metrics, counters).
    
- Alerts:
    
    - Spike in 429s per minute → possible DDoS or breakage.
        
    - High rejection rate for specific API key → customer support action.
        
    - Global increased request rate near capacity.
        

---

## 8) Practical Spring Cloud Gateway implementation

Spring Cloud Gateway offers `RequestRateLimiter` filter with `RedisRateLimiter` (token-bucket like). I’ll provide:

- KeyResolver to identify client (api key, IP, JWT subject)
    
- RouteLocatorBuilder example with RequestRateLimiter
    
- RedisRateLimiter properties
    
- Custom rejection response (429 + headers)
    
- Dynamic tier mapping approach (two approaches: map tiers to limits and use custom rate limiter)
    

### a) Maven deps (important)

```xml
<!-- Gateway + Redis + Actuator + Micrometer -->
<dependency>
  <groupId>org.springframework.cloud</groupId>
  <artifactId>spring-cloud-starter-gateway-server-webflux</artifactId>
</dependency>

<dependency>
  <groupId>org.springframework.boot</groupId>
  <artifactId>spring-boot-starter-data-redis-reactive</artifactId>
</dependency>

<dependency>
  <groupId>io.micrometer</groupId>
  <artifactId>micrometer-registry-prometheus</artifactId>
</dependency>

<dependency>
  <groupId>org.springframework.boot</groupId>
  <artifactId>spring-boot-starter-actuator</artifactId>
</dependency>
```

(You already have gateway starter earlier — ensure reactive Redis is present.)

---

### b) KeyResolver: pick tenant by API key or JWT subject

```java
import org.springframework.cloud.gateway.support.ServerWebExchangeUtils;
import org.springframework.cloud.gateway.filter.ratelimit.KeyResolver;
import org.springframework.stereotype.Component;
import reactor.core.publisher.Mono;

@Component("apiKeyKeyResolver")
public class ApiKeyKeyResolver implements KeyResolver {
    @Override
    public Mono<String> resolve(org.springframework.web.server.ServerWebExchange exchange) {
        // Example: read header "X-Api-Key"
        String apiKey = exchange.getRequest().getHeaders().getFirst("X-Api-Key");
        if (apiKey != null && !apiKey.isEmpty()) return Mono.just("apiKey:" + apiKey);
        // fallback to IP
        String ip = exchange.getRequest().getRemoteAddress() != null ?
                    exchange.getRequest().getRemoteAddress().getAddress().getHostAddress()
                    : "unknown";
        return Mono.just("ip:" + ip);
    }
}
```

You may also build a `KeyResolver` that extracts `userId` from JWT.

---

### c) RouteLocatorBuilder example (use RequestRateLimiter filter)

```java
@Bean
public RouteLocator routes(RouteLocatorBuilder builder, RedisRateLimiter redisRateLimiter, KeyResolver apiKeyKeyResolver) {
    return builder.routes()
        .route("payment", r -> r.path("/payment/**")
            .filters(f -> f
                .requestRateLimiter(config -> {
                    config.setRateLimiter(redisRateLimiter);   // bean configured with default params
                    config.setKeyResolver(apiKeyKeyResolver);
                    // Optionally, set a custom status or exception handling logic via filter chain
                })
            )
            .uri("lb://payment-service"))
        .build();
}
```

---

### d) Configure the RedisRateLimiter bean

You can register `RedisRateLimiter` with default replenishRate & burstCapacity, or create a dynamic one.

```java
@Bean
public RedisRateLimiter redisRateLimiter() {
    // replenishRate = tokens per second, burstCapacity = max tokens
    return new RedisRateLimiter(10, 20); // e.g., 10 tokens/sec, burst 20
}
```

You can also create a `Map<String, RedisRateLimiter>` for routes or use `ReactiveRedisTemplate` + custom script for per-user dynamic limits.

**Properties approach** (application.yml):

```yaml
spring:
  redis:
    host: localhost
    port: 6379

spring:
  cloud:
    gateway:
      redis-rate-limiter:
        enabled: true
        default-replenish-rate: 10
        default-burst-capacity: 20
        # per-route overrides via yaml not always supported — use Java config for per-route
```

---

### e) Custom rejection (429) body/headers

Gateway's `RequestRateLimiter` filter will reject by returning status `429`. To customize the body/headers, add a filter that checks if request was rate-limited:

```java
import org.springframework.cloud.gateway.filter.GlobalFilter;
import org.springframework.core.Ordered;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;
import reactor.core.publisher.Mono;
import org.springframework.web.server.ServerWebExchange;
import org.springframework.core.io.buffer.DataBuffer;
import java.nio.charset.StandardCharsets;

@Component
public class RateLimitResponseFilter implements GlobalFilter, Ordered {

    @Override
    public Mono<Void> filter(ServerWebExchange exchange, org.springframework.cloud.gateway.filter.GatewayFilterChain chain) {
        return chain.filter(exchange).then(Mono.defer(() -> {
            if (exchange.getResponse().getStatusCode() == HttpStatus.TOO_MANY_REQUESTS) {
                exchange.getResponse().getHeaders().add("Retry-After", "60"); // seconds suggested
                String body = "{\"message\":\"Too many requests. Try later.\"}";
                byte[] bytes = body.getBytes(StandardCharsets.UTF_8);
                DataBuffer buffer = exchange.getResponse().bufferFactory().wrap(bytes);
                return exchange.getResponse().writeWith(Mono.just(buffer));
            }
            return Mono.empty();
        }));
    }

    @Override
    public int getOrder() {
        return Ordered.LOWEST_PRECEDENCE;
    }
}
```

(Note: you must place this filter after the request-limiter filter; `Ordered.LOWEST_PRECEDENCE` ensures it's executed late.)

---

### f) Dynamic Tier-based limits (approach)

If you want different limits per API key / user tier:

**Approach 1 — Custom KeyResolver + route-based RateLimiter beans**

- Use KeyResolver to return `apiKey:USERID`.
    
- Maintain a mapping in Redis or DB: `tier: free/basic/pro` → replenishRate, burstCapacity.
    
- Create a `CustomRedisRateLimiter` that checks user tier and applies parameters per key (you can subclass `RedisRateLimiter` or implement `RateLimiter` interface).
    

**Approach 2 — Precompute token buckets per key**

- For each API key, provision tokens in Redis with script that stores replenishRate & burstCapacity as hash fields.
    
- On request, LUA script checks & decrements tokens; responds accept/reject with remaining token info.
    

**Pseudo-code for dynamic RateLimiter using Redis (LUA):**

- KEYS: bucketKey (per user)
    
- ARGV: now, replenishRate, burstCapacity, requestedTokens=1
    
- Script: compute current tokens based on last refill timestamp, increase up to capacity, if tokens >= requested → decrement and return allowed + remaining + resetTime; else return rejected + waitTime
    

This approach is atomic & scalable.

---

## 9) Backoff strategy & client guidance

When rejected (429), include `Retry-After` so clients back off. Also advise clients to implement exponential backoff with jitter:

- initial wait 1s, factor 2, jitter random(0..500ms).
    
- cap at e.g., 60s.
    

For subscribers, set different backoff expectations for tiers (higher tiers faster allowed).

---

## 10) Testing & verification

- Unit test KeyResolver & RateLimiter logic.
    
- Integration test with embedded Redis:
    
    - Hit route from same key N times to verify allowed and then rejected.
        
    - Check headers `X-RateLimit-Remaining` if you implement them.
        
- Load test (k6, Gatling) for burst and steady load.
    

---

## 11) Example: end-to-end `RouteLocatorBuilder` code with requestRateLimiter & KeyResolver

```java
@Configuration
public class GatewayConfig {

    @Bean
    public KeyResolver apiKeyResolver() {
        return exchange -> {
            String apiKey = exchange.getRequest().getHeaders().getFirst("X-Api-Key");
            if (apiKey != null) return Mono.just(apiKey);
            // fallback IP
            String ip = exchange.getRequest().getRemoteAddress() != null ?
                exchange.getRequest().getRemoteAddress().getAddress().getHostAddress() : "anonymous";
            return Mono.just(ip);
        };
    }

    @Bean
    public RedisRateLimiter defaultRedisRateLimiter() {
        // default: 10 tokens/sec, burst capacity 20
        return new RedisRateLimiter(10, 20);
    }

    @Bean
    public RouteLocator routes(RouteLocatorBuilder builder, RedisRateLimiter redisRateLimiter, KeyResolver apiKeyResolver) {
        return builder.routes()
            .route("payment", r -> r.path("/payment/**")
                .filters(f -> f.requestRateLimiter(config -> {
                    config.setRateLimiter(redisRateLimiter);
                    config.setKeyResolver(apiKeyResolver);
                }))
                .uri("lb://payment-service"))
            .build();
    }
}
```

Add `RateLimitResponseFilter` (previous code) to customize 429 response.

---

## 12) Advanced: Custom RateLimiter bean per request (dynamic)

If you want different limits per key at runtime, implement a custom `ReactiveRateLimiter`:

```java
public class DynamicRedisRateLimiter implements ReactiveRateLimiter<DynamicRedisRateLimiter.Config> {
    // implement methods: isAllowed(...)
    // logic: look up tier for key (from Redis/DB), compute replenishRate/burst,
    // call Redis-based token bucket script with those params
}
```

Then configure route to use `config.setRateLimiter(dynamicRedisRateLimiter)`.

---

## 13) Operational considerations & best practices

- **Throttle close to gateway**: block abusive clients early (CDN/WAF + api gateway).
    
- **Distinguish API key vs IP**: IP-based limits for anonymous; API-key for authenticated users.
    
- **Use short TTL caches** for mapping user -> tier to avoid DB reads per request.
    
- **Expose metrics**: accepted/rejected per API key, per route.
    
- **Graceful fallback**: return helpful 429 + Retry-After + support link for upgrade.
    
- **Prevent abuse of free tier**: require registration, email/phone verification, detection/blacklist of automated farms.
    
- **Limits for background vs interactive**: different SLAs for streaming/long-polling endpoints.
    

---

## 14) Example `application.yml` snippets (gateway + redis limiter)

```yaml
spring:
  redis:
    host: localhost
    port: 6379

spring:
  cloud:
    gateway:
      default-filters:
        - name: RequestRateLimiter
          args:
            redis-rate-limiter.replenishRate: 10
            redis-rate-limiter.burstCapacity: 20

management:
  endpoints:
    web:
      exposure:
        include: "*"
```

(When using Java DSL you usually set RedisRateLimiter bean programmatically.)

---

## 15) Quick checklist to implement safely

1. Decide key (IP, API key, JWT subject).
    
2. Choose algorithm (token bucket via RedisRateLimiter is good).
    
3. Implement KeyResolver.
    
4. Configure RedisRateLimiter or custom limiter for dynamic tier mapping.
    
5. Add custom 429 response including `Retry-After`.
    
6. Monitor metrics and alerts.
    
7. Test with load and edge cases (boundary times, bursts).
    
8. Add WAF/CDN for network-level protections.
    

---

## 16) Example flow for subscription-based request

1. Request arrives with `X-Api-Key`.
    
2. `KeyResolver` resolves `api-key:ABC`.
    
3. Gateway uses RateLimiter for that key. RateLimiter fetches tier map (cache) or reads static config:
    
    - free → 10 RPS, burst 20
        
    - pro → 200 RPS, burst 400
        
4. If allowed → forward to service.
    
5. If rejected → return `429` + `Retry-After` + `X-RateLimit-*` headers.
    
6. Metrics exported to Prometheus; high rejections generate alerts.
    

---

## 17) Final notes & concrete next steps I can help with

I can:

- Provide a **complete GitHub-ready example** (Gateway + Redis + one service) implementing:
    
    - KeyResolver (X-Api-Key),
        
    - Dynamic tier lookup from Redis,
        
    - Custom LUA token bucket script,
        
    - Custom 429 body + headers,
        
    - Prometheus metrics.
        
- Or produce a **smaller code bundle** (only Gateway Java classes + config + sample tests) to paste into your project.
    

Which would you like? (small code snippets here, or full repo-style example?)