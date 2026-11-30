---
notion_page_id: 3f5db6aa-17a8-810a-90b5-cf04c371d729
---
Got it 👍 Let’s **rewrite Step 1: Registration** in OAuth 2.0, this time explaining each key and its significance in detail.

---

# 🔹 Step 1: Client Registration

Before Facebook (the **Client**) can ask Google (the **Authorization Server**) to authenticate users, it must first **register itself**.

This step ensures Google knows:

- Who Facebook is,
    
- Where to send tokens back,
    
- What type of OAuth flow it will use,
    
- What permissions (scopes) it wants.
    

---

## 📌 HTTP Request (Facebook → Google)

```http
POST /oauth/register HTTP/1.1
Host: accounts.google.com
Content-Type: application/json

{
  "client_name": "Facebook",
  "redirect_uris": ["https://facebook.com/auth/callback"],
  "grant_types": ["authorization_code"],
  "response_types": ["code"],
  "scope": "openid email profile"
}
```

### Explanation of Keys:

- **client_name**: Human-readable name of the application (“Facebook”). Helps the user identify which app is requesting access.
    
- **redirect_uris**: The callback URLs where Google will send the user (and authorization code). Prevents malicious redirection. Only registered URIs are allowed.
    
- **grant_types**: Defines which OAuth flow the client will use. Here it’s `"authorization_code"` because Facebook is a web app that exchanges codes for tokens.
    
- **response_types**: Defines the type of response expected from the Authorization Server. `"code"` means Facebook wants an **authorization code**, not a token directly.
    
- **scope**: The permissions (resources) Facebook will later request. Here:
    
    - `openid` → for authentication (OpenID Connect)
        
    - `email` → access to user’s email
        
    - `profile` → access to basic profile info (name, picture)
        

---

## 📌 HTTP Response (Google → Facebook)

```http
HTTP/1.1 201 Created
Content-Type: application/json

{
  "client_id": "fb123-xyz789",
  "client_secret": "shh-very-secret",
  "redirect_uris": ["https://facebook.com/auth/callback"],
  "grant_types": ["authorization_code"],
  "scope": "openid email profile",
  "token_endpoint_auth_method": "client_secret_post"
}
```

### Explanation of Keys:

- **client_id**: Public identifier for Facebook. Sent in every request to identify the client. Example: `"fb123-xyz789"`.
    
- **client_secret**: Private secret key (like a password) shared only between Facebook and Google. Used to securely exchange authorization codes for tokens. Example: `"shh-very-secret"`.
    
- **redirect_uris**: Reconfirmed list of allowed callback URLs. Google will only redirect users here.
    
- **grant_types**: Confirms that this client can use `"authorization_code"` flow.
    
- **scope**: Confirms what Facebook is allowed to request from users later.
    
- **token_endpoint_auth_method**: Defines how Facebook must authenticate itself when calling Google’s token endpoint. Example: `"client_secret_post"` means send `client_id` + `client_secret` in POST body.
    

---

# 🔹 Registration Sequence Diagram

```mermaid
sequenceDiagram
    participant FB as Facebook (Client)
    participant GAuth as Google Auth Server

    FB->>GAuth: Step 1: Register (client_name, redirect_uris, scopes, grant_types)
    GAuth-->>FB: Step 1: Returns client_id, client_secret, confirmed config
```

---

✅ After registration:

- Facebook now **stores `client_id` and `client_secret`** securely.
    
- These will be used in later steps (authorization and token exchange).
    

---

👉 Do you want me to now continue with **Step 2 (Authorization Request)** where you click "Sign in with Google" and Facebook sends the request using this `client_id`?