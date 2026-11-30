---
notion_page_id: 3f5db6aa-17a8-81de-bdc8-e87bf45415d9
---
Perfect — let’s break it down clearly. You’ve already seen **JWT** and **JWS**, now we’ll add **JWE** and compare them all.

---

## 1️⃣ What is JWE?

**JWE (JSON Web Encryption)** is a **secure, encrypted JWT**.

- Unlike **JWS**, which only signs the token (integrity check), **JWE encrypts the payload**, so nobody can read the claims without the decryption key.
    
- Useful when you need **confidentiality**, not just authenticity.
    

A **JWE** has **five parts** (compact serialization):

```
Header.EncryptedKey.InitializationVector.CipherText.AuthenticationTag
```

- **Header** → encryption algorithm info
    
- **EncryptedKey** → encrypted symmetric key
    
- **IV** → initialization vector for encryption
    
- **CipherText** → encrypted payload (claims)
    
- **AuthTag** → authentication tag for integrity
    

Unlike a normal JWT (which is readable after base64 decoding), JWE **cannot be read without decryption**.

---

## 2️⃣ JWT, JWS, JWE — What They Are

|Concept|Meaning|Security|Use|
|---|---|---|---|
|**JWT**|JSON Web Token (structure + claims)|None by itself|Token format to carry data|
|**JWS**|JWT + signature|Integrity + authenticity|Verify token wasn’t tampered, readable claims|
|**JWE**|JWT + encryption|Confidentiality + integrity|Hide token claims from others, ensure safe transmission|

---

### 3️⃣ Visual Representation

```
JWT = Header.Payload.Signature(optional)
JWS = JWT + Signature (signed, readable)
JWE = JWT + Encrypted Payload (encrypted + integrity)
```

- **JWT** is the format
    
- **JWS** = signed JWT → readable but tamper-proof
    
- **JWE** = encrypted JWT → unreadable but secure
    

---

### 4️⃣ Key Differences

|Feature|JWT|JWS|JWE|
|---|---|---|---|
|Readable|Yes|Yes|No (encrypted)|
|Integrity|Optional|Yes|Yes|
|Confidentiality|No|No|Yes|
|Signature|Optional|Required|Optional (can sign + encrypt)|
|Use case|Token structure|Authentication, data integrity|Sensitive token data, encrypted claims|

---

### 5️⃣ Can you combine JWS + JWE?

Yes!

- **Sign first → encrypt second** (common pattern).
    
- This way you have **integrity + confidentiality**.
    

---

### 6️⃣ Example

#### JWS (signed, readable)

```json
Header: { "alg": "HS256", "typ": "JWT" }
Payload: { "sub": "nanna", "role": "USER" }
Signature: HMACSHA256(Header + Payload)
```

Anyone can decode `Header` + `Payload`, but **cannot modify claims** without invalidating the signature.

#### JWE (encrypted)

```json
Header: { "alg": "RSA-OAEP", "enc": "A256GCM" }
EncryptedKey: <encrypted symmetric key>
IV: <initialization vector>
CipherText: <encrypted claims>
AuthTag: <tag>
```

No one can read the `CipherText` without the decryption key.

---

### 7️⃣ TL;DR Summary

|Token|What it provides|Claims readable?|
|---|---|---|
|**JWT**|Format only|Yes (just base64)|
|**JWS**|Signature → integrity|Yes, readable, tamper-proof|
|**JWE**|Encryption → confidentiality|No, encrypted|

---

If you want, I can make a **single diagram showing JWT → JWS → JWE flow** with readable/encrypted/tamper-proof markers — it helps memorize quickly.

Do you want me to make that diagram?