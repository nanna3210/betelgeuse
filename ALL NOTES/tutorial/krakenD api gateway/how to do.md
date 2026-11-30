---
notion_page_id: 3f5db6aa-17a8-815f-8b8b-ed2f3c37b870
---
**Integrating KrakenD API Gateway with your 5 Spring Boot applications is straightforward** because KrakenD is completely language-agnostic. Your Spring Boot apps remain unchanged—they just act as regular HTTP backends. KrakenD sits in front of them as a single entry point, handling routing, aggregation, security (JWT, rate limiting, CORS), caching, and more.

### Why KrakenD fits your architecture
- High-performance (Go-based, low memory/CPU).
- Stateless and easy to scale.
- Perfect for microservices: one client request can aggregate data from multiple (or all 5) of your Spring Boot services in parallel.
- No Spring Cloud dependency (unlike Zuul or Spring Cloud Gateway).

### Step-by-step integration

#### 1. Prepare your 5 Spring Boot applications
- Make sure each app exposes its REST APIs (e.g., `/api/users`, `/api/products`, etc.).
- They can run on different ports locally (e.g., 8081–8085) or as separate Docker services.
- No code changes needed in Spring Boot. Just expose health checks (`/actuator/health`) for monitoring.

**Recommended**: Put everything in Docker for easy networking.

#### 2. Install and run KrakenD (Docker is the easiest way)
Use the official Docker image:

```bash
docker run -p 8000:8000 \
  -v $(pwd)/krakend.json:/etc/krakend/krakend.json \
  krakend run --config /etc/krakend/krakend.json
```

For development with hot-reload of the config, use the `watch` variant or the Playground.

#### 3. Create the KrakenD configuration (`krakend.json`)
This is the heart of the integration. Create a file called `krakend.json` in your project root.

**Basic structure for your 5 services** (simple routing + one aggregation example):

```json
{
  "$schema": "https://www.krakend.io/schema/v2.13/krakend.json",
  "version": 3,
  "port": 8000,
  "debug_endpoint": true,
  "endpoints": [
    {
      "endpoint": "/api/users",
      "method": "GET",
      "backend": [
        {
          "url_pattern": "/api/users",
          "host": ["http://user-service:8080"]
        }
      ]
    },
    {
      "endpoint": "/api/products",
      "method": "GET",
      "backend": [
        {
          "url_pattern": "/api/products",
          "host": ["http://product-service:8081"]
        }
      ]
    },
    {
      "endpoint": "/api/orders",
      "method": "GET",
      "backend": [
        {
          "url_pattern": "/api/orders",
          "host": ["http://order-service:8082"]
        }
      ]
    },
    {
      "endpoint": "/api/payments",
      "method": "GET",
      "backend": [
        {
          "url_pattern": "/api/payments",
          "host": ["http://payment-service:8083"]
        }
      ]
    },
    {
      "endpoint": "/api/inventory",
      "method": "GET",
      "backend": [
        {
          "url_pattern": "/api/inventory",
          "host": ["http://inventory-service:8084"]
        }
      ]
    },
    {
      "endpoint": "/api/dashboard",
      "method": "GET",
      "backend": [
        {
          "url_pattern": "/api/users",
          "host": ["http://user-service:8080"],
          "group": "users",
          "is_collection": true
        },
        {
          "url_pattern": "/api/products",
          "host": ["http://product-service:8081"],
          "group": "products",
          "is_collection": true
        }
      ]
    }
  ]
}
```

**Key points**:
- Replace service names (`user-service`, etc.) with your actual Docker service names or `http://localhost:PORT` if running locally.
- The external URL (`/api/users`) is what your clients call → KrakenD forwards to the backend.
- The aggregation example (`/api/dashboard`) calls **two** (or more) services in parallel and merges the JSON responses into one object. You can aggregate from all 5 if needed.

**Add security/rate limiting** (example for the dashboard):

```json
"extra_config": {
  "qos/ratelimit/router": {
    "max_rate": 100,
    "every": "1m"
  },
  "auth/validator": {
    "alg": "HS256",
    "jwk": { "key": "your-secret-key", "kty": "oct" },
    "query_string": "access_token"
  }
}
```

#### 4. Use Docker Compose (recommended for your full architecture)
Create `docker-compose.yml` in the root:

```yaml
version: '3.8'
services:
  user-service:
    build: ./spring-boot-user-service
    ports:
      - "8081:8080"   # internal 8080, external 8081
    # ... your other Spring Boot services similarly

  product-service:
    build: ./spring-boot-product-service
    ports:
      - "8082:8080"

  # ... repeat for order, payment, inventory services

  krakend:
    image: krakend
    ports:
      - "8000:8000"
    volumes:
      - ./krakend.json:/etc/krakend/krakend.json
    depends_on:
      - user-service
      - product-service
      # ... all 5 services
```

Run everything with:

```bash
docker compose up --build
```

Your unified API is now at `http://localhost:8000`.

#### 5. Test it
```bash
# Single service
curl http://localhost:8000/api/users

# Aggregated endpoint
curl http://localhost:8000/api/dashboard

# With rate limiting / JWT (if configured)
curl "http://localhost:8000/api/dashboard?access_token=your-jwt-token"
```

Check KrakenD health: `http://localhost:8000/__health`

### Tips for production with 5+ services
- **Service discovery** → Use Consul or just Docker service names (as above). Static hosts work fine for simple setups.
- **Scaling** → Run multiple KrakenD instances behind a load balancer.
- **Advanced features** → Caching, circuit breakers, Lua scripting, JMESPath manipulation—all configurable in `extra_config`.
- **Validation** → Always run `krakend check --config krakend.json` before deploying.
- **Designer tool** → Use the official KrakenD Designer (https://designer.krakend.io/) to visually build your config.

### Real-world example project
A complete open-source example with Spring Boot + KrakenD (2 services, easily extendable to 5) is available here:  
https://github.com/Muhammederendemir/spring-boot-krakend-api-gateway (includes Docker Compose, aggregation, JWT, rate limiting).

### Official resources
- KrakenD configuration docs: https://www.krakend.io/docs/configuration/
- Installation: https://www.krakend.io/docs/overview/installing/
- Endpoint & backend reference: https://www.krakend.io/docs/endpoints/

That’s it! You now have a single, high-performance API gateway in front of all 5 Spring Boot apps. If you share your service names/ports or specific needs (e.g., JWT, aggregation from all 5 services), I can give you the exact `krakend.json` tailored to your setup.