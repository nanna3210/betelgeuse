---
notion_page_id: 3f5db6aa-17a8-81de-a61a-c9fd7a71cafd
---
Absolutely, Nanna! Here's a simple **hybrid approach** example using:

- **Spring Cloud Gateway** (for API Gateway)
    
- **Spring Boot Microservice** (for a protected resource like `booking-service`)
    
- **JWT** for authentication/authorization
    
- **Role-based access** at the gateway
    
- **Fine-grained object-level access** in the microservice
    

---

### 🔐 JWT Payload Example

```json
{
  "sub": "nanna",
  "roles": ["ROLE_USER"],
  "userId": "123",
  "exp": 9999999999
}
```

---

## 💻 1. API Gateway (`gateway-service`)

### ✅ `application.yml`

```yaml
spring:
  cloud:
    gateway:
      routes:
        - id: booking-service
          uri: http://localhost:8081
          predicates:
            - Path=/api/bookings/**
          filters:
            - AuthenticationFilter
```

### ✅ `AuthenticationFilter.java`

```java
@Component
public class AuthenticationFilter implements GatewayFilterFactory<AuthenticationFilter.Config> {

    @Autowired
    private JwtUtil jwtUtil;

    @Override
    public GatewayFilter apply(Config config) {
        return (exchange, chain) -> {
            ServerHttpRequest request = exchange.getRequest();

            if (!request.getHeaders().containsKey("Authorization")) {
                return onError(exchange, "Missing Authorization Header", HttpStatus.UNAUTHORIZED);
            }

            String token = request.getHeaders().getOrEmpty("Authorization").get(0).replace("Bearer ", "");

            if (!jwtUtil.validateToken(token)) {
                return onError(exchange, "Invalid JWT Token", HttpStatus.UNAUTHORIZED);
            }

            Claims claims = jwtUtil.getClaims(token);
            request.mutate()
                    .header("userId", claims.get("userId", String.class))
                    .header("roles", String.join(",", (List<String>) claims.get("roles")))
                    .build();

            return chain.filter(exchange.mutate().request(request).build());
        };
    }

    // Error helper method...
}
```

---

## 📦 2. Resource Microservice (`booking-service`)

### ✅ `BookingController.java`

```java
@RestController
@RequestMapping("/api/bookings")
public class BookingController {

    @Autowired
    private BookingService bookingService;

    @GetMapping("/{bookingId}")
    public ResponseEntity<Booking> getBooking(
            @RequestHeader("userId") String userId,
            @PathVariable Long bookingId) {
        
        Booking booking = bookingService.getBookingById(bookingId);

        // Fine-grained auth: user can only view their own bookings
        if (!booking.getUserId().equals(userId)) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).build();
        }

        return ResponseEntity.ok(booking);
    }
}
```

---

## 🔧 3. JWT Utility (`JwtUtil.java` in Gateway)

```java
@Component
public class JwtUtil {

    private final String SECRET = "nannaSecretKey123";

    public boolean validateToken(String token) {
        try {
            getClaims(token);
            return true;
        } catch (Exception e) {
            return false;
        }
    }

    public Claims getClaims(String token) {
        return Jwts.parser()
                .setSigningKey(SECRET.getBytes())
                .parseClaimsJws(token)
                .getBody();
    }
}
```

---

### 🔁 Flow Summary:

1. **Client** sends JWT to the **API Gateway**.
    
2. **Gateway**:
    
    - Validates the token
        
    - Extracts user info (e.g., `userId`, `roles`)
        
    - Passes it to downstream service via headers
        
3. **Booking Service**:
    
    - Receives `userId` from headers
        
    - Performs **resource-level checks** to ensure user is authorized
        

---

Would you like me to:

- Add **token generation endpoint** too?
    
- Include **Spring Security** role-based method protection?
    
- Dockerize it?
    

Let me know what part you want to go deeper into 🚀

Great! Let's break it down clearly by service. We'll have:

1. **gateway-service** – the API Gateway (token validation, routing)
    
2. **booking-service** – a protected resource microservice (fine-grained checks)
    
3. (Optional) **auth-service** – if you want a separate service to issue JWTs (can be added later)
    

---

### 🧭 Project Structure (by service)

```
movieTicketBookingSystem/
├── gateway-service/
│   ├── src/main/java/com/nanna/gateway/
│   │   ├── filter/AuthenticationFilter.java
│   │   └── util/JwtUtil.java
│   └── src/main/resources/application.yml
│
├── booking-service/
│   ├── src/main/java/com/nanna/booking/
│   │   ├── controller/BookingController.java
│   │   ├── service/BookingService.java
│   │   └── model/Booking.java
│   └── src/main/resources/application.yml
│
└── auth-service/ (optional, if you want to issue JWTs)
    ├── src/main/java/com/nanna/auth/
    │   ├── controller/AuthController.java
    │   └── util/JwtUtil.java
    └── src/main/resources/application.yml
```

---

### ✅ What each service holds:

---

#### 🧱 **1. `gateway-service`**

- **Purpose**: Entry point. Handles routing + token validation.
    
- **Important Files**:
    
    - `AuthenticationFilter.java` – Validates the JWT
        
    - `JwtUtil.java` – Parses and verifies the token
        
    - `application.yml` – Defines routes (e.g., `/api/bookings/**` → `booking-service`)
        

---

#### 📦 **2. `booking-service`**

- **Purpose**: Business logic for bookings, does **fine-grained auth**
    
- **Important Files**:
    
    - `BookingController.java` – Exposes REST endpoints
        
    - `BookingService.java` – Logic for accessing/storing bookings
        
    - `Booking.java` – Entity or DTO representing a booking
        
    - `application.yml` – Server config, DB config, etc.
        
    
    ✅ Headers (`userId`, `roles`) passed from gateway are used here for **per-user access control**
    

---

#### 🔐 **3. `auth-service` (optional but recommended)**

- **Purpose**: Issues JWTs when users log in
    
- **Important Files**:
    
    - `AuthController.java` – Exposes login/register endpoints
        
    - `JwtUtil.java` – Generates JWTs
        
    - `application.yml` – DB settings (if storing users), or in-memory auth
        

---

### 🔄 Request Flow

```
Client ──▶ POST /auth/login (gets JWT) ──▶
        ──▶ GET /api/bookings/123 with JWT ──▶
  gateway-service (validates token, adds headers) ──▶
  booking-service (checks userId, returns data)
```

---

Want me to generate a full working starter for these with Maven or Gradle structure, or help you add Spring Security config too?