---
notion_page_id: 3f5db6aa-17a8-8138-8eaa-d90d697fcff3
---
Perfect, Nav — let’s implement this **end-to-end Spring Boot Redis caching solution for OTP storage**. The requirements are:

- Store OTPs in Redis.
    
- TTL = 2 minutes (auto-expire).
    
- Invalidate after expiry or manual deletion.
    
- Functional flow: generate OTP → store → validate → expire.
    

## 📦 Step 1: Dependencies

Add Redis starter in `pom.xml`:

xml

```java
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-redis</artifactId>
</dependency>
```

## ⚙️ Step 2: Redis Configuration

Configure Redis connection in `application.yml`:

yaml

```java
spring:
  redis:
    host: localhost
    port: 6379
    timeout: 60000
```

## 🛠️ Step 3: Redis Template Bean

We’ll use `StringRedisTemplate` for simplicity.

java

```java
@Configuration
public class RedisConfig {
    @Bean
    public StringRedisTemplate redisTemplate(RedisConnectionFactory connectionFactory) {
        return new StringRedisTemplate(connectionFactory);
    }
}
```

## 🔐 Step 4: OTP Service

Handles generation, storage, validation, and expiry.

java

```java
@Service
public class OtpService {

    private final StringRedisTemplate redisTemplate;

    public OtpService(StringRedisTemplate redisTemplate) {
        this.redisTemplate = redisTemplate;
    }

    // Generate OTP
    public String generateOtp(String userId) {
        String otp = String.valueOf(new Random().nextInt(900000) + 100000); // 6-digit
        redisTemplate.opsForValue().set("OTP:" + userId, otp, Duration.ofMinutes(2));
        return otp;
    }

    // Validate OTP
    public boolean validateOtp(String userId, String inputOtp) {
        String key = "OTP:" + userId;
        String cachedOtp = redisTemplate.opsForValue().get(key);

        if (cachedOtp != null && cachedOtp.equals(inputOtp)) {
            redisTemplate.delete(key); // invalidate after success
            return true;
        }
        return false;
    }
}
```

## 🌐 Step 5: REST Controller

Expose endpoints for OTP generation and validation.

java

```java
@RestController
@RequestMapping("/otp")
public class OtpController {

    private final OtpService otpService;

    public OtpController(OtpService otpService) {
        this.otpService = otpService;
    }

    @PostMapping("/generate/{userId}")
    public ResponseEntity<String> generateOtp(@PathVariable String userId) {
        String otp = otpService.generateOtp(userId);
        return ResponseEntity.ok("OTP for user " + userId + ": " + otp);
    }

    @PostMapping("/validate/{userId}")
    public ResponseEntity<String> validateOtp(@PathVariable String userId,
                                              @RequestParam String otp) {
        boolean valid = otpService.validateOtp(userId, otp);
        return valid ? ResponseEntity.ok("OTP validated successfully!")
                     : ResponseEntity.status(HttpStatus.UNAUTHORIZED).body("Invalid or expired OTP");
    }
}
```

## 📊 Flow Diagram

Here’s the OTP lifecycle:

mermaid

```mermaid
sequenceDiagram
    participant User
    participant Controller
    participant OtpService
    participant Redis

    User->>Controller: POST /otp/generate/{userId}
    Controller->>OtpService: generateOtp(userId)
    OtpService->>Redis: set OTP:userId with TTL=2min
    Redis-->>OtpService: OK
    OtpService-->>Controller: OTP generated
    Controller-->>User: Return OTP

    User->>Controller: POST /otp/validate/{userId}?otp=123456
    Controller->>OtpService: validateOtp(userId, otp)
    OtpService->>Redis: get OTP:userId
    Redis-->>OtpService: 123456
    OtpService->>Redis: delete OTP:userId
    OtpService-->>Controller: Valid
    Controller-->>User: OTP validated successfully
```

## ✅ Key Functional Requirements Covered

- **TTL = 2 minutes** → auto-expiry handled by Redis.
    
- **Manual invalidation** → delete after successful validation.
    
- **Security** → OTP stored only in Redis, not DB.
    
- **Scalability** → Redis distributed cache supports multiple app instances.
    

This is a **production-ready skeleton**. You can extend it with:

- **Rate limiting** (prevent brute force).
    
- **SMS/Email integration** (send OTP to user).
    
- **Audit logging** (track OTP usage).
    

Would you like me to extend this into a **multi-level caching setup (Caffeine + Redis)** for OTPs, so you get ultra-fast local validation plus distributed resilience?