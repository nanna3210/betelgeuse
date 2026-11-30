---
notion_page_id: 3f5db6aa-17a8-815b-9814-fbb052e5c833
---
Great question 👍 — let’s go deep into **what the signature in JWT is**, **why it exists**, and **how it works** — because this is the _core part_ of JWT security.

---

## 🔐 What Is the Signature in JWT?

The **signature** is the **third part** of a JSON Web Token, and it ensures that the token:

- **Has not been tampered with** (integrity ✅)
    
- **Really came from a trusted source** (authenticity ✅)
    

It is **cryptographically generated** using a **secret key** (for HMAC) or **private key** (for RSA/ECDSA).

---

### 🧱 JWT Structure

A JWT has **3 parts**, separated by dots (`.`):

```
Header.Payload.Signature
```

Example:

```
eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9
.eyJzdWIiOiJubmFuYSIsInJvbGUiOiJVU0VSIiwiZXhwIjoxNzM5MDYzMjAwfQ
.SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c
```

---

## 🧩 How the Signature Is Created

Let’s break it step by step 👇

### 1. **Create Header (Base64-encoded JSON)**

Example:

```json
{
  "alg": "HS256",
  "typ": "JWT"
}
```

→ Base64 encoded:

```
eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9
```

### 2. **Create Payload (Base64-encoded JSON)**

Example:

```json
{
  "sub": "nanna",
  "role": "USER",
  "exp": 1739063200
}
```

→ Base64 encoded:

```
eyJzdWIiOiJubmFuYSIsInJvbGUiOiJVU0VSIiwiZXhwIjoxNzM5MDYzMjAwfQ
```

### 3. **Combine Header and Payload**

```
header.payload
```

### 4. **Sign It Using a Secret Key**

If using **HMAC-SHA256**, then:

```
HMACSHA256(
  base64UrlEncode(header) + "." + base64UrlEncode(payload),
  secret
)
```

→ Result (Base64 encoded) becomes your **signature**:

```
SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c
```

---

## 🛡️ What Does It Do?

When your backend **verifies** a JWT:

1. It takes the **Header** and **Payload** from the incoming token.
    
2. Recomputes the signature using its **secret/private key**.
    
3. Compares it with the token’s **Signature** part.
    

✅ If they match → token is valid (authentic, untampered).  
❌ If not → token is **rejected** (someone modified the payload).

---

## ⚙️ Example Algorithms

|Algorithm|Type|How it works|Use Case|
|---|---|---|---|
|`HS256`|HMAC with SHA-256|Uses one **shared secret key**|Simpler, faster|
|`RS256`|RSA with SHA-256|Uses **private key to sign**, **public key to verify**|Safer for distributed systems|
|`ES256`|ECDSA with SHA-256|Uses elliptic curve cryptography|Lightweight & secure|

---

## 🧠 Example in Code (Spring Boot + JJWT)

```java
String jwt = Jwts.builder()
    .setSubject("nanna")
    .claim("role", "USER")
    .signWith(Keys.hmacShaKeyFor(secret.getBytes()), SignatureAlgorithm.HS256)
    .compact();
```

When verifying:

```java
Claims claims = Jwts.parserBuilder()
    .setSigningKey(secret.getBytes())
    .build()
    .parseClaimsJws(jwt)
    .getBody();
```

If the signature doesn’t match → `SignatureException` is thrown.

---

## ✅ Summary

|Concept|Meaning|
|---|---|
|**Purpose**|Ensures JWT integrity & authenticity|
|**Generated From**|Base64(header) + "." + Base64(payload) + secret/private key|
|**Used For**|Verifying token wasn’t tampered|
|**Algorithms**|HS256, RS256, ES256|
|**Verification**|Server re-computes signature using secret and compares|

---

Would you like me to show you **how signature verification works internally** — e.g., how tampering with one claim breaks it — with an example?