---
notion_page_id: 3f5db6aa-17a8-8146-8498-c5b14d5eb26b
---
**JWT** and **JWS**
Excellent question, Nanna 👏 — this is one that confuses even many developers when they start working with JWTs!  
Let’s break it down very clearly and practically 👇

---

## 🧩 The Relationship Between **JWT** and **JWS**

👉 **JWT (JSON Web Token)** is a _data format_.  
👉 **JWS (JSON Web Signature)** is a _way of securing_ that data.

In short:

> **JWT is the container**,  
> **JWS is one of the ways to protect it** (by signing).

---

### 🔸 1. JWT — What It Is

A **JWT** is just a **JSON-based token** structure that carries **claims** (data about the user).

It defines:

- How the data looks (Header, Payload, Signature)
    
- How it’s encoded (Base64URL)
    
- How it’s transmitted (as a compact string)
    

Example (JWT structure):

```
Header.Payload.Signature
```

So **JWT** is the **standard format**.

---

### 🔸 2. JWS — What It Is

A **JWS (JSON Web Signature)** defines **how to digitally sign** that JWT,  
so no one can modify it without detection.

It’s a **specification under JWT** (RFC 7515).  
JWS adds the _cryptographic part_ — it tells how to generate and verify the **signature**.

So when you use:

```java
.signWith(secretKey, SignatureAlgorithm.HS256)
```

👉 You’re actually creating a **JWS** token that follows the **JWT format**.

---

### 🔸 3. The Connection Between Them

|Concept|What it is|Example|
|---|---|---|
|**JWT**|A standard _structure_ for transmitting JSON claims|`{ "sub": "nanna", "role": "USER" }`|
|**JWS**|A _security mechanism_ that signs that structure|Uses `HS256`, `RS256`, etc.|
|**Result**|A signed token in `Header.Payload.Signature` form|`eyJhbGciOi...`|

So, when you see a **normal JWT string** like this:

```
eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

—it’s actually a **JWS in compact serialization format**.

---

### 🔸 4. JWE — The Sibling of JWS

There’s also another variant called **JWE (JSON Web Encryption)**.

|Type|Purpose|
|---|---|
|**JWS**|Signs the token (protects integrity — detects tampering)|
|**JWE**|Encrypts the token (protects confidentiality — hides data)|

So:

- **JWS** = Signed JWT ✅
    
- **JWE** = Encrypted JWT 🔒
    

You can even combine both (sign first, then encrypt).

---

### 🧠 Summary

|Feature|JWT|JWS|JWE|
|---|---|---|---|
|Meaning|JSON Web Token|JSON Web Signature|JSON Web Encryption|
|Role|Token format|Digital signature for JWT|Encryption for JWT|
|Security|None by itself|Ensures **integrity**|Ensures **confidentiality**|
|Example|`{ "sub": "user" }`|`Header.Payload.Signature`|Encrypted unreadable blob|

---

### ✅ Example (Spring / JJWT)

When you do:

```java
String token = Jwts.builder()
    .setSubject("nanna")
    .signWith(secretKey, SignatureAlgorithm.HS256)
    .compact();
```

➡ You’re generating a **JWS**,  
➡ But the **output format** is **JWT**.

So in simple words:

> 🧠 Every signed JWT is technically a JWS.

---

Would you like me to show you a **visual diagram** showing how JWT, JWS, and JWE fit together in one hierarchy (RFC standard view)?