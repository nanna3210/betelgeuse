---
notion_page_id: 3f5db6aa-17a8-81ed-a738-e9f966f8c2c1
---
```java 
version: '3.8'

  

services:

  # KrakenD API Gateway

  krakend:

    image: devopsfaith/krakend:2.5

    container_name: krakend-gateway

    ports:

      - "8080:8080"

      - "8090:8090"  # Metrics endpoint

    volumes:

      - ./krakend.json:/etc/krakend/krakend.json

    command: ["run", "-d", "-c", "/etc/krakend/krakend.json"]

    depends_on:

      - user-service

      - order-service

      - product-service

    networks:

      - microservices-network

    restart: unless-stopped

  

  # User Service

  user-service:

    build:

      context: ./user-service

      dockerfile: Dockerfile

    container_name: user-service

    ports:

      - "8081:8081"

    environment:

      - SPRING_PROFILES_ACTIVE=docker

      - SERVER_PORT=8081

      - SPRING_APPLICATION_NAME=user-service

    networks:

      - microservices-network

    healthcheck:

      test: ["CMD", "curl", "-f", "http://localhost:8081/actuator/health"]

      interval: 30s

      timeout: 10s

      retries: 3

      start_period: 40s

    restart: unless-stopped

  

  # Order Service

  order-service:

    build:

      context: ./order-service

      dockerfile: Dockerfile

    container_name: order-service

    ports:

      - "8082:8082"

    environment:

      - SPRING_PROFILES_ACTIVE=docker

      - SERVER_PORT=8082

      - SPRING_APPLICATION_NAME=order-service

    networks:

      - microservices-network

    healthcheck:

      test: ["CMD", "curl", "-f", "http://localhost:8082/actuator/health"]

      interval: 30s

      timeout: 10s

      retries: 3

      start_period: 40s

    restart: unless-stopped

  

  # Product Service

  product-service:

    build:

      context: ./product-service

      dockerfile: Dockerfile

    container_name: product-service

    ports:

      - "8083:8083"

    environment:

      - SPRING_PROFILES_ACTIVE=docker

      - SERVER_PORT=8083

      - SPRING_APPLICATION_NAME=product-service

    networks:

      - microservices-network

    healthcheck:

      test: ["CMD", "curl", "-f", "http://localhost:8083/actuator/health"]

      interval: 30s

      timeout: 10s

      retries: 3

      start_period: 40s

    restart: unless-stopped

  

  # Optional: Prometheus for monitoring

  prometheus:

    image: prom/prometheus:latest

    container_name: prometheus

    ports:

      - "9090:9090"

    volumes:

      - ./prometheus.yml:/etc/prometheus/prometheus.yml

      - prometheus-data:/prometheus

    command:

      - '--config.file=/etc/prometheus/prometheus.yml'

      - '--storage.tsdb.path=/prometheus'

    networks:

      - microservices-network

    restart: unless-stopped

  

  # Optional: Grafana for visualization

  grafana:

    image: grafana/grafana:latest

    container_name: grafana

    ports:

      - "3000:3000"

    environment:

      - GF_SECURITY_ADMIN_PASSWORD=admin

    volumes:

      - grafana-data:/var/lib/grafana

    networks:

      - microservices-network

    depends_on:

      - prometheus

    restart: unless-stopped

  

networks:

  microservices-network:

    driver: bridge

  

volumes:

  prometheus-data:

  grafana-data:
```