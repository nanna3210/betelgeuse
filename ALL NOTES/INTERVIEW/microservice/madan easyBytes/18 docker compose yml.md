### Docker-Compose.yml File Ka Pura Setup aur Explanation

Ha, main aapke sawal ke mutabik docker-compose.yml file ko full details ke saath explain karunga. Yeh file aapke Spring Boot microservices (configserv, accounts, cards, loans) aur RabbitMQ ke liye banaya ja raha hai, jisme health checks, depends_on, aur conditions shamil hain. Yeh ensure karega ki:
- **All Microservices Depend on Config Server**: Accounts, cards, loans configserv par depend karenge, matlab woh tab start honge jab configserv healthy ho.
- **Config Server Depend on RabbitMQ**: Configserv RabbitMQ par depend karega, kyunki Spring Cloud Bus RabbitMQ use karta hai messaging ke liye.
- **Health Checks**: Har service ke liye healthcheck define kiya jayega, jo actuator/health endpoint ko test karega (HTTP GET call se). Health check fail hone par Docker retry karega.
- **Conditions**: depends_on mein `service_healthy` condition use karenge, jisse services wait karenge jab tak dependency healthy na ho.
- **Test Commands**: Health check ke liye curl command use karenge (jaise `curl -f http://localhost:<port>/actuator/health`).

Yeh file production-ready hai, lekin local testing ke liye bhi kaam karega. Main pura file dunga, fir line-by-line explain karunga. Aap is file ko root directory mein save karke `docker-compose up` se run kar sakte hain (pahle images build karein `./mvnw clean package` se).

#### Pura Docker-Compose.yml File
```yaml
version: '3.8'  # Docker Compose version (3.8 supports health checks aur depends_on conditions)

services:
  rabbitmq:
    image: rabbitmq:3-management  # RabbitMQ image with management UI
    container_name: rabbitmq
    ports:
      - "5672:5672"  # AMQP port for messaging
      - "15672:15672"  # Management UI port
    healthcheck:
      test: ["CMD", "rabbitmq-diagnostics", "ping"]  # Health check: RabbitMQ ping command to check if broker is alive
      interval: 10s  # Har 10 seconds check karega
      timeout: 5s  # Timeout if no response
      retries: 5  # 5 retries ke baad unhealthy mana jayega
      start_period: 20s  # Startup grace period
    networks:
      - app-network  # Common network for all services

  configserv:
    build:
      context: ./configserv  # Config Server ka directory (Dockerfile yahaan se build karega)
    container_name: configserv
    ports:
      - "8071:8071"  # Config Server port
    depends_on:
      rabbitmq:
        condition: service_healthy  # Configserv wait karega jab tak RabbitMQ healthy na ho
    environment:
      - SPRING_PROFILES_ACTIVE=git  # Git profile active
      - SPRING_RABBITMQ_HOST=rabbitmq  # RabbitMQ link (container name se)
      - SPRING_RABBITMQ_PORT=5672
      - SPRING_RABBITMQ_USERNAME=guest
      - SPRING_RABBITMQ_PASSWORD=guest
    healthcheck:
      test: ["CMD-SHELL", "curl -f http://localhost:8071/actuator/health || exit 1"]  # Test command: Curl se actuator/health check karega (fail hone par exit 1)
      interval: 10s
      timeout: 5s
      retries: 5
      start_period: 30s  # Startup ke liye grace time (config clone hone tak)
    networks:
      - app-network

  accounts:
    build:
      context: ./accounts  # Accounts microservice directory
    container_name: accounts
    ports:
      - "8080:8080"  # Accounts port
    depends_on:
      configserv:
        condition: service_healthy  # Accounts wait karega jab tak configserv healthy na ho (healthy means config fetch complete aur actuator/health UP)
    environment:
      - SPRING_PROFILES_ACTIVE=prod
      - SPRING_CLOUD_CONFIG_URI=http://configserv:8071  # Config Server link (container name se)
      - SPRING_RABBITMQ_HOST=rabbitmq
      - SPRING_RABBITMQ_PORT=5672
      - SPRING_RABBITMQ_USERNAME=guest
      - SPRING_RABBITMQ_PASSWORD=guest
    healthcheck:
      test: ["CMD-SHELL", "curl -f http://localhost:8080/actuator/health || exit 1"]  # Test command: Curl se actuator/health check
      interval: 10s
      timeout: 5s
      retries: 5
      start_period: 30s  # Startup grace (config fetch hone tak)
    networks:
      - app-network

  cards:
    build:
      context: ./cards
    container_name: cards
    ports:
      - "8081:8081"
    depends_on:
      configserv:
        condition: service_healthy  # Cards bhi configserv par depend karega
    environment:
      - SPRING_PROFILES_ACTIVE=prod
      - SPRING_CLOUD_CONFIG_URI=http://configserv:8071
      - SPRING_RABBITMQ_HOST=rabbitmq
      - SPRING_RABBITMQ_PORT=5672
      - SPRING_RABBITMQ_USERNAME=guest
      - SPRING_RABBITMQ_PASSWORD=guest
    healthcheck:
      test: ["CMD-SHELL", "curl -f http://localhost:8081/actuator/health || exit 1"]
      interval: 10s
      timeout: 5s
      retries: 5
      start_period: 30s
    networks:
      - app-network

  loans:
    build:
      context: ./loans
    container_name: loans
    ports:
      - "8082:8082"
    depends_on:
      configserv:
        condition: service_healthy  # Loans bhi configserv par depend karega
    environment:
      - SPRING_PROFILES_ACTIVE=prod
      - SPRING_CLOUD_CONFIG_URI=http://configserv:8071
      - SPRING_RABBITMQ_HOST=rabbitmq
      - SPRING_RABBITMQ_PORT=5672
      - SPRING_RABBITMQ_USERNAME=guest
      - SPRING_RABBITMQ_PASSWORD=guest
    healthcheck:
      test: ["CMD-SHELL", "curl -f http://localhost:8082/actuator/health || exit 1"]
      interval: 10s
      timeout: 5s
      retries: 5
      start_period: 30s
    networks:
      - app-network

networks:
  app-network:  # Custom network sab services ke beech communication ke liye
    driver: bridge
```

#### Docker-Compose.yml Ki Line-by-Line Explanation
1. **version: '3.8'**: Yeh Docker Compose ka version hai, jo advanced features jaise healthcheck aur service_healthy condition support karta hai.
2. **services**: Yeh section sab containers define karta hai.
   - **rabbitmq**:
     - Image: rabbitmq:3-management (management UI ke saath).
     - Ports: 5672 (messaging) aur 15672 (UI).
     - Healthcheck: `rabbitmq-diagnostics ping` command se check karta hai ki broker chal raha hai. Interval 10s, timeout 5s, retries 5, start_period 20s (startup ke liye time deta hai).
     - Yeh base service hai, koi depend nahi.
   - **configserv**:
     - Build: `./configserv` directory se build (Dockerfile assume ki hai).
     - Ports: 8071.
     - Depends_on: RabbitMQ par with `service_healthy` condition—matlab configserv tab start hoga jab RabbitMQ ka healthcheck pass ho.
     - Environment: Profiles, RabbitMQ creds (container name `rabbitmq` se link).
     - Healthcheck: `curl -f http://localhost:8071/actuator/health`—fail hone par exit 1. Yeh check karta hai ki Config Server healthy hai (configs load hue hain, actuator UP).
     - Interval 10s, etc.—same as above.
   - **accounts** (same for cards, loans):
     - Build: `./accounts` se.
     - Ports: 8080 (cards 8081, loans 8082).
     - Depends_on: Configserv par with `service_healthy`—accounts wait karega jab tak configserv ka healthcheck pass na ho (matlab config server fully started aur healthy, jaise Git clone complete).
     - Environment: Profiles, Config URI (`http://configserv:8071`—container name se link), RabbitMQ creds.
     - Healthcheck: `curl -f http://localhost:8080/actuator/health`—check karta hai ki service healthy hai (configs fetched, app running).
     - Start_period 30s: Config fetch hone tak grace time.
3. **networks**: Sab services ek common bridge network par hain, taaki woh ek-doosre se communicate kar sakein (jaise configserv se clients).

#### Conditions aur Checks Ki Details
- **Depends_on with service_healthy**: Yeh condition ensure karta hai ki dependent service (jaise accounts) tab start ho jab dependency (configserv) ka healthcheck pass ho. Docker wait karta hai jab tak healthcheck "healthy" na dikhe.
  - Sab conditions: `service_started` (sirf start hone ka wait), `service_healthy` (healthcheck pass hone ka wait), `service_completed_successfully` (sirf one-time tasks ke liye, jaise migrations—yahaan nahi use kiya).
  - Yahaan `service_healthy` use kiya kyunki configserv ko fully ready hone tak wait karna hai (configs load, Bus connected).
- **Health Check Test Commands**: Curl se actuator/health check karta hai—fail hone par (non-200 status) unhealthy. Yeh Spring Boot ke liveness/readiness probes se link karta hai (actuator/health overall health deta hai).
- **All Options aur Sab Conditions**: 
  - Interval: Check frequency.
  - Timeout: Response ka wait time.
  - Retries: Fail hone ke baad kitni baar try.
  - Start_period: Startup grace (jaise config clone hone tak).
  - Yeh sab ensure karte hain ki services sequentially start hon aur healthy hon.

#### Kaise Run Karein aur Test Karein
1. **Build Images**: Har directory mein `./mvnw clean package` aur `docker build -t <service-name>:latest .`.
2. **Run Compose**: `docker-compose up -d` (detached mode).
3. **Check Logs**: `docker-compose logs -f`—dekhenge rabbitmq healthy hone ke baad configserv start, uske baad accounts.
4. **Test Health**: `docker inspect --format '{{json .State.Health}}' configserv`—healthy status dekhein.
5. **Dependency Check**: Agar configserv health fail ho, accounts nahi start hoga.

Yeh setup se services properly orchestrate honge. Koi change chahiye to bataiye! 

#### Mermaid Diagram for Dependencies aur Health Checks
<xaiArtifact artifact_id="7d8eab3b-8261-4eba-bdfb-c9f354a91c49" artifact_version_id="1f8d9b62-5978-4f50-ba8c-adda4bbe2984" title="DockerComposeFlow.mmd" contentType="text/mermaid">

```mermaid
graph TD
    A[Stage 1: Start RabbitMQ] -->|Health Check: rabbitmq-diagnostics ping| B{RabbitMQ Healthy?}
    B -->|Yes| C[Start Configserv]
    C -->|Depends_on: service_healthy| D[Health Check: curl /actuator/health]
    D -->|Yes| E{Configserv Healthy?}
    E -->|Yes| F[Start Accounts, Cards, Loans]
    F -->|Depends_on: service_healthy on Configserv| G[Health Check: curl /actuator/health for each]
    G -->|Yes| H[All Services Running]
    B -->|No| I[Retry Health Check]
    E -->|No| J[Retry Configserv Health]
    G -->|No| K[Retry Clients Health]
```

</xaiArtifact>

**Stages Explained**:
- **Stage 1: Start RabbitMQ**: Health check se verify.
- **Stage 2: Configserv Start**: RabbitMQ healthy hone ke baad.
- **Stage 3: Clients Start**: Configserv healthy hone ke baad.
- **Retries**: Fail hone par Docker retry karta hai.

Yeh pura process hai! Test karke dekhein.