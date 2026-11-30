---
notion_page_id: 3f5db6aa-17a8-8125-89fa-ffd67b8eea96
---
# KrakenD API Gateway with Spring Boot Microservices

## Overview

KrakenD is a high-performance, stateless API Gateway that sits in front of your Spring Boot microservices to provide:
- Request/response aggregation
- Rate limiting
- Authentication/Authorization
- Load balancing
- Circuit breaking
- Metrics and monitoring

## Architecture

```
Client → KrakenD Gateway → Spring Boot Microservices
                         → User Service (8081)
                         → Order Service (8082)
                         → Product Service (8083)
```

## Installation

### Using Docker
```bash
docker pull devopsfaith/krakend:latest
```

### Using Docker Compose (Recommended)
```yaml
version: '3'
services:
  krakend:
    image: devopsfaith/krakend:latest
    ports:
      - "8080:8080"
    volumes:
      - ./krakend.json:/etc/krakend/krakend.json
    command: ["run", "-d", "-c", "/etc/krakend/krakend.json"]
  
  user-service:
    build: ./user-service
    ports:
      - "8081:8081"
    environment:
      - SPRING_PROFILES_ACTIVE=docker
  
  order-service:
    build: ./order-service
    ports:
      - "8082:8082"
    environment:
      - SPRING_PROFILES_ACTIVE=docker
  
  product-service:
    build: ./product-service
    ports:
      - "8083:8083"
    environment:
      - SPRING_PROFILES_ACTIVE=docker
```

## KrakenD Configuration

### Basic Configuration (krakend.json)

```json
{
  "$schema": "https://www.krakend.io/schema/v3.json",
  "version": 3,
  "name": "Spring Boot API Gateway",
  "timeout": "3000ms",
  "cache_ttl": "300s",
  "port": 8080,
  "host": ["http://localhost:8080"],
  
  "endpoints": [
    {
      "endpoint": "/api/users/{id}",
      "method": "GET",
      "output_encoding": "json",
      "backend": [
        {
          "url_pattern": "/users/{id}",
          "encoding": "json",
          "method": "GET",
          "host": ["http://user-service:8081"]
        }
      ]
    },
    {
      "endpoint": "/api/orders/{id}",
      "method": "GET",
      "output_encoding": "json",
      "backend": [
        {
          "url_pattern": "/orders/{id}",
          "encoding": "json",
          "method": "GET",
          "host": ["http://order-service:8082"]
        }
      ]
    },
    {
      "endpoint": "/api/products",
      "method": "GET",
      "output_encoding": "json",
      "backend": [
        {
          "url_pattern": "/products",
          "encoding": "json",
          "method": "GET",
          "host": ["http://product-service:8083"]
        }
      ]
    }
  ]
}
```

### Advanced Configuration with Features

```json
{
  "$schema": "https://www.krakend.io/schema/v3.json",
  "version": 3,
  "name": "Spring Boot API Gateway - Advanced",
  "timeout": "3000ms",
  "cache_ttl": "300s",
  "port": 8080,
  
  "extra_config": {
    "telemetry/metrics": {
      "collection_time": "60s",
      "listen_address": ":8090"
    },
    "telemetry/logging": {
      "level": "INFO",
      "prefix": "[KRAKEND]",
      "syslog": false,
      "stdout": true
    }
  },
  
  "endpoints": [
    {
      "endpoint": "/api/user-profile/{id}",
      "method": "GET",
      "output_encoding": "json",
      "backend": [
        {
          "url_pattern": "/users/{id}",
          "encoding": "json",
          "method": "GET",
          "host": ["http://user-service:8081"],
          "group": "user"
        },
        {
          "url_pattern": "/orders/user/{id}",
          "encoding": "json",
          "method": "GET",
          "host": ["http://order-service:8082"],
          "group": "orders"
        }
      ],
      "extra_config": {
        "qos/ratelimit/router": {
          "max_rate": 100,
          "client_max_rate": 10,
          "strategy": "ip"
        }
      }
    },
    
    {
      "endpoint": "/api/orders",
      "method": "POST",
      "output_encoding": "json",
      "backend": [
        {
          "url_pattern": "/orders",
          "encoding": "json",
          "method": "POST",
          "host": ["http://order-service:8082"]
        }
      ],
      "extra_config": {
        "auth/validator": {
          "alg": "RS256",
          "jwk_url": "http://auth-service:8084/.well-known/jwks.json",
          "disable_jwk_security": false,
          "roles_key": "roles",
          "roles": ["user", "admin"]
        },
        "qos/circuit-breaker": {
          "interval": 60,
          "timeout": 10,
          "max_errors": 5
        }
      }
    },
    
    {
      "endpoint": "/api/products/search",
      "method": "GET",
      "output_encoding": "json",
      "backend": [
        {
          "url_pattern": "/products/search",
          "encoding": "json",
          "method": "GET",
          "host": ["http://product-service:8083"]
        }
      ],
      "extra_config": {
        "qos/http-cache": {
          "shared": true
        }
      }
    }
  ]
}
```

## Spring Boot Service Configuration

### application.yml for Services

```yaml
server:
  port: ${SERVICE_PORT:8081}

spring:
  application:
    name: user-service

# If using Spring Cloud
eureka:
  client:
    enabled: false  # KrakenD handles service discovery

# CORS is handled by KrakenD
# Remove CORS configuration from Spring Boot

management:
  endpoints:
    web:
      exposure:
        include: health,info,metrics
  endpoint:
    health:
      show-details: always
```

### Health Check Endpoint

Ensure your Spring Boot services have health endpoints:

```java
@RestController
@RequestMapping("/actuator")
public class HealthController {
    
    @GetMapping("/health")
    public ResponseEntity<Map<String, String>> health() {
        Map<String, String> health = new HashMap<>();
        health.put("status", "UP");
        health.put("service", "user-service");
        return ResponseEntity.ok(health);
    }
}
```

## KrakenD Features Configuration

### 1. Rate Limiting

```json
"extra_config": {
  "qos/ratelimit/router": {
    "max_rate": 100,
    "client_max_rate": 10,
    "strategy": "ip"
  }
}
```

### 2. Circuit Breaker

```json
"extra_config": {
  "qos/circuit-breaker": {
    "interval": 60,
    "timeout": 10,
    "max_errors": 5,
    "log_status_change": true
  }
}
```

### 3. JWT Authentication

```json
"extra_config": {
  "auth/validator": {
    "alg": "RS256",
    "jwk_url": "http://auth-service:8084/.well-known/jwks.json",
    "roles_key": "roles",
    "roles": ["user", "admin"],
    "issuer": "https://your-auth-domain.com"
  }
}
```

### 4. Response Aggregation

```json
{
  "endpoint": "/api/dashboard/{user_id}",
  "backend": [
    {
      "url_pattern": "/users/{user_id}",
      "host": ["http://user-service:8081"],
      "group": "user"
    },
    {
      "url_pattern": "/orders/user/{user_id}",
      "host": ["http://order-service:8082"],
      "group": "orders"
    },
    {
      "url_pattern": "/notifications/{user_id}",
      "host": ["http://notification-service:8084"],
      "group": "notifications"
    }
  ]
}
```

### 5. Request/Response Manipulation

```json
{
  "endpoint": "/api/products/{id}",
  "backend": [
    {
      "url_pattern": "/products/{id}",
      "host": ["http://product-service:8083"],
      "allow": ["id", "name", "price", "description"],
      "deny": ["internal_cost", "supplier_id"]
    }
  ]
}
```

### 6. CORS Configuration

```json
{
  "endpoint": "/api/public/products",
  "extra_config": {
    "security/cors": {
      "allow_origins": ["http://localhost:3000", "https://yourdomain.com"],
      "allow_methods": ["GET", "POST", "PUT", "DELETE"],
      "allow_headers": ["Content-Type", "Authorization"],
      "expose_headers": ["Content-Length"],
      "max_age": "12h",
      "allow_credentials": true
    }
  }
}
```

## Running the Setup

### 1. Start Services with Docker Compose

```bash
docker-compose up -d
```

### 2. Validate KrakenD Configuration

```bash
docker run --rm -v "$PWD:/etc/krakend/" devopsfaith/krakend:latest check -c /etc/krakend/krakend.json
```

### 3. Test the Gateway

```bash
# Test user endpoint
curl http://localhost:8080/api/users/1

# Test with JWT
curl -H "Authorization: Bearer <your-jwt-token>" \
     http://localhost:8080/api/orders

# Test aggregated endpoint
curl http://localhost:8080/api/user-profile/1
```

## Monitoring and Metrics

### Enable Prometheus Metrics

```json
"extra_config": {
  "telemetry/opencensus": {
    "sample_rate": 100,
    "reporting_period": 1,
    "exporters": {
      "prometheus": {
        "port": 9091,
        "namespace": "krakend",
        "tag_host": false,
        "tag_path": true,
        "tag_method": true,
        "tag_statuscode": false
      }
    }
  }
}
```

### Access Metrics

```bash
curl http://localhost:9091/metrics
```

## Best Practices

1. **Service Discovery**: Use static hosts in Docker Compose or integrate with Consul/Eureka
2. **Timeouts**: Set appropriate timeouts for each backend (default: 3s)
3. **Circuit Breaker**: Enable for external services to prevent cascading failures
4. **Rate Limiting**: Protect services from abuse
5. **Caching**: Cache frequently accessed, rarely changing data
6. **Security**: Always validate JWTs for protected endpoints
7. **Logging**: Enable structured logging for debugging
8. **Health Checks**: Implement health endpoints in all services
9. **Versioning**: Include API version in endpoints (/api/v1/users)
10. **Documentation**: Keep KrakenD config in version control

## Troubleshooting

### Check KrakenD logs
```bash
docker logs krakend-container
```

### Verify service connectivity
```bash
docker exec krakend-container curl http://user-service:8081/actuator/health
```

### Debug mode
```bash
docker run -p 8080:8080 -v "$PWD:/etc/krakend/" \
  devopsfaith/krakend:latest run -d -c /etc/krakend/krakend.json
```

## Example Project Structure

```
my-microservices/
├── docker-compose.yml
├── krakend.json
├── user-service/
│   ├── src/
│   ├── pom.xml
│   └── Dockerfile
├── order-service/
│   ├── src/
│   ├── pom.xml
│   └── Dockerfile
└── product-service/
    ├── src/
    ├── pom.xml
    └── Dockerfile
```

## Next Steps

1. Set up your Spring Boot microservices
2. Create the krakend.json configuration
3. Set up Docker Compose
4. Test individual endpoints
5. Add authentication/authorization
6. Enable monitoring and logging
7. Implement rate limiting
8. Add circuit breakers for resilience

KrakenD provides a powerful, performant API Gateway solution that integrates seamlessly with Spring Boot microservices!
