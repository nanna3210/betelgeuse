---
notion_page_id: 3f5db6aa-17a8-8148-af16-da5dfc719934
---

Sure! A **JWT (JSON Web Token)** has **three parts**, each separated by a dot (`.`). Each part is **Base64Url encoded**. Here's a simple breakdown:

---

## 1️⃣ Header

- **Purpose:** Describes the type of token and the signing algorithm.
    
- **Typical fields (JSON):**
    

```json
{
  "alg": "HS256",  // Signing algorithm (HMAC SHA256)
  "typ": "JWT"     // Type of token
}
```

- **Example (Base64Url encoded):**  
    `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9`
    

---

## 2️⃣ Payload

- **Purpose:** Contains the **claims** — information about the user or token.
    
- **Claims types:**
    
    - **Registered claims** (standard, optional but recommended)
        
        - `iss` → issuer (who issued the token)
            
        - `sub` → subject (user id)
            
        - `exp` → expiration timestamp
            
        - `iat` → issued at timestamp
            
    - **Public claims** → custom, agreed upon by parties
        
        - e.g., `name`, `role`, `email`
            
    - **Private claims** → specific to your application
        

**Example payload:**

```json
{
  "sub": "1234567890",
  "name": "Alice",
  "role": "admin",
  "iat": 1700000000
}
```

- **Example (Base64Url encoded):**  
    `eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkFsaWNlIiwicm9sZSI6ImFkbWluIiwiaWF0IjoxNzAwMDAwMDAwfQ`
    

---

## 3️⃣ Signature

- **Purpose:** Verify the token was **not tampered** and optionally confirm **who issued it**.
    
- **How it’s created:**
    

```
signature = HMACSHA256(
    base64UrlEncode(header) + "." + base64UrlEncode(payload),
    secret_key
)
```

- If using **RSA/ECDSA**, the private key is used to sign.
    
- **Example (Base64Url encoded):**  
    `SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c`
    

---

### ✅ Putting it together

```
HEADER.PAYLOAD.SIGNATURE
```

**Example JWT:**

```
eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9
.
eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkFsaWNlIiwicm9sZSI6ImFkbWluIiwiaWF0IjoxNzAwMDAwMDAwfQ
.
SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c
```

- The first two parts are **readable if decoded** (Base64 → JSON).
    
- The signature ensures no one can change header/payload without knowing the secret/private key.
    

---

If you want, I can make a **tiny diagram showing JWT as three stacked boxes** to visualize **Header → Payload → Signature** and how it works in HTTP requests.

Do you want me to do that?