### Spring Cloud Bus Setup aur Configuration Refresh Steps Hindi Mein

Theek hai, main aapke diye steps ko ekdum clear aur systematic tareeke se implement karunga, Hindi mein aur English font mein. Main purana context bhool kar ek naya Spring Cloud Bus setup karunga, jisme Config Server aur clients (accounts, cards, loans) honge, RabbitMQ ke saath. Har step ko practically implement karunga, code ke saath, aur end mein test karunga. Last mein Mermaid diagram banakar different stages (jaise pushing config to GitHub) dikhayunga. Chaliye shuru karte hain!

---

### Steps to Implement Spring Cloud Bus for Configuration Refresh

#### Step 1: Add Actuator Dependency in Config Server aur Sabhi Clients Mein
Actuator dependency add karne se `/actuator/refresh` aur `/actuator/bus-refresh` endpoints enable hote hain, jo configuration refresh ke liye zaroori hain.

**Config Server (configserver/pom.xml)**:
```xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>
    <groupId>com.example</groupId>
    <artifactId>configserver</artifactId>
    <version>0.0.1-SNAPSHOT</version>
    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.3.4</version> <!-- Latest as of Sep 2025 -->
    </parent>
    <dependencies>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-config-server</artifactId>
            <version>4.1.3</version>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-actuator</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-bus-amqp</artifactId>
            <version>4.1.3</version>
        </dependency>
    </dependencies>
    <build>
        <plugins>
            <plugin>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-maven-plugin</artifactId>
            </plugin>
        </plugins>
    </build>
</project>
```

**Client (accounts/pom.xml, same for cards, loans)**:
```xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>
    <groupId>com.example</groupId>
    <artifactId>accounts</artifactId>
    <version>0.0.1-SNAPSHOT</version>
    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.3.4</version>
    </parent>
    <dependencies>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-config</artifactId>
            <version>4.1.3</version>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-web</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-actuator</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-bus-amqp</artifactId>
            <version>4.1.3</version>
        </dependency>
    </dependencies>
    <build>
        <plugins>
            <plugin>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-maven-plugin</artifactId>
            </plugin>
        </plugins>
    </build>
</project>
```
- **Note**: `cards` aur `loans` ke liye bhi same `pom.xml`, bas `<artifactId>` change karo (cards, loans).

#### Step 2: Enable BusRefresh API
BusRefresh API (`/actuator/bus-refresh`) enable karne ke liye Actuator endpoints expose karte hain aur Spring Cloud Bus ko enable karte hain.

**Config Server (configserver/src/main/resources/application.yml)**:
```yaml
spring:
  application:
    name: configserver
  profiles:
    active: git
  cloud:
    config:
      server:
        git:
          uri: https://github.com/example/config-repo.git
          default-label: main
          timeout: 5
          clone-on-start: true
          force-pull: true
    bus:
      enabled: true
  rabbitmq:
    host: localhost
    port: 5672
    username: guest
    password: guest
server:
  port: 8071
management:
  endpoints:
    web:
      exposure:
        include: "*"  # Bus-refresh aur refresh enable
  endpoint:
    health:
      show-details: always
logging:
  level:
    org.springframework.cloud: DEBUG
```

**Client (accounts/src/main/resources/bootstrap.yml, same for cards, loans)**:
```yaml
spring:
  application:
    name: accounts
  cloud:
    config:
      uri: http://localhost:8071
      profile: prod
      fail-fast: true
    bus:
      enabled: true
  rabbitmq:
    host: localhost
    port: 5672
    username: guest
    password: guest
server:
  port: 8080
management:
  endpoints:
    web:
      exposure:
        include: "*"  # Bus-refresh aur refresh ke liye
```

- **Note**: `cards` mein `server.port: 8081`, `loans` mein `8082`. `spring.application.name` bhi alag (cards, loans).

#### Step 3: Add Spring Cloud Dependency in Config Server aur Sabhi Clients Mein
Spring Cloud dependencies upar ke `pom.xml` mein already add ki gayi hain:
- Config Server: `spring-cloud-config-server`, `spring-cloud-starter-bus-amqp`.
- Clients: `spring-cloud-starter-config`, `spring-cloud-starter-bus-amqp`.
- Version: 4.1.3 (Spring Cloud 2023.0.3, compatible with Spring Boot 3.3.4).

#### Step 4: Setup RabbitMQ
RabbitMQ message broker ke liye zaroori hai Spring Cloud Bus ke events broadcast karne ke liye.

- **Install RabbitMQ**:
  ```bash
  docker run -d -p 5672:5672 -p 15672:15672 --name rabbitmq rabbitmq:3-management
  ```
- **Verify**: Browser mein `http://localhost:15672` kholo, login with `guest/guest`. RabbitMQ dashboard dekh sakte hain.
- **Note**: Ensure port 5672 (AMQP) aur 15672 (management UI) free hain.

#### Step 5: Configure RabbitMQ in Sabhi Clients
Upar ke `application.yml` (Config Server) aur `bootstrap.yml` (clients) mein RabbitMQ config already add ki hai:
- `spring.rabbitmq.host: localhost`
- `spring.rabbitmq.port: 5672`
- `spring.rabbitmq.username: guest`
- `spring.rabbitmq.password: guest`
Yeh config sab services mein same rahegi, kyunki sab RabbitMQ se connect karenge.

#### Step 6: Setup Config Server aur Client Code
**Config Server Main Class (configserver/src/main/java/com/example/configserver/ConfigServerApplication.java)**:
```java
package com.example.configserver;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cloud.config.server.EnableConfigServer;

@SpringBootApplication
@EnableConfigServer
public class ConfigServerApplication {
    public static void main(String[] args) {
        SpringApplication.run(ConfigServerApplication.class, args);
    }
}
```

**Client Main Class (accounts/src/main/java/com/example/accounts/AccountsApplication.java)**:
```java
package com.example.accounts;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cloud.context.config.annotation.RefreshScope;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@SpringBootApplication
@RestController
@RefreshScope  // Refresh ke liye zaroori
public class AccountsApplication {
    public static void main(String[] args) {
        SpringApplication.run(AccountsApplication.class, args);
    }

    @Value("${message:Default Message}")
    private String message;

    @GetMapping("/message")
    public String getMessage() {
        return message;
    }
}
```
- **Note**: `cards` aur `loans` ke liye same code, bas package (`com.example.cards`, `com.example.loans`) aur ports alag.

**Git Repo Setup**:
- GitHub par ek repo banayein (`https://github.com/example/config-repo`).
- `accounts-prod.yml` add karein:
  ```yaml
  spring:
    config:
      activate:
        on-profile: prod
  message: "Welcome to Accounts Service (Prod)"
  ```
- Commit aur push to `main`.

#### Step 7: Test the Setup
1. **Start RabbitMQ**:
   ```bash
   docker start rabbitmq
   ```

2. **Start Config Server**:
   - In `configserver`: `./mvnw spring-boot:run`
   - Logs check karein: "Cloning repository", "Tomcat started on port 8071".
   - Test: `curl http://localhost:8071/accounts/prod`
     - Expected JSON: `{"message": "Welcome to Accounts Service (Prod)"}`

3. **Start Clients**:
   - In `accounts`: `./mvnw spring-boot:run`
   - In `cards` (port 8081): `./mvnw spring-boot:run -Dserver.port=8081`
   - In `loans` (port 8082): `./mvnw spring-boot:run -Dserver.port=8082`
   - Test: `curl http://localhost:8080/message` → "Welcome to Accounts Service (Prod)"

4. **Test Configuration Refresh**:
   - Git repo mein `accounts-prod.yml` update karein:
     ```yaml
     message: "Updated Prod Message"
     ```
   - Commit aur push.
   - Config Server par: `curl -X POST http://localhost:8071/actuator/bus-refresh`
   - Test sab clients par:
     - `curl http://localhost:8080/message` → "Updated Prod Message"
     - Same for cards (8081), loans (8082).
   - Logs mein dekhein: "RefreshScopeRefreshedEvent" sab services mein.

#### Step 8: Mermaid Diagram for Stages
Main ek Mermaid diagram banata hun jo Spring Cloud Bus ke stages dikhata hai, including pushing config to GitHub.

<xaiArtifact artifact_id="7d8eab3b-8261-4eba-bdfb-c9f354a91c49" artifact_version_id="3f2ce438-a104-418a-ae6f-79a3de7a6865" title="SpringCloudBusFlow.mmd" contentType="text/mermaid">

```mermaid
graph TD
    A[Stage 1: Push Config to GitHub Repo] -->|Update accounts-prod.yml| B[GitHub Repo: config-repo]
    B -->|Clone/Pull| C[Config Server]
    C -->|Detect Changes| D[Message Broker: RabbitMQ]
    D -->|Broadcast via Spring Cloud Bus| E[Accounts Service]
    D -->|Broadcast| F[Cards Service]
    D -->|Broadcast| G[Loans Service]
    C -->|POST /actuator/bus-refresh| D
    E -->|Refresh Config| H[Updated message: 'Updated Prod Message']
    F -->|Refresh Config| I[Updated Config]
    G -->|Refresh Config| J[Updated Config]
```

</xaiArtifact>

**Stages Explained**:
- **Stage 1: Push Config to GitHub Repo**: User `accounts-prod.yml` mein changes karta hai (jaise `message` update) aur GitHub par push karta hai.
- **Stage 2: Config Server Pulls Changes**: Config Server Git repo se changes clone/pull karta hai (force-pull: true ke wajah se).
- **Stage 3: Trigger Bus Refresh**: `/actuator/bus-refresh` call Config Server se RabbitMQ ko message bhejta hai.
- **Stage 4: Broadcast via RabbitMQ**: Spring Cloud Bus message ko sab services (accounts, cards, loans) tak broadcast karta hai.
- **Stage 5: Services Refresh**: Sab services apne configs refresh karte hain aur new properties apply hote hain.

#### Additional Notes
- **Disadvantages**: RabbitMQ ka setup extra complexity hai; agar broker down ho to refresh fail ho sakta hai.
- **Kafka ke saath**: `spring-cloud-starter-bus-amqp` ko `spring-cloud-starter-bus-kafka` se replace karein, aur `spring.kafka.bootstrap-servers: localhost:9092` set karein.
- **Test Thoroughly**: Multiple updates push karke dekhein ki sab services sync mein hain.

Agar koi error aaye (jaise RabbitMQ connect nahi ho raha ya refresh nahi ho raha), logs share karein!