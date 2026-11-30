### Spring Cloud Bus Kya Hai? (Beginner ke Liye Hindi Mein, English Font)

**Spring Cloud Bus** ek lightweight messaging system hai jo Spring Boot applications, khas kar microservices ke beech communication ko aasan banata hai. Yeh Spring Cloud ka ek component hai jo microservices ke configuration ya state ko dynamically update karne mein madad karta hai, bina services ko restart kiye. Beginners ke liye, isse aise samjhein: jab aapke paas kai microservices hain (jaise accounts, cards, loans), aur aap ek central jagah se inki configuration (jaise database URL ya settings) update karna chahte hain, toh Spring Cloud Bus un updates ko sab services tak turant pahunchata hai.

Main isse Hindi mein, simple language aur English font mein explain karunga, aur koi purana context nahi lunga. Chaliye shuru karte hain!

---

#### Spring Cloud Bus Kya Hota Hai?
- **Definition**: Spring Cloud Bus ek messaging framework hai jo Spring Cloud Config Server ke saath kaam karta hai. Yeh microservices ko ek message broker (jaise RabbitMQ ya Kafka) ke through connect karta hai, taaki configuration changes ya events sab services mein broadcast ho sakein.
- **Kaam Kaise Karta Hai**:
  1. Aapke microservices Spring Cloud Config Server se configuration fetch karte hain (jaise accounts-prod.yml).
  2. Jab Config Server ke Git repo mein changes hote hain (jaise ek naya property add hota hai), Spring Cloud Bus yeh change sab connected services ko batata hai.
  3. Services apne aap refresh ho jate hain (using /actuator/refresh) bina restart ke.
- **Example**: Agar aapke paas 3 microservices hain—accounts, cards, aur loans—aur aap Git repo mein ek naya property (jaise `server.port: 8081`) add karte hain, toh Spring Cloud Bus yeh change teeno services tak bhej deta hai, aur woh update ho jate hain.

---

#### Spring Cloud Bus Ke Components
1. **Message Broker**:
   - Yeh ek messaging system hai jo events ya messages bhejta hai.
   - Common brokers: **RabbitMQ** (AMQP protocol) ya **Kafka** (high-throughput messaging).
   - Example: RabbitMQ ek queue banata hai jisme messages push hote hain, aur services unhe consume karte hain.
2. **Spring Cloud Config Server**:
   - Yeh central configuration store hai (jaise Git repo) jahan se services configs fetch karte hain.
   - Bus ke saath, yeh changes ko broadcast karta hai.
3. **Actuator Endpoints**:
   - Spring Boot Actuator endpoints (jaise /actuator/refresh, /actuator/bus-refresh) use hote hain services ko refresh karne ke liye.
   - /actuator/bus-refresh sab services ko ek saath update karta hai.
4. **Microservices (Clients)**:
   - Har service (jaise accounts) Config Client hota hai jo Config Server se configs leta hai aur Bus se messages sunta hai.

---

#### Spring Cloud Bus Ka Use Kyun?
- **Dynamic Configuration Updates**: Config changes (jaise database URL ya API key) ko restart ke bina apply karna.
- **Scalability**: Kai microservices ke beech ek hi message se sync karna.
- **Event Broadcasting**: Custom events (jaise user login ya order placed) ko sab services tak bhejna.
- **Example**: Ek e-commerce app mein, agar discount percentage badalta hai Git repo mein, toh Spring Cloud Bus yeh change order-service aur payment-service tak pahunchata hai.

---

#### Spring Cloud Bus Kaise Setup Karein? (Practical Example)
Chaliye ek simple Spring Boot project banate hain jisme Spring Cloud Config Server aur ek microservice (accounts) Spring Cloud Bus ke saath kaam karein. Yeh beginner-friendly hai aur runnable code hai.

##### Step 1: Prerequisites
- **Tools**: Maven, Java 17, IDE (IntelliJ/Eclipse), RabbitMQ ya Kafka installed locally (ya Docker se).
- **Dependencies**: Spring Boot 3.3.4, Spring Cloud 2023.0.3 (latest as of Sep 2025).

##### Step 2: Setup RabbitMQ (Message Broker)
- Docker se RabbitMQ chala sakte hain:
  ```bash
  docker run -d -p 5672:5672 -p 15672:15672 --name rabbitmq rabbitmq:3-management
  ```
- Access RabbitMQ dashboard: `http://localhost:15672` (user: guest, password: guest).

##### Step 3: Create Config Server
1. **Project Structure**:
   ```
   configserver/
   ├── pom.xml
   ├── src/main/java/com/example/configserver/ConfigServerApplication.java
   ├── src/main/resources/application.yml
   ```

2. **pom.xml**:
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
           <version>3.3.4</version>
       </parent>
       <dependencies>
           <dependency>
               <groupId>org.springframework.cloud</groupId>
               <artifactId>spring-cloud-config-server</artifactId>
               <version>4.1.3</version>
           </dependency>
           <dependency>
               <groupId>org.springframework.cloud</groupId>
               <artifactId>spring-cloud-starter-bus-amqp</artifactId>
               <version>4.1.3</version>
           </dependency>
           <dependency>
               <groupId>org.springframework.boot</groupId>
               <artifactId>spring-boot-starter-actuator</artifactId>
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

3. **Main Class** (`ConfigServerApplication.java`):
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

4. **application.yml** (Based on your provided config, modified for example):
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
         enabled: true  # Bus enable karein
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
           include: "*"
     endpoint:
       health:
         show-details: always
   ```

5. **Git Repository Setup**:
   - Create a public GitHub repo (e.g., `https://github.com/example/config-repo`).
   - Add a file `accounts-prod.yml`:
     ```yaml
     spring:
       config:
         activate:
           on-profile: prod
     message: "Welcome to Accounts Service (Prod)"
     ```
   - Commit and push to `main` branch.

6. **Run Config Server**:
   - `./mvnw spring-boot:run`
   - Test: `curl http://localhost:8071/accounts/prod` → Returns JSON with `message: "Welcome to Accounts Service (Prod)"`.

##### Step 4: Create Accounts Microservice
1. **Project Structure**:
   ```
   accounts/
   ├── pom.xml
   ├── src/main/java/com/example/accounts/AccountsApplication.java
   ├── src/main/resources/bootstrap.yml
   ```

2. **pom.xml**:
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
               <groupId>org.springframework.cloud</groupId>
               <artifactId>spring-cloud-starter-bus-amqp</artifactId>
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

3. **Main Class** (`AccountsApplication.java`):
   ```java
   package com.example.accounts;

   import org.springframework.beans.factory.annotation.Value;
   import org.springframework.boot.SpringApplication;
   import org.springframework.boot.autoconfigure.SpringBootApplication;
   import org.springframework.web.bind.annotation.GetMapping;
   import org.springframework.web.bind.annotation.RestController;

   @SpringBootApplication
   @RestController
   public class AccountsApplication {
       public static void main(String[] args) {
           SpringApplication.run(AccountsApplication.class, args);
       }

       @Value("${message}")
       private String message;

       @GetMapping("/message")
       public String getMessage() {
           return message;
       }
   }
   ```

4. **bootstrap.yml**:
   ```yaml
   spring:
     application:
       name: accounts
     cloud:
       config:
         uri: http://localhost:8071
         profile: prod
         fail-fast: true
     rabbitmq:
       host: localhost
       port: 5672
       username: guest
       password: guest
   server:
     port: 8080
   ```

5. **Run Accounts Service**:
   - `./mvnw spring-boot:run`
   - Test: `curl http://localhost:8080/message` → Returns "Welcome to Accounts Service (Prod)".

##### Step 5: Test Spring Cloud Bus
1. **Update Git Repo**:
   - Edit `accounts-prod.yml` in GitHub repo, change `message` to "Updated Prod Message".
   - Commit and push to `main`.

2. **Trigger Bus Refresh**:
   - On Config Server: `curl -X POST http://localhost:8071/actuator/bus-refresh`
   - This sends a message via RabbitMQ to all services (accounts in this case).

3. **Verify Update**:
   - `curl http://localhost:8080/message` → Returns "Updated Prod Message" (without restarting accounts service).
   - Logs mein dekhein: Accounts service mein "RefreshScopeRefreshedEvent" trigger hoga.

##### Step 6: Add More Services (Optional)
- Cards aur loans ke liye same process repeat karein (alag ports: 8081, 8082).
- Bus ek hi refresh call se sabko update karega.

#### Spring Cloud Bus Ke Benefits
- **No Restarts**: Config changes apply hote hain bina services restart kiye.
- **Scalability**: Kai services ek saath sync ho jate hain.
- **Ease of Use**: /actuator/bus-refresh se ek call mein sab update.

#### Common Issues Aur Fixes
- **RabbitMQ Not Running**: Docker se start karein ya check karein port 5672 open hai.
- **Git Repo Empty**: Ensure `accounts-prod.yml` exists in repo.
- **Refresh Nahi Hua**: Check logs for RabbitMQ connection errors. Verify `spring-cloud-starter-bus-amqp` dependency.

#### Beginners Ke Liye Tips
- RabbitMQ ke bajaye Kafka bhi use kar sakte hain (dependency `spring-cloud-starter-bus-kafka`).
- Actuator endpoints explore karein: /actuator/health, /actuator/bus-refresh.
- Docker Compose se Config Server aur services ko orchestrate karein:
  ```yaml
  version: '3.8'
  services:
    rabbitmq:
      image: rabbitmq:3-management
      ports:
        - "5672:5672"
        - "15672:15672"
    configserver:
      build: ./configserver
      ports:
        - "8071:8071"
      depends_on:
        - rabbitmq
    accounts:
      build: ./accounts
      ports:
        - "8080:8080"
      depends_on:
        - configserver
        - rabbitmq
  ```

Yeh setup se Spring Cloud Bus ka concept clear hona chahiye. Config changes ke saath play karke dekhein! Koi issue ho toh logs ya error share karein.