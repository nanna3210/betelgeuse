---
notion_page_id: 3f5db6aa-17a8-8193-8c9a-e8fea14b9278
---
Perfect 👊  
Now we enter the **core of authentication systems**.

You are building a banking app.  
So this must be crystal clear.

---

# 🔐 What Is a JWT Token?

JWT = **JSON Web Token**

It is:

> A signed string that proves the identity of a user.

Instead of storing session in server memory, we give the client a signed token.

---

# 🧠 Simple Real-Life Analogy

Think of JWT like:

🪪 **A digitally signed ID card**

- It contains your identity
    
- It is signed by the server
    
- Anyone can read it
    
- But nobody can modify it (without breaking signature)
    

---

# 🏗 Structure of a JWT

A JWT has 3 parts:

```plaintext
HEADER.PAYLOAD.SIGNATURE
```

Example:

```plaintext
eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9
.
eyJzdWIiOiIxMjM0NSIsInVzZXJuYW1lIjoibmFubmEiLCJleHAiOjE3MDAwMDAwMDB9
.
SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c
```

---

## 🔹 1️⃣ Header

Contains:

```json
{
  "alg": "HS256",
  "typ": "JWT"
}
```

Tells:

- Algorithm used for signing
    

---

## 🔹 2️⃣ Payload

Contains user data:

```json
{
  "sub": "userId",
  "username": "nanna",
  "exp": 1700000000
}
```

Important fields:

- `sub` → subject (user id)
    
- `exp` → expiry time
    
- `iat` → issued at
    

⚠ Payload is NOT encrypted.  
Anyone can decode it.  
It is only signed.

---

## 🔹 3️⃣ Signature

Created using:

```plaintext
HMACSHA256(
  base64(header) + "." + base64(payload),
  secret_key
)
```

If someone modifies payload → signature breaks → token invalid.

---

# 🔥 What Is Access Token?

Access Token = Short-lived JWT

Example:

- Valid for 15 minutes
    
- Used for API calls
    

Client sends:

```http
Authorization: Bearer <access_token>
```

Server:

- Verifies signature
    
- Checks expiration
    
- Extracts userId
    
- Allows request
    

---

# 🧠 Why Short Expiry?

Because if stolen:

- Damage is limited
    
- Token dies quickly
    

---

# 🔁 What Is Refresh Token?

Refresh Token = Long-lived token used to get new access token.

Example:

- Valid for 7 days
    
- Stored more securely (HttpOnly cookie ideally)
    

---

# 🏗 Why Do We Need Two Tokens?

Because we want:

|Problem|Solution|
|---|---|
|Access token expires quickly|Refresh token gives new one|
|Reduce DB session storage|Stateless JWT|
|Security|Short lifetime|

---

# 🏗 Full Login + Token Flow

```mermaid
flowchart TD
  A[User Login] --> B[Server Validates Credentials]
  B --> C[Create Access Token]
  B --> D[Create Refresh Token]
  C --> E[Return to Client]
  D --> E

  E --> F[Client Calls API with Access Token]
  F --> G[Server Validates Access Token]

  C --> H[Access Token Expires]
  H --> I[Client Uses Refresh Token]
  I --> J[Server Issues New Access Token]
```

---

# 🧠 Why Not Only One Token?

If access token lasts 7 days:

- If stolen → attacker has 7 days access
    
- No way to revoke easily
    

So we use:

- Short-lived access token
    
- Longer refresh token stored safely
    

---

# 🔐 Security Best Practice

Access Token:

- Stored in memory or secure storage
    
- Sent in Authorization header
    

Refresh Token:

- Stored in HttpOnly cookie
    
- Rotated on every refresh
    

---

# 🏗 How Your Code Creates Them

In your login:

```java
jwtTokenProvider.createAccessToken(user.getId())
jwtTokenProvider.createRefreshToken(user.getId())
```

Access token:

- Contains user id
    
- Short expiry
    

Refresh token:

- Contains user id
    
- Longer expiry
    
- Often stored in DB for revocation
    

---

# 🧠 What Happens When Access Token Expires?

Client sends request → 401 Unauthorized

Client then calls:

```http
POST /auth/refresh
```

With refresh token.

Server:

- Validates refresh token
    
- Issues new access token
    
- Optionally rotates refresh token
    

---

# 💣 Why Refresh Token Rotation Matters

If attacker steals old refresh token:

- If rotation is enabled → old one becomes invalid
    
- If not → attacker can use it
    

Banks MUST rotate refresh tokens.

---

# 🎯 Summary

|Token|Purpose|Lifetime|Used For|
|---|---|---|---|
|Access Token|Authenticate API requests|Short|Every API call|
|Refresh Token|Get new access token|Long|When access expires|

---

# 🧠 Very Important Concept

JWT makes your system:

- Stateless
    
- Scalable
    
- No server session memory needed
    

That’s why microservices love JWT.

---

# 🔥 Final Simple Definition

JWT = Signed identity card  
Access Token = Temporary access pass  
Refresh Token = Pass renewal card

---

If you want next, we can:

- 🔥 Build refresh token endpoint step-by-step
    
- 🧠 Explain JWT signature mathematically
    
- ⚡ Explain token revocation strategy for banking
    
- 🏗 Show production-grade login + refresh architecture
    

Tell me which direction you want.