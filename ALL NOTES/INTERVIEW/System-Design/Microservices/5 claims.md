---
notion_page_id: 3f5db6aa-17a8-81a1-aea7-f0ea2ce13c30
---
In **JWT (JSON Web Token)**, **claims** are pieces of information (key–value pairs) stored inside the token’s payload.  
They describe the **user**, **token properties**, and **permissions** — basically _what the token is about_.

Let’s break it down clearly 👇

---

### 🧱 Structure of a JWT

A JWT has **three parts**:

```
Header.Payload.Signature
```

Example:

```
eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.
eyJzdWIiOiJubmFuYSIsImV4cCI6MTcyOTA3OTM5NywiaWF0IjoxNzI5MDc1Nzk3fQ.
iMEV8kYy_B3dQhZ3OWe3NqzFevK5a6bDReZK7uSwz40
```

The **payload** section (middle part) contains all the **claims**.

---

### 🔸 Types of Claims

#### 1. **Registered Claims** (Standard ones)

These are predefined keys suggested by the JWT specification.

|Claim|Meaning|
|---|---|
|`iss`|**Issuer** – who created/signed the token|
|`sub`|**Subject** – usually the user or entity ID|
|`aud`|**Audience** – who the token is intended for|
|`exp`|**Expiration Time** – when the token will expire|
|`nbf`|**Not Before** – token is not valid before this time|
|`iat`|**Issued At** – when the token was issued|
|`jti`|**JWT ID** – unique identifier for this token|

Example:

```json
{
  "iss": "movie-service",
  "sub": "nanna",
  "aud": "booking-service",
  "exp": 1729079397,
  "iat": 1729075797
}
```

---

#### 2. **Public Claims**

These are custom claims that can be added by anyone, but should be unique to avoid collision.

Example:

```json
{
  "role": "ADMIN",
  "department": "Finance"
}
```

---

#### 3. **Private Claims**

These are **custom claims** agreed upon between two parties — usually your backend and frontend — not registered or public.

Example:

```json
{
  "userId": 101,
  "email": "nanna@example.com",
  "permissions": ["READ_BOOKINGS", "CREATE_PAYMENTS"]
}
```

---

### 🧩 Example Full Payload

```json
{
  "iss": "auth-server",
  "sub": "nanna",
  "iat": 1729075797,
  "exp": 1729085797,
  "role": "USER",
  "userId": 123,
  "email": "nanna@example.com"
}
```

---

### 🔐 How Claims Are Used

When your backend receives a JWT:

1. It **verifies the signature** to ensure the token wasn’t tampered with.
    
2. It **extracts claims** (like `sub`, `role`, `exp`) to identify the user and their access rights.
    
3. If the `exp` time is passed, the token is **rejected**.
    

---

### ✅ Example in Code (Spring Boot)

```java
String token = jwtService.generateToken(userDetails);

Claims claims = Jwts.parserBuilder()
    .setSigningKey(secretKey)
    .build()
    .parseClaimsJws(token)
    .getBody();

String username = claims.getSubject(); // same as sub
Date expiration = claims.getExpiration();
String role = (String) claims.get("role");
```

---

### 🧠 Summary

|Type|Defined By|Example|Purpose|
|---|---|---|---|
|Registered|JWT Standard|`sub`, `exp`, `iat`|Token management|
|Public|Developer-defined|`role`, `email`|Common user info|
|Private|Custom (agreed parties)|`userId`, `permissions`|App-specific data|

---

Would you like me to show you how to **add and read claims** in a Spring Boot JWT security filter (with example code)?