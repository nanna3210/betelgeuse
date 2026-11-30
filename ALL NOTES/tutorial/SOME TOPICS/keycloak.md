---
notion_page_id: 3f5db6aa-17a8-8186-b654-f592868509ea
---
Alright — now let’s build a **REAL INDUSTRY FLOW** 🔥  
This is exactly how **Spring Boot + Keycloak (or Okta)** works in production.

---

# 🚀 🔐 Real Project Flow (End-to-End)

## 🎯 Big Picture

```mermaid
sequenceDiagram
    participant U as User
    participant FE as Frontend (Angular)
    participant KC as Keycloak (IAM)
    participant BE as Spring Boot API

    U->>FE: Click Login
    FE->>KC: Redirect to Login Page
    KC->>U: Ask Username + Password
    U->>KC: Submit Credentials
    KC->>KC: Authenticate User
    KC->>FE: Return JWT Token
    FE->>BE: API Call with Token
    BE->>BE: Validate Token (Spring Security)
    BE->>FE: Response (Allowed / Denied)
```

---

# 🧠 Step-by-Step Explanation

---

## 🟢 1. User Clicks Login

- User opens your app (Angular)
    
- Clicks **Login**
    

```text
Frontend → Redirects to Keycloak
```

---

## 🟡 2. Keycloak Handles Authentication

- Keycloak shows login page
    
- User enters:
    
    - username
        
    - password
        
    - OTP (in real apps)
        

👉 Keycloak verifies identity

---

## 🔵 3. Keycloak Generates JWT Token

After successful login:

👉 Keycloak returns:

- `access_token` (JWT)
    
- `refresh_token`
    

---

## 🧾 Sample JWT (VERY IMPORTANT)

```json
{
  "sub": "user123",
  "realm_access": {
    "roles": ["USER"]
  },
  "exp": 1712345678
}
```

👉 This contains:

- user identity
    
- roles
    
- expiry
    

---

## 🟠 4. Frontend Calls Backend

```http
GET /api/accounts
Authorization: Bearer <JWT_TOKEN>
```

---

## 🔴 5. Spring Security Validates Token

Spring Boot does:

- Check signature
    
- Check expiry
    
- Extract roles
    

```java
http
  .authorizeHttpRequests(auth -> auth
      .requestMatchers("/admin/**").hasRole("ADMIN")
      .anyRequest().authenticated()
  )
  .oauth2ResourceServer(oauth -> oauth.jwt());
```

---

## 🟣 6. Authorization Happens

|Role|Access|
|---|---|
|USER|View account|
|ADMIN|Approve loans|

---

## 🟢 7. Response Sent

- Allowed → Data returned ✅
    
- Not allowed → 403 ❌
    

---

# 🏗️ Real Architecture (Microservices)

```mermaid
graph TD
    A[Frontend - Angular]
    B[Keycloak]
    C[API Gateway]
    D[Booking Service]
    E[Payment Service]

    A --> B
    A --> C
    C --> D
    C --> E
    D --> B
    E --> B
```

---

# 🔥 Real Banking Example

### Scenario: Check Balance

1. User logs in via Keycloak
    
2. Gets JWT
    
3. Calls:
    
    ```
    GET /accounts/balance
    ```
    
4. Spring Boot checks:
    
    - Is token valid? ✅
        
    - Has role CUSTOMER? ✅
        
5. Returns balance 💰
    

---

# ⚙️ Real Config (Spring Boot)

## application.yml

```yaml
spring:
  security:
    oauth2:
      resourceserver:
        jwt:
          issuer-uri: http://localhost:8080/realms/movie-realm
```

---

## 🔐 Security Config

```java
@Bean
SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
    http
        .authorizeHttpRequests(auth -> auth
            .requestMatchers("/admin/**").hasRole("ADMIN")
            .anyRequest().authenticated()
        )
        .oauth2ResourceServer(oauth -> oauth.jwt());

    return http.build();
}
```

---

# 🧠 What is Happening Internally (IMPORTANT)

👉 Spring Security does NOT call Keycloak every time

✔️ It:

- Downloads public key once
    
- Verifies JWT locally
    

👉 This makes system **FAST ⚡**

---

# 🔥 Advanced Concepts (Interview Level)

## ✅ Stateless Authentication

- No session stored
    
- Everything in JWT
    

---

## ✅ Token Validation

- Signature verification
    
- Expiry check
    
- Claims extraction
    

---

## ✅ Role Mapping

- `realm_access.roles` → Spring roles
    

---

# 🎯 Real-Time Use Case (Your Project)

👉 Movie Booking System

- Login → Keycloak
    
- Token → Angular stores
    
- API → Spring Boot validates
    
- Roles → USER / ADMIN
    

---

# 🧠 Interview-Ready Answer

> In a real-world system, authentication is handled by an IAM provider like Keycloak, which issues JWT tokens after login. The frontend sends this token with each request, and Spring Boot applications use Spring Security to validate the token and enforce authorization based on roles.

---

# ⚠️ Common Mistakes

❌ Calling Keycloak for every request  
❌ Storing sessions in backend  
❌ Not validating token properly

---

# 🚀 Next Level (Where You Become Expert)

If you want, next I can show:

### 🔥 Deep Topics:

- JWT structure (header + payload + signature)
    
- Role mapping issue (very common bug)
    
- Refresh token flow
    
- API Gateway security (VERY IMPORTANT)
    

---

Just say:  
👉 **“go deeper (JWT + roles + gateway)”** 🚀