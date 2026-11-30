---
notion_page_id: 3f5db6aa-17a8-8182-936d-f2e40f835c71
---
Perfect Nanna 👍 Now we’ll go into **Step 4: Token Exchange** in the OAuth 2.0 flow.  
We’re still continuing with the same case: _signing in to Facebook using Gmail (Google as OAuth provider)._

---

## 🔹 Step 4: Facebook Exchanges Authorization Code for Tokens

At this point:

- Facebook has received the **Authorization Code** (from Step 3).
    
- This code is **short-lived** and **useless on its own** until Facebook exchanges it for tokens from Google.
    

This step happens **server-to-server** (between Facebook backend and Google Authorization Server).  
👉 Very important: The **user’s browser is not involved** here anymore, so it’s secure.

---

### 📌 HTTP Request (Facebook → Google Token Endpoint)

Facebook’s backend sends a **POST** request to Google’s **token endpoint**:

```http
POST https://oauth2.googleapis.com/token
Content-Type: application/x-www-form-urlencoded

code=4%2F0AbUR...xyz123
&client_id=FACEBOOK_CLIENT_ID
&client_secret=FACEBOOK_CLIENT_SECRET
&redirect_uri=https://facebook.com/auth/callback
&grant_type=authorization_code
```

---

### 📌 Key Parameters Explained

1. **code** → `4%2F0AbUR...xyz123`
    
    - The **Authorization Code** obtained in Step 3.
        
    - Proves the user granted access.
        
2. **client_id** → `FACEBOOK_CLIENT_ID`
    
    - Unique ID for Facebook, issued during registration (Step 1).
        
    - Identifies _who_ is requesting the tokens.
        
3. **client_secret** → `FACEBOOK_CLIENT_SECRET`
    
    - Secret key shared only between Facebook and Google.
        
    - Ensures request really comes from Facebook (not an attacker).
        
4. **redirect_uri** → `https://facebook.com/auth/callback`
    
    - Must match exactly with what was used in Step 2.
        
    - Prevents token leakage.
        
5. **grant_type** → `authorization_code`
    
    - Tells Google the type of OAuth flow being used.
        
    - Here we are using the standard **Authorization Code Flow**.
        

---

### 📌 HTTP Response (Google → Facebook)

If valid, Google responds with tokens:

```json
{
  "access_token": "ya29.a0AfH6SMBx...",
  "expires_in": 3599,
  "refresh_token": "1//0gL...",
  "scope": "openid email profile",
  "id_token": "eyJhbGciOiJSUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

---

### 📌 Tokens Explained

1. **access_token**
    
    - Main token Facebook will use to call Google APIs (e.g., fetch user profile/email).
        
    - Short-lived (usually 1 hour).
        
    - Like a “key” to access protected resources.
        
2. **expires_in**
    
    - Lifetime of the access token (in seconds).
        
    - Here: 3599 seconds (~1 hour).
        
3. **refresh_token**
    
    - Long-lived token to get a **new access token** without asking the user again.
        
    - Prevents the need for re-login.
        
4. **scope**
    
    - Confirms what permissions were granted (`openid email profile`).
        
    - Facebook cannot access anything outside this scope.
        
5. **id_token**
    
    - Special **JWT (JSON Web Token)**.
        
    - Contains user’s identity info (email, name, profile picture).
        
    - Used for **authentication** (knowing _who_ the user is).
        
    - Very useful when implementing “Login with Google”.
        

---

### 📌 Diagram (Step 4)

```
[Facebook Backend] -------------------------> [Google Token Endpoint]
       |                                            |
       | POST: code + client_id + secret            |
       |                                            |
       | <------------- Access Token, ID Token -----|
```

---

### 📌 Example Spring Boot Code (Token Exchange)

Using **RestTemplate** or **WebClient** in Spring Boot:

```java
@Service
public class GoogleOAuthService {

    private final RestTemplate restTemplate = new RestTemplate();

    public Map<String, Object> exchangeCodeForTokens(String code) {
        String tokenUrl = "https://oauth2.googleapis.com/token";

        MultiValueMap<String, String> params = new LinkedMultiValueMap<>();
        params.add("code", code);
        params.add("client_id", "FACEBOOK_CLIENT_ID");
        params.add("client_secret", "FACEBOOK_CLIENT_SECRET");
        params.add("redirect_uri", "https://facebook.com/auth/callback");
        params.add("grant_type", "authorization_code");

        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.APPLICATION_FORM_URLENCODED);

        HttpEntity<MultiValueMap<String, String>> request = new HttpEntity<>(params, headers);

        ResponseEntity<Map> response = restTemplate.postForEntity(tokenUrl, request, Map.class);

        return response.getBody(); // Contains access_token, id_token, etc.
    }
}
```

---

✅ After Step 4:

- Facebook has **tokens** in hand.
    
- The most important ones: **Access Token** (to call Google APIs) & **ID Token** (to identify the user).
    
- Now Facebook can safely fetch the **user’s Gmail profile** and log them in.
    

---

👉 Nanna, should I move to **Step 5 (Fetching User Info & Logging In)**, where Facebook uses the **access_token** and **id_token** to get the user’s actual Google account details?