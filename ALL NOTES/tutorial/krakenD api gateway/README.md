---
notion_page_id: 3f5db6aa-17a8-81a6-afd2-ff8f289417ae
---
# KrakenD with Spring Boot Microservices - Quick Start

## 🚀 Quick Start Guide

### Prerequisites
- Docker and Docker Compose installed
- Java 17+ (for local development)
- Maven (for building Spring Boot apps)

### Project Structure
```
project-root/
├── docker-compose.yml          # Docker orchestration
├── krakend.json                # KrakenD configuration
├── test-krakend.sh            # Test script
├── user-service/
│   ├── src/
│   ├── pom.xml
│   ├── Dockerfile
│   └── application.yml
├── order-service/
│   ├── src/
│   ├── pom.xml
│   ├── Dockerfile
│   └── application.yml
└── product-service/
    ├── src/
    ├── pom.xml
    ├── Dockerfile
    └── application.yml
```

## 📦 Setup Steps

### 1. Validate KrakenD Configuration
```bash
docker run --rm -v "$PWD:/etc/krakend/" devopsfaith/krakend:2.5 \
  check -c /etc/krakend/krakend.json
```

### 2. Start All Services
```bash
docker-compose up -d
```

### 3. Check Services Status
```bash
docker-compose ps
```

### 4. View Logs
```bash
# All services
docker-compose logs -f

# Specific service
docker-compose logs -f krakend
docker-compose logs -f user-service
```

### 5. Test the Gateway
```bash
./test-krakend.sh
```

Or manually:
```bash
# Get user
curl http://localhost:8080/api/users/1

# Get all products
curl http://localhost:8080/api/products

# Create order
curl -X POST http://localhost:8080/api/orders \
  -H "Content-Type: application/json" \
  -d '{
    "id": 100,
    "userId": 1,
    "product": "Laptop",
    "quantity": 1,
    "totalPrice": 999.99
  }'

# Aggregated user profile
curl http://localhost:8080/api/user-profile/1
```

## 📊 Monitoring

### KrakenD Metrics
```bash
curl http://localhost:8090/metrics
```

### Service Health Checks
```bash
# User Service
curl http://localhost:8081/actuator/health

# Order Service  
curl http://localhost:8082/actuator/health

# Product Service
curl http://localhost:8083/actuator/health

# Aggregated Health (via KrakenD)
curl http://localhost:8080/health
```

### Prometheus Metrics
```bash
curl http://localhost:9091/metrics
```

### Grafana Dashboard
Open: http://localhost:3000
- Username: admin
- Password: admin

## 🔧 Configuration

### KrakenD Endpoints

| Endpoint | Method | Backend | Description |
|----------|--------|---------|-------------|
| `/api/users/{id}` | GET | user-service:8081 | Get user by ID |
| `/api/users` | GET | user-service:8081 | Get all users |
| `/api/users` | POST | user-service:8081 | Create user |
| `/api/orders/{id}` | GET | order-service:8082 | Get order by ID |
| `/api/orders` | GET | order-service:8082 | Get all orders |
| `/api/orders` | POST | order-service:8082 | Create order |
| `/api/products` | GET | product-service:8083 | Get all products |
| `/api/products/{id}` | GET | product-service:8083 | Get product by ID |
| `/api/user-profile/{id}` | GET | Aggregated | User + Orders |
| `/health` | GET | Aggregated | All services health |

### Features Enabled

✅ **Rate Limiting**: 100 req/s global, 10 req/s per IP
✅ **Circuit Breaker**: Max 5 errors in 60s window
✅ **HTTP Caching**: For GET requests on products/users
✅ **Response Aggregation**: User profile endpoint
✅ **Metrics & Monitoring**: Prometheus + Grafana
✅ **Health Checks**: All services monitored

## 🛠️ Development

### Modify KrakenD Configuration
1. Edit `krakend.json`
2. Validate: `docker run --rm -v "$PWD:/etc/krakend/" devopsfaith/krakend:2.5 check -c /etc/krakend/krakend.json`
3. Restart: `docker-compose restart krakend`

### Update a Spring Boot Service
```bash
# Rebuild and restart specific service
docker-compose up -d --build user-service
```

### Add New Endpoint to KrakenD
```json
{
  "endpoint": "/api/new-endpoint",
  "method": "GET",
  "backend": [
    {
      "url_pattern": "/backend-path",
      "host": ["http://service-name:port"]
    }
  ]
}
```

## 🔒 Security Features

### Enable JWT Authentication
Add to endpoint's `extra_config`:
```json
"auth/validator": {
  "alg": "RS256",
  "jwk_url": "http://auth-service:8084/.well-known/jwks.json",
  "roles_key": "roles",
  "roles": ["user", "admin"]
}
```

### Enable CORS
Add to endpoint's `extra_config`:
```json
"security/cors": {
  "allow_origins": ["http://localhost:3000"],
  "allow_methods": ["GET", "POST", "PUT", "DELETE"],
  "allow_headers": ["Content-Type", "Authorization"],
  "max_age": "12h"
}
```

## 📈 Performance Tuning

### Timeout Configuration
```json
"timeout": "3000ms",        // Global timeout
"cache_ttl": "300s",        // Cache TTL
```

### Connection Pooling
```json
"backend": [{
  "max_rate": 100,          // Max requests per second
  "disable_host_sanitize": false
}]
```

## 🐛 Troubleshooting

### KrakenD not starting
```bash
# Check configuration
docker run --rm -v "$PWD:/etc/krakend/" devopsfaith/krakend:2.5 check -c /etc/krakend/krakend.json

# Check logs
docker-compose logs krakend
```

### Service unreachable
```bash
# Check if service is running
docker-compose ps

# Test service directly
curl http://localhost:8081/actuator/health

# Test from KrakenD container
docker exec krakend curl http://user-service:8081/actuator/health
```

### Rate limiting too aggressive
Edit `krakend.json`:
```json
"qos/ratelimit/router": {
  "max_rate": 200,        // Increase global rate
  "client_max_rate": 20   // Increase per-client rate
}
```

## 🧹 Cleanup

```bash
# Stop all services
docker-compose down

# Remove volumes
docker-compose down -v

# Remove all images
docker-compose down --rmi all
```

## 📚 Additional Resources

- [KrakenD Documentation](https://www.krakend.io/docs/overview/)
- [KrakenD Configuration](https://www.krakend.io/docs/configuration/)
- [Spring Boot Actuator](https://docs.spring.io/spring-boot/docs/current/reference/html/actuator.html)
- [Prometheus](https://prometheus.io/docs/introduction/overview/)

## 🎯 Next Steps

1. ✅ Add authentication/authorization
2. ✅ Set up distributed tracing (Jaeger/Zipkin)
3. ✅ Configure service discovery (Consul)
4. ✅ Add API documentation (Swagger/OpenAPI)
5. ✅ Implement CI/CD pipeline
6. ✅ Add integration tests
7. ✅ Configure SSL/TLS
8. ✅ Set up log aggregation (ELK stack)

---

**Ready to go!** 🚀
