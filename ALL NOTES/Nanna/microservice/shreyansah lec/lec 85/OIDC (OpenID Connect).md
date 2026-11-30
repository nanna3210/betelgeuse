---
notion_page_id: 3f5db6aa-17a8-81d9-853b-fc46adde53ce
---
Perfect! Let’s break down **OIDC (OpenID Connect)** in a simple, structured way so you can clearly understand it and how it relates to JWT and OAuth2.

---

## 1️⃣ What is OIDC?

**OIDC (OpenID Connect)** is an **identity layer on top of OAuth 2.0**.

- OAuth 2.0 → primarily for **authorization** (granting access to resources).
    
- OIDC → adds **authentication** (verifying who the user is).
    

**In short:**

> OAuth 2.0 tells you _what the client can access_, OIDC tells you _who the user is_.

---

## 2️⃣ Why OIDC was created?

OAuth 2.0 itself **does not provide identity information**. It only issues access tokens.

- Problem: Apps need to know **user identity** (e.g., name, email, roles) to create sessions.
    
- Solution: OIDC defines a **standard way** to get identity info via a **JWT called ID Token**.
    

---

## 3️⃣ Key Components of OIDC

|Component|Description|
|---|---|
|**ID Token**|JWT that contains user identity info (claims) like `sub`, `name`, `email`.|
|**UserInfo Endpoint**|API endpoint to get additional user profile info.|
|**Scopes**|`openid` (mandatory), `profile`, `email`, `roles` (optional).|
|**Claims**|Key/value pairs inside ID token describing the user.|
|**Provider**|OIDC-compliant auth server (e.g., Keycloak, Google, Okta).|

---

## 4️⃣ Example ID Token (JWT)

```json
{
  "iss": "https://auth-server.com",
  "sub": "1234567890",
  "aud": "client-id",
  "exp": 1716190800,
  "iat": 1716187200,
  "name": "Nanna Dash",
  "email": "nanna@example.com"
}
```

- `iss` → issuer (who created the token)
    
- `sub` → subject (unique user id)
    
- `aud` → audience (client id)
    
- `exp` → expiration
    
- `iat` → issued at
    
- `name`, `email` → user info claims
    

This token is **signed** (JWS) and can optionally be **encrypted** (JWE).

---

## 5️⃣ OIDC vs OAuth2 vs JWT

|Feature|OAuth2|OIDC|JWT|
|---|---|---|---|
|Purpose|Authorization (access control)|Authentication (user identity)|Token format|
|Token|Access Token|ID Token (JWT) + Access Token|Can be JWS/JWE/JWT|
|Claims|Optional|Required (`sub`, `name`, `email`)|Depends on implementation|
|Flow|Authorization Code, Implicit, Client Credentials|Same + ID Token issuance|Transport mechanism|

---

## 6️⃣ OIDC Flow (Authorization Code Flow)

1. **Client → Auth Server**: Redirect user to login page.
    
2. **User logs in**: Auth server authenticates user.
    
3. **Auth Server → Client**: Returns **authorization code**.
    
4. **Client → Auth Server**: Exchange code for tokens.
    
    - ID Token → contains user identity
        
    - Access Token → used for API calls
        
5. **Client validates ID Token** (signature, claims).
    
6. **Client creates session** or continues with authenticated user.
    

---

## 7️⃣ Advantages of OIDC

✅ Standardized authentication across apps and providers  
✅ Works with **OAuth2 access tokens** → integrates with resource APIs  
✅ ID Token is **JWT** → easy to verify and parse  
✅ Supports **SSO (Single Sign-On)**  
✅ Allows **user info discovery** via endpoints

---

## 8️⃣ Key Terms to Remember

- **ID Token** → JWT with user identity info
    
- **Access Token** → JWT or opaque token to access APIs
    
- **Claims** → user info inside ID Token
    
- **Scopes** → what info or permissions you request
    
- **Provider** → the auth server issuing tokens
    

---

In short:

> **OIDC = OAuth2 + Identity layer**  
> OAuth2 alone = “Can I access this API?”  
> OIDC = “Who is this user?”

---

If you want, I can draw a **diagram showing JWT, OAuth2, and OIDC ID Token flow**, so you can see exactly how **access token vs ID token vs claims** work together.

Do you want me to make that diagram?