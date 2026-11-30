---
notion_page_id: 3f5db6aa-17a8-818f-8e77-e3606bce32aa
---
The reason it’s called a **JSON Web Token (JWT)** is actually very straightforward — it’s all about the **format and content** of the token:

---

## 1. **JSON**

- The payload of the token (the information it carries) is stored in **JSON format**.
    
- This is human-readable, structured, and language-independent.
    
- Example payload:
    

```json
{
  "sub": "1234567890",
  "name": "Alice",
  "role": "admin",
  "iat": 1700000000
}
```

Here:

- `sub` → subject (user id)
    
- `name` → user name
    
- `role` → user role
    
- `iat` → issued at (timestamp)
    

---

## 2. **Web**

- It is designed to be sent **over the web** (HTTP headers, query params, cookies, etc.).
    
- Commonly used in web authentication (Bearer tokens in `Authorization` header) and API security.
    

---

## 3. **Token**

- It’s a **self-contained token**:
    
    - Encodes identity and other claims.
        
    - Can be verified using a secret (HMAC) or public/private key (RSA/ECDSA).
        
- “Token” here just means a string you can pass around to prove identity and claims.
    

---

## 4. **Putting it together**

- **JSON** → the content is structured in JSON.
    
- **Web** → meant to travel safely in web requests.
    
- **Token** → it carries identity/claims in a signed/encrypted way.
    

So `JWT = JSON + Web + Token`.

---

### Extra: Typical JWT structure

A JWT is **three parts** separated by dots:

```
HEADER.PAYLOAD.SIGNATURE
```

- **Header** → type of token & signing algorithm (JSON)
    
- **Payload** → claims / user info (JSON)
    
- **Signature** → used to verify integrity & authenticity
    

Example:

```
eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9
.
eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkFsaWNlIiwicm9sZSI6ImFkbWluIiwiaWF0IjoxNzAwMDAwMDAwfQ
.
SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c
```

- First two parts are **JSON objects**, base64-encoded.
    
- Signature ensures no one tampered with it.
    

---

If you want, I can **draw a tiny diagram showing JWT as Header → Payload → Signature** with how it’s sent in HTTP — it makes it super visual.

Do you want me to do that?