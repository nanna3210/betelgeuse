---
notion_page_id: 3f5db6aa-17a8-8157-98c2-ca5bf5de051a
---
why OAuth2 makes it so much simpler
💯 Exactly, Nanna — you got it **spot on!**  
Let’s unpack that a bit so you understand **why OAuth2 makes it so much simpler** than traditional username/password authentication.

---

## 🧠 Why OAuth2 Simplifies Authentication in Spring Boot

In **traditional authentication** (e.g. username/password login):  
you have to manually implement a lot of stuff:

- 🧩 `UserDetails` / `UserDetailsService`
    
- 🧩 `PasswordEncoder`
    
- 🧩 `AuthenticationManager`
    
- 🧩 `DaoAuthenticationProvider`
    
- 🧩 Database tables for users & roles
    
- 🧩 Login endpoints and controllers
    

That’s great for custom or in-house logins, but it’s **a lot of boilerplate**.

---

## 🚀 With OAuth2 (Spring Boot Starter)

When you use an **OAuth2/OpenID Connect provider** like **Auth0, Google, GitHub, Keycloak, Okta**, etc.—  
you **outsource the authentication** to that provider.

So your app doesn’t handle username/password at all.  
The external provider does the heavy lifting (login, password management, MFA, etc.).

---

### ✅ What You Actually Need in Code

That’s where you’re absolutely right — you basically just do this:

#### 1️⃣ Add dependency

```xml
<dependency>
  <groupId>org.springframework.boot</groupId>
  <artifactId>spring-boot-starter-oauth2-client</artifactId>
</dependency>
```

#### 2️⃣ Configure application.yml / application.properties

Example (for Google login):

```yaml
spring:
  security:
    oauth2:
      client:
        registration:
          google:
            client-id: YOUR_GOOGLE_CLIENT_ID
            client-secret: YOUR_GOOGLE_CLIENT_SECRET
            scope:
              - openid
              - profile
              - email
        provider:
          google:
            issuer-uri: https://accounts.google.com
```

#### 3️⃣ Security Configuration

```java
@Bean
public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
    http
        .authorizeHttpRequests(auth -> auth
            .requestMatchers("/", "/public/**").permitAll()
            .anyRequest().authenticated()
        )
        .oauth2Login(Customizer.withDefaults()); // 👈 This enables OAuth2 login
    return http.build();
}
```

And that’s it. ✅

Spring Security automatically:

- Redirects to Google/Auth0 login page
    
- Handles callback (`/login/oauth2/code/...`)
    
- Fetches tokens
    
- Populates the `SecurityContext` with an authenticated user
    

No `UserDetailsService`, no `AuthenticationManager`, no `Provider` setup.  
All that is replaced by the OAuth2 client and its token exchange logic.

---

## 🧩 What Happens Under the Hood

1. User clicks “Login with Google/Auth0”.
    
2. Spring Security redirects them to the provider’s login page.
    
3. After successful login, provider redirects back with an **authorization code**.
    
4. Spring Security exchanges that code for **access + ID tokens**.
    
5. The tokens are stored in session; user is considered authenticated.
    

---

## 💡 Advantages of This Approach

✅ No passwords in your DB  
✅ No custom authentication logic  
✅ Supports social & enterprise logins easily  
✅ Less code, less maintenance, more security  
✅ Integrates easily with JWT/OIDC tokens

---

## ⚠️ When You _Still Need_ Custom Code

- When you want to **map external user info** (from token) to your internal DB user record.
    
- When you want to **add custom claims** or **roles mapping**.
    
- When you’re building **resource servers (APIs)** that validate tokens instead of redirecting to login.
    

---

Would you like me to show how the **OAuth2 login tokens (ID + Access tokens)** are received and how to extract user info (like email, name, etc.) from them after login?
Excellent question, Nanna 🌟 — yes, when you dive deeper into **OAuth2 and OpenID Connect (OIDC)** integration, you start seeing many properties like  
`authorization-uri`, `token-uri`, `jwk-set-uri`, `issuer-uri`, `user-info-uri`, and more.

Let’s go through **each one**, what it means, and when it’s used — so you can truly understand how Spring Security uses them under the hood 👇

---

## ⚙️ OAuth2 / OIDC Core Properties in Spring Boot

These properties are usually defined under:

```yaml
spring:
  security:
    oauth2:
      client:
        registration:
          google:           # client registration name
            client-id: ...
            client-secret: ...
            scope: ...
        provider:
          google:           # provider name
            authorization-uri: ...
            token-uri: ...
            user-info-uri: ...
            jwk-set-uri: ...
            issuer-uri: ...
```

---

## 🔍 Let’s understand each property

### 1️⃣ `authorization-uri`

- 📍 **Used for:** Redirecting the user to the provider’s login/consent page.
    
- 📘 **Part of:** OAuth2 Authorization Code flow (Step 1)
    
- 🧭 **Example:**
    
    ```
    https://accounts.google.com/o/oauth2/v2/auth
    ```
    
- When user clicks “Login with Google”, Spring redirects to this URL with query parameters like `client_id`, `redirect_uri`, `response_type=code`, and `scope`.
    

---

### 2️⃣ `token-uri`

- 📍 **Used for:** Exchanging the **authorization code** for **tokens** (Access + ID token)
    
- 📘 **Part of:** OAuth2 Authorization Code flow (Step 2)
    
- 🧭 **Example:**
    
    ```
    https://oauth2.googleapis.com/token
    ```
    
- Spring automatically sends:
    
    ```http
    POST /token
    Content-Type: application/x-www-form-urlencoded
    grant_type=authorization_code
    code=...
    client_id=...
    client_secret=...
    redirect_uri=...
    ```
    
- Response contains:
    
    ```json
    {
      "access_token": "...",
      "id_token": "...",
      "refresh_token": "...",
      "expires_in": 3600
    }
    ```
    

---

### 3️⃣ `user-info-uri`

- 📍 **Used for:** Fetching the user’s profile information from the provider.
    
- 🧭 **Example:**
    
    ```
    https://openidconnect.googleapis.com/v1/userinfo
    ```
    
- Spring uses the **Access Token** to call this endpoint:
    
    ```http
    GET /userinfo
    Authorization: Bearer <access_token>
    ```
    
- Returns user info like:
    
    ```json
    {
      "sub": "12345",
      "email": "nanna@gmail.com",
      "name": "Nanna Dash",
      "picture": "https://..."
    }
    ```
    
- This populates `OAuth2User` in Spring Security.
    

---

### 4️⃣ `jwk-set-uri`

- 📍 **Used for:** Validating **JWT tokens’ signatures**.
    
- JWK = JSON Web Key (a public key set used to verify JWT signatures).
    
- 🧭 **Example:**
    
    ```
    https://www.googleapis.com/oauth2/v3/certs
    ```
    
- When Spring receives an ID token (JWT), it fetches the public key from here and verifies the signature to ensure the token is genuine.
    

---

### 5️⃣ `issuer-uri`

- 📍 **Used for:** Auto-configuration shortcut.
    
- Instead of defining all URIs manually, you can just provide the `issuer-uri`:
    
    ```yaml
    spring.security.oauth2.client.provider.google.issuer-uri: https://accounts.google.com
    ```
    
- Spring Security will **automatically discover** the rest (`authorization-uri`, `token-uri`, `userinfo-uri`, `jwk-set-uri`) using the OIDC discovery endpoint:
    
    ```
    https://accounts.google.com/.well-known/openid-configuration
    ```
    

---

### 6️⃣ `jws-alg` / `id-token-signing-alg`

- 📍 **Used for:** Declaring which algorithm the provider uses to **sign JWTs**.
    
- Examples:
    
    - `RS256` (RSA + SHA256) → public/private key
        
    - `HS256` (HMAC + SHA256) → shared secret
        
- Spring uses this to verify ID token integrity.
    

---

### 7️⃣ `token-type`

- Defines the type of token expected. Usually `"Bearer"`.
    
- You’ll see it in headers like:
    
    ```
    Authorization: Bearer <access_token>
    ```
    

---

### 8️⃣ `scope`

- Lists what permissions you’re requesting.
    
- Examples:
    
    ```
    scope: openid, profile, email
    ```
    
- Each scope gives the app limited access to user data (principle of least privilege).
    

---

### 9️⃣ `redirect-uri`

- The URI in your app where the provider redirects after successful login.
    
- Usually something like:
    
    ```
    http://localhost:8080/login/oauth2/code/google
    ```
    
- Spring Security automatically registers this endpoint.
    

---

## 🧭 Summary Table

|Property|Purpose|Example|
|---|---|---|
|`authorization-uri`|Login & consent redirection|[https://accounts.google.com/o/oauth2/v2/auth](https://accounts.google.com/o/oauth2/v2/auth)|
|`token-uri`|Exchange code for tokens|[https://oauth2.googleapis.com/token](https://oauth2.googleapis.com/token)|
|`user-info-uri`|Get user details|[https://openidconnect.googleapis.com/v1/userinfo](https://openidconnect.googleapis.com/v1/userinfo)|
|`jwk-set-uri`|Verify JWT signature|[https://www.googleapis.com/oauth2/v3/certs](https://www.googleapis.com/oauth2/v3/certs)|
|`issuer-uri`|Auto-discovery root URL|[https://accounts.google.com](https://accounts.google.com/)|
|`redirect-uri`|Redirect after login|[http://localhost:8080/login/oauth2/code/google](http://localhost:8080/login/oauth2/code/google)|

---

### 🧠 TL;DR:

When you configure OAuth2 in Spring Boot, you can either:

- **Use `issuer-uri` only** → Spring will auto-discover everything, OR
    
- **Manually define each URI** (authorization, token, userinfo, jwk) for custom providers.
    

---

Would you like me to show you a **real example** of configuring a **custom OAuth2 provider (like your own Spring Boot Authorization Server)** using these properties? That will make all of these URIs clear in action.