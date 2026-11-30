---
notion_page_id: 3f5db6aa-17a8-810d-814b-ca46694f51e4
---
```java 
server:

  port: ${SERVER_PORT:8081}

  shutdown: graceful

  

spring:

  application:

    name: ${SPRING_APPLICATION_NAME:user-service}

  lifecycle:

    timeout-per-shutdown-phase: 30s

  

# Management and Actuator endpoints

management:

  endpoints:

    web:

      exposure:

        include: health,info,metrics,prometheus

      base-path: /actuator

  endpoint:

    health:

      show-details: always

      probes:

        enabled: true

  metrics:

    export:

      prometheus:

        enabled: true

  health:

    livenessState:

      enabled: true

    readinessState:

      enabled: true

  

# Logging configuration

logging:

  level:

    root: INFO

    com.example: DEBUG

  pattern:

    console: "%d{yyyy-MM-dd HH:mm:ss} - %msg%n"

    file: "%d{yyyy-MM-dd HH:mm:ss} [%thread] %-5level %logger{36} - %msg%n"

  

---

# Docker profile

spring:

  config:

    activate:

      on-profile: docker

  

logging:

  level:

    root: INFO

    com.example: INFO

  

---

# Production profile

spring:

  config:

    activate:

      on-profile: prod

  

logging:

  level:

    root: WARN

    com.example: INFO
```