---
notion_page_id: 3f5db6aa-17a8-8191-af7e-cdc006b3bb1d
---
Got it 👍 You’re asking: _“Just like `SPRING_PROFILES_ACTIVE` and `SPRING_CONFIG_IMPORT`, what other standard environment variables can I set for Spring Boot?”_

Spring Boot automatically maps **all properties** from `application.yml/properties` into **environment variables**, using this rule:

```
spring.datasource.url → SPRING_DATASOURCE_URL
spring.jpa.hibernate.ddl-auto → SPRING_JPA_HIBERNATE_DDL_AUTO
management.endpoints.web.exposure.include → MANAGEMENT_ENDPOINTS_WEB_EXPOSURE_INCLUDE
```

(Replace `.` with `_`, make it UPPERCASE).

---

### 🔑 Commonly Used Environment Variables in Spring Boot

#### 1. **Application & Profiles**

- `SPRING_APPLICATION_NAME` → Sets the app name (used in logging, config server lookups).
    
- `SPRING_PROFILES_ACTIVE` → Active profile(s), e.g. `dev`, `prod`.
    
- `SPRING_CONFIG_IMPORT` → Import external config (config server, vault, etc.).
    

#### 2. **Server Settings**

- `SERVER_PORT` → Port the app runs on (default: `8080`).
    
- `SERVER_SERVLET_CONTEXT_PATH` → Context path, e.g. `/api`.
    

#### 3. **Database (Datasource)**

- `SPRING_DATASOURCE_URL` → JDBC URL, e.g. `jdbc:mysql://localhost:3306/dbname`.
    
- `SPRING_DATASOURCE_USERNAME` → DB username.
    
- `SPRING_DATASOURCE_PASSWORD` → DB password.
    
- `SPRING_DATASOURCE_DRIVER_CLASS_NAME` → JDBC driver, e.g. `com.mysql.cj.jdbc.Driver`.
    

#### 4. **JPA / Hibernate**

- `SPRING_JPA_HIBERNATE_DDL_AUTO` → e.g. `update`, `validate`, `none`.
    
- `SPRING_JPA_SHOW_SQL` → `true` / `false` (log SQL).
    
- `SPRING_JPA_DATABASE_PLATFORM` → e.g. `org.hibernate.dialect.MySQL8Dialect`.
    

#### 5. **Spring Cloud Config**

- `SPRING_CLOUD_CONFIG_URI` → (old way, before 2.4) config server URL.
    
- `SPRING_CONFIG_IMPORT=configserver:...` → (new way).
    

#### 6. **Logging**

- `LOGGING_LEVEL_ROOT` → Default log level (`INFO`, `DEBUG`, etc.).
    
- `LOGGING_LEVEL_COM_EXAMPLE` → Package-specific log level.
    
- `LOGGING_FILE_NAME` → File to log to, e.g. `/logs/app.log`.
    

#### 7. **Actuator / Management**

- `MANAGEMENT_ENDPOINTS_WEB_EXPOSURE_INCLUDE` → Which actuator endpoints to expose (`*` = all).
    
- `MANAGEMENT_ENDPOINTS_WEB_EXPOSURE_EXCLUDE` → Which to hide.
    
- `MANAGEMENT_SERVER_PORT` → Run actuator on a different port.
    

#### 8. **Kafka / RabbitMQ (if used)**

- `SPRING_KAFKA_BOOTSTRAP_SERVERS` → Kafka servers.
    
- `SPRING_RABBITMQ_HOST` → RabbitMQ host.
    
- `SPRING_RABBITMQ_PORT` → RabbitMQ port.
    

---

### ✅ Example in Docker Compose

```yaml
environment:
  SPRING_APPLICATION_NAME: accounts
  SPRING_PROFILES_ACTIVE: dev
  SERVER_PORT: 8080
  SPRING_DATASOURCE_URL: jdbc:mysql://accountsdb:3306/accountsdb
  SPRING_DATASOURCE_USERNAME: root
  SPRING_DATASOURCE_PASSWORD: root
  SPRING_JPA_HIBERNATE_DDL_AUTO: update
  LOGGING_LEVEL_ROOT: DEBUG
```

---

⚡ **Tip:**  
You can override _any_ Spring Boot property via environment variables — just follow the mapping rule.

---

👉 Do you want me to create a **ready-made table** (property vs environment variable vs example value) for the most useful ones in microservices (config server, datasource, logging, actuator)? That way you’ll have a cheat sheet.