### Liveness aur Readiness Probes Kya Hain? (Hindi Mein, English Font)

**Liveness** aur **Readiness Probes** containerized applications (jaise Docker ya Kubernetes mein chalne wale Spring Boot microservices) ke health monitoring ke liye use hote hain. Yeh probes Kubernetes ko batate hain ki container (ya pod) healthy hai ya nahi, aur uske based par pod ko manage karta hai (jaise restart ya traffic bhejna). Yeh Spring Boot applications mein Spring Actuator ke saath integrate hote hain, khas kar jab aap microservices (jaise aapke configserver, accounts, cards, loans) Docker ya Kubernetes mein deploy karte hain.

Main isse beginner-friendly tareeke se, Hindi mein aur English font mein explain karunga. Aapke previous context (Spring Cloud Bus, Config Server, RabbitMQ, webhook) ko bhool kar naya context le raha hun. Har concept ko clearly samjhaunga, Spring Boot ke saath example dunga, aur Kubernetes configuration dikhayunga. Ant mein Mermaid diagram se visualize karunga.

---

#### Liveness Probe Kya Hai?
- **Definition**: Liveness probe check karta hai ki container "alive" hai ya nahi, yaani application properly chal raha hai ya stuck/crashed hai. Agar liveness probe fail hota hai, to Kubernetes container ko restart karta hai.
- **Use Case**: Agar aapka Spring Boot app (jaise accounts service) memory leak ya deadlock ke wajah se unresponsive ho jaye, to liveness probe isse detect karta hai aur pod restart hota hai.
- **Kaise Kaam Karta Hai**:
  - Kubernetes periodically ek endpoint (jaise Spring Actuator ka `/actuator/health/liveness`) call karta hai.
  - Agar endpoint HTTP 200 OK return karta hai, to container healthy mana jata hai.
  - Agar fail hota hai (jaise 500 error ya timeout), Kubernetes pod ko terminate aur restart karta hai.
- **Example**: Aapke accounts service mein agar database connection break ho jaye, to liveness probe fail karega, aur Kubernetes pod restart karega.

#### Readiness Probe Kya Hai?
- **Definition**: Readiness probe check karta hai ki container traffic accept karne ke liye "ready" hai ya nahi. Agar readiness probe fail hota hai, to Kubernetes us pod ko traffic nahi bhejta (lekin restart nahi karta).
- **Use Case**: Jab aapka Spring Boot app startup phase mein hai (jaise Config Server se configs fetch kar raha hai), to readiness probe fail karega taaki traffic na aaye jab tak app fully ready na ho.
- **Kaise Kaam Karta Hai**:
  - Kubernetes periodically `/actuator/health/readiness` endpoint call karta hai.
  - HTTP 200 OK hone par pod ready mana jata hai, aur traffic (jaise API requests) uske paas jata hai.
  - Fail hone par pod service se hat jata hai (lekin chalta rahta hai).
- **Example**: Agar configserver se accounts service configs fetch nahi kar pa raha, to readiness probe fail karega, aur Kubernetes traffic rok dega.

#### Liveness vs Readiness: Key Differences
| **Feature**            | **Liveness Probe**                              | **Readiness Probe**                            |
|------------------------|-----------------------------------------------|-----------------------------------------------|
| **Purpose**            | Check karta hai ki container alive hai ya nahi | Check karta hai ki container traffic ke liye ready hai ya nahi |
| **Action on Failure**  | Pod restart hota hai                          | Pod se traffic remove hota hai                |
| **Endpoint**           | `/actuator/health/liveness`                   | `/actuator/health/readiness`                  |
| **Use Case**           | Crashed ya stuck app ko fix karna             | Ensure traffic sirf ready pods ko jaye        |

#### Spring Boot Mein Liveness aur Readiness Probes Kaise Implement Karein?
Chaliye ek practical example banate hain jisme aapke Spring Boot microservices (configserver aur accounts) mein liveness aur readiness probes configure karenge. Yeh Kubernetes aur Spring Actuator ke saath kaam karega.

##### Step 1: Add Actuator Dependency
Spring Boot Actuator liveness aur readiness endpoints provide karta hai.

**pom.xml (Config Server aur Accounts ke liye)**:
```xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>
    <groupId>com.example</groupId>
    <artifactId>accounts</artifactId> <!-- configserver ke liye artifactId change karein -->
    <version>0.0.1-SNAPSHOT</version>
    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.3.4</version> <!-- Latest as of Sep 2025 -->
    </parent>
    <dependencies>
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
            <artifactId>spring-cloud-starter-config</artifactId>
            <version>4.1.3</version>
        </dependency>
        <!-- For configserver, add spring-cloud-config-server -->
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

##### Step 2: Enable Liveness aur Readiness Probes in Spring Boot
Spring Boot Actuator ke liveness aur readiness endpoints enable karne ke liye `application.yml` mein config add karein.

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
server:
  port: 8071
management:
  endpoints:
    web:
      exposure:
        include: "*"  # Liveness aur readiness endpoints expose
  health:
    livenessState:
      enabled: true  # Enable /actuator/health/liveness
    readinessState:
      enabled: true  # Enable /actuator/health/readiness
  endpoint:
    health:
      probes:
        enabled: true  # Kubernetes probes ke liye
      show-details: always
logging:
  level:
    org.springframework.cloud: DEBUG
```

**Client (accounts/src/main/resources/bootstrap.yml)**:
```yaml
spring:
  application:
    name: accounts
  cloud:
    config:
      uri: http://localhost:8071
      profile: prod
      fail-fast: true
server:
  port: 8080
management:
  endpoints:
    web:
      exposure:
        include: "*"
  health:
    livenessState:
      enabled: true
    readinessState:
      enabled: true
  endpoint:
    health:
      probes:
        enabled: true
      show-details: always
```

**Git Repo (https://github.com/example/config-repo)**:
- `accounts-prod.yml`:
  ```yaml
  spring:
    config:
      activate:
        on-profile: prod
  message: "Welcome to Accounts Service (Prod)"
  ```

##### Step 3: Spring Boot Application Code
**Config Server (configserver/src/main/java/com/example/configserver/ConfigServerApplication.java)**:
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

**Client (accounts/src/main/java/com/example/accounts/AccountsApplication.java)**:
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
@RefreshScope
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

##### Step 4: Dockerize Applications
**Dockerfile (configserver/Dockerfile)**:
```dockerfile
FROM openjdk:17-jdk-slim
WORKDIR /app
COPY target/configserver-*.jar app.jar
EXPOSE 8071
ENTRYPOINT ["java", "-jar", "app.jar"]
```

**Dockerfile (accounts/Dockerfile)**:
```dockerfile
FROM openjdk:17-jdk-slim
WORKDIR /app
COPY target/accounts-*.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
```

##### Step 5: Kubernetes Configuration with Probes
Kubernetes YAML mein liveness aur readiness probes configure karein.

**Kubernetes YAML (k8s/deployment.yaml)**:
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: configserver
spec:
  replicas: 1
  selector:
    matchLabels:
      app: configserver
  template:
    metadata:
      labels:
        app: configserver
    spec:
      containers:
      - name: configserver
        image: configserver:latest
        ports:
        - containerPort: 8071
        livenessProbe:
          httpGet:
            path: /actuator/health/liveness
            port: 8071
          initialDelaySeconds: 30
          periodSeconds: 10
          timeoutSeconds: 5
        readinessProbe:
          httpGet:
            path: /actuator/health/readiness
            port: 8071
          initialDelaySeconds: 15
          periodSeconds: 5
          timeoutSeconds: 3
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: accounts
spec:
  replicas: 1
  selector:
    matchLabels:
      app: accounts
  template:
    metadata:
      labels:
        app: accounts
    spec:
      containers:
      - name: accounts
        image: accounts:latest
        ports:
        - containerPort: 8080
        livenessProbe:
          httpGet:
            path: /actuator/health/liveness
            port: 8080
          initialDelaySeconds: 30
          periodSeconds: 10
          timeoutSeconds: 5
        readinessProbe:
          httpGet:
            path: /actuator/health/readiness
            port: 8080
          initialDelaySeconds: 15
          periodSeconds: 5
          timeoutSeconds: 3
```

**Service YAML (k8s/service.yaml)**:
```yaml
apiVersion: v1
kind: Service
metadata:
  name: configserver
spec:
  selector:
    app: configserver
  ports:
  - port: 8071
    targetPort: 8071
---
apiVersion: v1
kind: Service
metadata:
  name: accounts
spec:
  selector:
    app: accounts
  ports:
  - port: 8080
    targetPort: 8080
```

##### Step 6: Test the Setup
1. **Build aur Run Locally**:
   - Config Server: `./mvnw clean package && docker build -t configserver:latest . && docker run -p 8071:8071 configserver:latest`
   - Accounts: `./mvnw clean package && docker build -t accounts:latest . && docker run -p 8080:8080 accounts:latest`
   - Test: `curl http://localhost:8080/message` → "Welcome to Accounts Service (Prod)"

2. **Deploy to Kubernetes**:
   - `kubectl apply -f k8s/deployment.yaml`
   - `kubectl apply -f k8s/service.yaml`
   - Check pods: `kubectl get pods`
   - Test: `kubectl port-forward svc/accounts 8080:8080` aur `curl http://localhost:8080/message`

3. **Simulate Failure**:
   - Accounts app mein database URL galat karein (Git repo mein `accounts-prod.yml` update). Readiness probe fail hoga, aur traffic ruk jayega.
   - Liveness probe test ke liye app ko crash karayein (jaise invalid code). Pod restart hoga.

#### Mermaid Diagram for Liveness aur Readiness Probes
<xaiArtifact artifact_id="7d8eab3b-8261-4eba-bdfb-c9f354a91c49" artifact_version_id="7c079863-6241-49e5-a451-e4513c5afed9" title="ProbesFlow.mmd" contentType="text/mermaid">

```mermaid
graph TD
    A[Stage 1: Pod Startup] -->|Deploy Config Server & Accounts| B[Kubernetes]
    B -->|Liveness Probe: /actuator/health/liveness| C{Config Server Healthy?}
    B -->|Readiness Probe: /actuator/health/readiness| D{Config Server Ready?}
    B -->|Liveness Probe: /actuator/health/liveness| E{Accounts Healthy?}
    B -->|Readiness Probe: /actuator/health/readiness| F{Accounts Ready?}
    C -->|Yes: HTTP 200| G[Keep Running]
    C -->|No: Fail| H[Restart Pod]
    D -->|Yes: HTTP 200| I[Send Traffic]
    D -->|No: Fail| J[Block Traffic]
    E -->|Yes: HTTP 200| K[Keep Running]
    E -->|No: Fail| L[Restart Pod]
    F -->|Yes: HTTP 200| M[Send Traffic]
    F -->|No: Fail| N[Block Traffic]
```

</xaiArtifact>

**Stages Explained**:
- **Stage 1: Pod Startup**: Config Server aur Accounts pods deploy hote hain.
- **Stage 2: Liveness Probe**: Kubernetes /actuator/health/liveness check karta hai. Fail hone par pod restart.
- **Stage 3: Readiness Probe**: /actuator/health/readiness check karta hai. Fail hone par traffic block.
- **Stage 4: Traffic Management**: Ready pods ko traffic milta hai, unhealthy pods restart hote hain.

Yeh setup se liveness aur readiness probes clear hone chahiye. Test karke dekhein, koi error ho to logs share karein!