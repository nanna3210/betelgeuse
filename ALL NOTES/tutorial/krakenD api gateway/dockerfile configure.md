---
notion_page_id: 3f5db6aa-17a8-81a4-992d-f059806baa7b
---
```java
# Multi-stage build for Spring Boot service

FROM maven:3.9-eclipse-temurin-17-alpine AS build

  

WORKDIR /app

  

# Copy pom.xml and download dependencies

COPY pom.xml .

RUN mvn dependency:go-offline -B

  

# Copy source code and build

COPY src ./src

RUN mvn clean package -DskipTests

  

# Runtime stage

FROM eclipse-temurin:17-jre-alpine

  

WORKDIR /app

  

# Create a non-root user

RUN addgroup -S spring && adduser -S spring -G spring

  

# Copy jar from build stage

COPY --from=build /app/target/*.jar app.jar

  

# Change ownership

RUN chown -R spring:spring /app

  

USER spring

  

# Health check

HEALTHCHECK --interval=30s --timeout=3s --start-period=40s --retries=3 \

  CMD wget --no-verbose --tries=1 --spider http://localhost:${SERVER_PORT:-8080}/actuator/health || exit 1

  

EXPOSE 8080

  

ENTRYPOINT ["java", "-jar", "app.jar"]
```