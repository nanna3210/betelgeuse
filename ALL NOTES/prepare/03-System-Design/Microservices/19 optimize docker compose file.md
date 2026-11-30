### Docker-Compose.yml Ko Optimize Karne Ke Liye Common Properties Ko Externalize Aur Import Kaise Karein

Ha, bilkul! Aapke docker-compose.yml file ko optimize karne ke liye common properties (jaise environment variables, healthcheck configs, network settings) ko ek separate file mein externalize kar sakte hain aur unhe import kar sakte hain. Yeh approach code duplication kam karta hai, maintenance aasan karta hai, aur configuration ko reusable banata hai. Main aapke previous docker-compose.yml (configserv, accounts, cards, loans, RabbitMQ) ko optimize karunga by externalizing common properties aur dikhayunga kaise import karna hai. Yeh sab Hindi mein, English font mein, aur beginner-friendly tareeke se hoga.

#### Externalizing Common Properties Kya Hai?
- **Definition**: Common properties (jaise environment variables ya healthcheck settings) jo sab services mein same hain, unhe ek alag YAML file mein define karte hain. Fir main docker-compose.yml mein us file ko import karte hain.
- **Kaise Kaam Karta Hai**: Docker Compose ke version 3.8 mein `env_file` ya `extends` jaise features use karke external configs import karte hain. Alternately, separate YAML file ko `include` ya `merge` kar sakte hain.
- **Benefits**:
  - **Less Duplication**: Ek hi jagah common configs change karne se sab services update ho jate hain.
  - **Maintainability**: Configs centralized hote hain, errors kam hote hain.
  - **Reusability**: Multiple projects mein same config file use kar sakte hain.

#### Aapke Docker-Compose.yml Mein Kya Optimize Karein?
Aapke previous file mein yeh common properties hain jo externalize kar sakte hain:
1. **Environment Variables**: SPRING_PROFILES_ACTIVE, SPRING_CLOUD_CONFIG_URI, SPRING_RABBITMQ_HOST, etc.
2. **Healthcheck Configs**: interval, timeout, retries, start_period jo sab services mein same hain.
3. **Network**: app-network jo sab services use karte hain.
4. **RabbitMQ Configs**: Host, port, username, password jo configserv aur clients mein repeat hote hain.

#### Optimized Docker-Compose.yml Kaise Banayein?
Main do files banayunga:
1. **common-config.yml**: Common properties yahaan define honge.
2. **docker-compose.yml**: Main file jo common-config.yml ko import karega.

##### Step 1: Common Properties Ko Externalize Karein
**common-config.yml**:
```yaml
# Common properties for all services
environment:
  SPRING_RABBITMQ_HOST: rabbitmq
  SPRING_RABBITMQ_PORT: 5672
  SPRING_RABBITMQ_USERNAME: guest
  SPRING_RABBITMQ_PASSWORD: guest
healthcheck:
  interval: 10s
  timeout: 5s
  retries: 5
  start_period: 30s
networks:
  app-network:
    driver: bridge
```

##### Step 2: Optimized Docker-Compose.yml
**docker-compose.yml**:
```yaml
version: '3.8'

services:
  rabbitmq:
    image: rabbitmq:3-management
    container_name: rabbitmq
    ports:
      - "5672:5672"
      - "15672:15672"
    healthcheck:
      test: ["CMD", "rabbitmq-diagnostics", "ping"]
      interval: 10s
      timeout: 5s
      retries: 5
      start_period: 20s
    networks:
      - app-network

  configserv:
    build:
      context: ./configserv
    container_name: configserv
    ports:
      - "8071:8071"
    depends_on:
      rabbitmq:
        condition: service_healthy
    environment:
      - SPRING_PROFILES_ACTIVE=git
      - SPRING_CLOUD_CONFIG_SERVER_GIT_URI=https://github.com/example/config-repo.git
    env_file:
      - common-config.yml  # Common environment variables import
    healthcheck:
      test: ["CMD-SHELL", "curl -f http://localhost:8071/actuator/health || exit 1"]
      interval: ${HEALTHCHECK_INTERVAL:-10s}  # Use env var or default
      timeout: ${HEALTHCHECK_TIMEOUT:-5s}
      retries: ${HEALTHCHECK_RETRIES:-5}
      start_period: ${HEALTHCHECK_START_PERIOD:-30s}
    networks:
      - app-network

  accounts:
    build:
      context: ./accounts
    container_name: accounts
    ports:
      - "8080:8080"
    depends_on:
      configserv:
        condition: service_healthy
    environment:
      - SPRING_PROFILES_ACTIVE=prod
      - SPRING_CLOUD_CONFIG_URI=http://configserv:8071
    env_file:
      - common-config.yml
    healthcheck:
      test: ["CMD-SHELL", "curl -f http://localhost:8080/actuator/health || exit 1"]
      interval: ${HEALTHCHECK_INTERVAL:-10s}
      timeout: ${HEALTHCHECK_TIMEOUT:-5s}
      retries: ${HEALTHCHECK_RETRIES:-5}
      start_period: ${HEALTHCHECK_START_PERIOD:-30s}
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
        condition: service_healthy
    environment:
      - SPRING_PROFILES_ACTIVE=prod
      - SPRING_CLOUD_CONFIG_URI=http://configserv:8071
    env_file:
      - common-config.yml
    healthcheck:
      test: ["CMD-SHELL", "curl -f http://localhost:8081/actuator/health || exit 1"]
      interval: ${HEALTHCHECK_INTERVAL:-10s}
      timeout: ${HEALTHCHECK_TIMEOUT:-5s}
      retries: ${HEALTHCHECK_RETRIES:-5}
      start_period: ${HEALTHCHECK_START_PERIOD:-30s}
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
        condition: service_healthy
    environment:
      - SPRING_PROFILES_ACTIVE=prod
      - SPRING_CLOUD_CONFIG_URI=http://configserv:8071
    env_file:
      - common-config.yml
    healthcheck:
      test: ["CMD-SHELL", "curl -f http://localhost:8082/actuator/health || exit 1"]
      interval: ${HEALTHCHECK_INTERVAL:-10s}
      timeout: ${HEALTHCHECK_TIMEOUT:-5s}
      retries: ${HEALTHCHECK_RETRIES:-5}
      start_period: ${HEALTHCHECK_START_PERIOD:-30s}
    networks:
      - app-network

networks:
  app-network:
    external: false  # Network defined in common-config.yml
```

#### Explanation of Optimization
1. **Externalized Properties**:
   - **common-config.yml** mein:
     - **Environment**: RabbitMQ-related variables (host, port, username, password) sab services ke liye common.
     - **Healthcheck**: interval, timeout, retries, start_period sab ke liye same, taaki duplication na ho.
     - **Network**: app-network sab ke liye shared.
   - **env_file**: Har service mein `common-config.yml` import kiya gaya, jo environment variables inject karta hai.
   - **Healthcheck Variables**: interval, timeout, etc. ko environment variables (${HEALTHCHECK_INTERVAL}) se replace kiya, taaki ek jagah change karne se sab update ho.

2. **Changes in docker-compose.yml**:
   - **env_file**: Har service (configserv, accounts, cards, loans) mein `env_file: - common-config.yml` add kiya, jo RabbitMQ configs import karta hai.
   - **Healthcheck Optimization**: Healthcheck parameters ko variables se link kiya, jisse common-config.yml mein ek change se sab services ke healthchecks update ho jayein.
   - **Network**: app-network ko common-config.yml se reference kiya, lekin docker-compose.yml mein bhi define rakha for clarity.

3. **Advantages of This Approach**:
   - **Reduced Duplication**: RabbitMQ configs aur healthcheck settings ek jagah define hote hain.
   - **Easy Maintenance**: Common configs change karne ke liye sirf common-config.yml edit karo.
   - **Scalability**: Naye services add karne mein sirf env_file include karna hoga.
   - **Flexibility**: Environment variables (${HEALTHCHECK_INTERVAL}) se runtime customization possible.

4. **Disadvantages**:
   - **Extra File Management**: common-config.yml ko alag manage karna padta hai.
   - **Complexity for Beginners**: env_file aur variables ka concept naye users ke liye thoda confusing ho sakta hai.
   - **Dependency on File**: Agar common-config.yml missing ho, to compose fail karega.

#### Kaise Run Karein aur Test Karein?
1. **Setup Files**:
   - Save `common-config.yml` aur `docker-compose.yml` project root mein.
   - Ensure `configserv`, `accounts`, `cards`, `loans` directories mein Dockerfile aur JAR files ready hain (jaise previous setup).

2. **Build Images**:
   ```bash
   cd configserv && ./mvnw clean package && docker build -t configserv:latest .
   cd ../accounts && ./mvnw clean package && docker build -t accounts:latest .
   cd ../cards && ./mvnw clean package && docker build -t cards:latest .
   cd ../loans && ./mvnw clean package && docker build -t loans:latest .
   ```

3. **Run Compose**:
   ```bash
   docker-compose up -d
   ```

4. **Verify Dependencies**:
   - `docker-compose logs -f` se dekhein ki rabbitmq pahle start hota hai, fir configserv (jab rabbitmq healthy), fir accounts/cards/loans (jab configserv healthy).
   - Healthcheck: `docker inspect --format '{{json .State.Health}}' configserv`—healthy status dekhein.

5. **Test Services**:
   - Config Server: `curl http://localhost:8071/accounts/prod`
   - Accounts: `curl http://localhost:8080/message`
   - Cards/Loans: Same for 8081/8082.

6. **Test Config Refresh**:
   - Git repo mein `accounts-prod.yml` update karein (`message: "Updated"`).
   - `curl -X POST http://localhost:8071/actuator/bus-refresh`.
   - Sab services par new message reflect hona chahiye.

#### Mermaid Diagram for Optimized Setup
<xaiArtifact artifact_id="7d8eab3b-8261-4eba-bdfb-c9f354a91c49" artifact_version_id="bf1528b1-42f0-4844-b97f-a94399d806e1" title="OptimizedComposeFlow.mmd" contentType="text/mermaid">

```mermaid
graph TD
    A[Stage 1: Load common-config.yml] -->|Externalized Properties| B[Stage 2: Start RabbitMQ]
    B -->|Health Check: rabbitmq-diagnostics ping| C{RabbitMQ Healthy?}
    C -->|Yes| D[Start Configserv]
    D -->|Import common-config.yml| E[Health Check: curl /actuator/health]
    E -->|Yes| F{Configserv Healthy?}
    F -->|Yes| G[Start Accounts, Cards, Loans]
    G -->|Import common-config.yml| H[Health Check: curl /actuator/health]
    H -->|Yes| I[All Services Running]
    C -->|No| J[Retry RabbitMQ Health]
    F -->|No| K[Retry Configserv Health]
    H -->|No| L[Retry Clients Health]
```

</xaiArtifact>

**Stages Explained**:
- **Stage 1: Load common-config.yml**: Common properties (env, healthcheck, network) load hote hain.
- **Stage 2: Start RabbitMQ**: Health check pass hone ke baad.
- **Stage 3: Configserv Start**: RabbitMQ healthy hone par, common configs import karta hai.
- **Stage 4: Clients Start**: Configserv healthy hone par, common configs use karke start.
- **Retries**: Healthcheck fail hone par retry hota hai.

Yeh optimized setup se duplication kam hoga aur maintenance aasan. Test karke dekhein, koi issue ho to logs share karein!