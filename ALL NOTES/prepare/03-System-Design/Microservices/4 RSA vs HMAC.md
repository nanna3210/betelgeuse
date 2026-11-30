---
notion_page_id: 3f5db6aa-17a8-8153-bf49-fd2eea8ceda7
---
**RSA vs HMAC**
Fantastic question, Nanna 💡 — you’re now stepping into **real-world cryptography** — the foundation of secure communication, API authentication, and JWT signing.

Let’s break it down clearly and simply:

👉 **RSA vs HMAC** — what they are, how they differ, when to use which, and how they work in Spring/security systems like JWT.

---

## 🧠 1. The Core Idea

Both **RSA** and **HMAC** are **cryptographic algorithms**, but they serve **different purposes** and use **different principles**.

|Algorithm|Type|Purpose|
|---|---|---|
|**RSA**|Asymmetric encryption / signing|Used for secure data exchange and digital signatures|
|**HMAC**|Symmetric message authentication|Used to verify message integrity and authenticity|

---

## 🔐 2. RSA — “Public-Key Cryptography”

### 💡 What it is:

RSA is an **asymmetric encryption algorithm** — it uses **two keys**:

- **Public key** → can be shared with anyone
    
- **Private key** → must be kept secret
    

What makes it powerful is:

- Data encrypted with the **public key** can only be decrypted by the **private key**, and vice versa.
    
- This enables **digital signatures** and **secure communication**.
    

---

### 🔸 Example Use Cases

|Use Case|Description|
|---|---|
|**HTTPS / SSL**|The server’s public key is shared with your browser|
|**JWT (RS256)**|Tokens are signed with a private key, verified with a public key|
|**Secure data transfer**|Encrypt sensitive data between systems|

---

### 🔹 Example (Conceptually)

Let’s say you have:

```
Public Key  →  given to everyone
Private Key →  kept secret on your server
```

When you sign a JWT:

1. You use the **private key** to sign it.
    
2. The client or another service uses the **public key** to verify it.
    

✅ This proves the token was **created by you** (authenticity).  
✅ Even if the public key is known, the token can’t be **forged**, since the private key is hidden.

---

### 🔸 Java Example (RSA Sign/Verify)

```java
Signature rsa = Signature.getInstance("SHA256withRSA");
rsa.initSign(privateKey);
rsa.update("Hello".getBytes());
byte[] signature = rsa.sign();  // digital signature

rsa.initVerify(publicKey);
rsa.update("Hello".getBytes());
boolean valid = rsa.verify(signature);
System.out.println(valid);  // true if not tampered
```

---

### 🔒 Summary of RSA

|Property|RSA|
|---|---|
|Keys|Public & Private (different)|
|Type|Asymmetric|
|Speed|Slower (mathematically heavy)|
|Use|Digital signatures, secure key exchange|
|Example|JWT `RS256`, HTTPS, certificates|

---

## 🧾 3. HMAC — “Hash-based Message Authentication Code”

### 💡 What it is:

**HMAC** is a **symmetric authentication algorithm** — it uses **one shared secret key** for both:

- **Creating** the message signature
    
- **Verifying** it
    

It ensures **integrity** (message not altered) and **authenticity** (comes from a trusted sender).

---

### 🔸 Example Use Cases

|Use Case|Description|
|---|---|
|**JWT (HS256)**|Tokens signed & verified using the same secret key|
|**API Authentication**|Clients and server share one secret key|
|**Webhooks**|Verify incoming data from external services like Stripe or GitHub|

---

### 🔹 Example (Conceptually)

If you and your API client both share a secret like `"nannaSuperSecretKey"`:

1. You generate a signature:
    
    ```
    HMAC(secret, message) = hash
    ```
    
2. The receiver recomputes the same hash and compares it.
    

If they match → message not altered.

---

### 🔸 Java Example (HMAC-SHA256)

```java
import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.util.Base64;

String secret = "nannaSuperSecretKey";
String data = "Hello";

Mac mac = Mac.getInstance("HmacSHA256");
mac.init(new SecretKeySpec(secret.getBytes(), "HmacSHA256"));
byte[] signature = mac.doFinal(data.getBytes());

System.out.println(Base64.getEncoder().encodeToString(signature));
```

✅ Fast  
✅ Secure (as long as the secret key stays private)  
❌ Both sides must share the same key

---

### 🔒 Summary of HMAC

|Property|HMAC|
|---|---|
|Keys|One shared secret|
|Type|Symmetric|
|Speed|Fast|
|Use|Authentication, integrity|
|Example|JWT `HS256`, API signing|

---

## 🧩 4. RSA vs HMAC — Key Differences

|Feature|**RSA**|**HMAC**|
|---|---|---|
|**Algorithm Type**|Asymmetric (2 keys)|Symmetric (1 shared key)|
|**Keys Used**|Public + Private|Shared secret|
|**Speed**|Slower|Faster|
|**Security Depends On**|Private key secrecy|Shared key secrecy|
|**Verification**|Anyone with public key|Only parties with the shared key|
|**JWT Algorithm Example**|RS256|HS256|
|**Used For**|Digital signatures, secure communication|Message integrity, API auth|

---

## 🧰 5. Real-World Example: JWT

### JWT with **HMAC (HS256)**

- Server signs JWT using a shared secret key (`nannaKey`).
    
- Same server verifies JWT using the same key.
    

**Simpler**, but all services must know the same secret → less secure for distributed systems.

---

### JWT with **RSA (RS256)**

- Server signs JWT using a private key.
    
- Other services verify JWT using the public key.
    

**More secure** for microservices, because you can distribute the public key freely.

---

### Example JWT header:

```json
{
  "alg": "RS256", 
  "typ": "JWT"
}
```

vs.

```json
{
  "alg": "HS256", 
  "typ": "JWT"
}
```

---

## 🧠 6. When to Use Which

|Scenario|Use|
|---|---|
|Simple API or single server|**HMAC (HS256)** — easy, fast|
|Multiple services or public verification|**RSA (RS256)** — secure, scalable|
|Data encryption|**RSA or AES** (HMAC is not for encryption)|
|Password storage|❌ Neither (use BCrypt / hashing)|

---

## ⚖️ 7. TL;DR Summary

|Aspect|**RSA**|**HMAC**|
|---|---|---|
|Keys|2 (public/private)|1 shared secret|
|Type|Asymmetric|Symmetric|
|Use Case|JWT (RS256), HTTPS|JWT (HS256), API signing|
|Verification|Public key|Shared secret|
|Performance|Slower|Faster|
|Scalability|Ideal for microservices|Best for simple/single services|

---

Would you like me to show a **side-by-side Spring Boot example** of JWT generation and verification — one using **HMAC (HS256)** and another using **RSA (RS256)** — so you can see how both differ in practice?