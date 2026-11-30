---
notion_page_id: 3f5db6aa-17a8-81f7-9b7a-ff4caf90620a
---
Got it — same OAuth 2.0 explanation but with **Step 1, Step 2, …** labels. Clean, simple, and Obsidian-safe mermaid diagram included.

---

# OAuth 2.0 (Authorization) — roles and flow using **Step 1..Step 6**

## Four actors (short)

1. **Resource Owner** — you (the user).
    
2. **Client** — the application requesting access (Facebook in your example).
    
3. **Authorization Server** — Google’s OAuth server (handles login and consent).
    
4. **Resource Server** — Google APIs that hold your data (profile, email).
    

---

## Authorization Code Flow (step-by-step)

**Step 1 — User initiates login**

- You click **"Sign in with Google"** on Facebook.
    

**Step 2 — Client redirects to Authorization Server**

- Facebook redirects your browser to Google’s authorization endpoint asking for permission (scopes like email, profile).
    
- Google shows a consent screen to you.
    

**Step 3 — User consents**

- You approve (or deny). If you approve, Google returns an **authorization code** to Facebook (via browser redirect).
    

**Step 4 — Client exchanges code for tokens**

- Facebook sends the authorization code to Google’s token endpoint (this exchange happens server-to-server and requires client credentials).
    
- Google responds with an **access token** (and sometimes a **refresh token**). For OpenID Connect, an **ID token** may also be returned.
    

**Step 5 — Client calls Resource Server**

- Facebook calls Google’s userinfo API with the access token (`Authorization: Bearer <access_token>`) and receives your profile (name, email, picture).
    

**Step 6 — Client logs you in**

- Facebook creates/associates a local account and logs you in, without ever seeing your Google password.
    

---

## Simple sequence diagram (Step labels)

```mermaid
sequenceDiagram
    participant User as User
    participant FB as Facebook
    participant GAuth as GoogleAuth
    participant GAPI as GoogleAPI

    User->>FB: Step 1: Click "Sign in with Google"
    FB->>GAuth: Step 2: Redirect to Google auth endpoint (request scopes)
    GAuth->>User: Step 2: Show consent screen
    User->>GAuth: Step 3: Approve access
    GAuth->>FB: Step 3: Return authorization code
    FB->>GAuth: Step 4: Exchange code for access token (server-to-server)
    GAuth-->>FB: Step 4: Return access token (and optional refresh/id tokens)
    FB->>GAPI: Step 5: Request user info with access token
    GAPI-->>FB: Step 5: Return profile data (email, name, picture)
    FB->>User: Step 6: Login success (Facebook session created)
```

---

## Short notes on important pieces

- **Authorization Code**: short-lived code used only to obtain tokens; it must be exchanged server-to-server.
    
- **Access Token**: bearer token used to access resource server. Treat it as a secret.
    
- **Refresh Token**: optionally issued to obtain new access tokens without user interaction.
    
- **ID Token (OpenID Connect)**: JWT that contains authentication info (used when you want “login” rather than just authorization).
    
- **Scopes**: specify what data the client can access (email, profile, etc.).
    
- **State parameter**: used by the client to prevent CSRF and validate the response.
    
- **PKCE**: extension to make authorization code flow safe for public clients (mobile/SPAs).
    

---

If you want, next I can:

- Show the **exact HTTP requests and responses** for each step, or
    
- Show a **minimal server-side code snippet** (Node/Java/Spring) that performs the Step 4 token exchange securely.
    

Which one would you like?
