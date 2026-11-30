---
notion_page_id: 3f5db6aa-17a8-814b-b176-ec86f6072a41
---
Alright Nanna 👍 let’s continue with **Step 3 of the OAuth 2.0 flow** (Authorization Grant).  
We’ll continue with the same example: _signing in to Facebook using Gmail (Google as the OAuth provider)._

---

## 🔹 Step 3: User Grants Permission (Authorization Grant)

At this stage, after the **registration (Step 1)** and **redirection to authorization (Step 2)**, the **user is shown a consent screen by Google (Authorization Server)**.

This is where the **real power of OAuth 2.0** comes in — the **user explicitly chooses whether to allow or deny Facebook’s request** to access their Google profile/email.

---

### 📌 The Flow (Step 3)

#### 1. User Sees Consent Screen

- **Google Authorization Server** shows a web page:
    
    - _“Facebook wants to access your Google Account information (email, profile picture, etc.). Do you allow?”_
        
    - The permissions requested here are based on the **scope** sent by Facebook in Step 2.  
        Example: `scope=email profile openid`.
        

#### 2. User’s Choice

- **If Denied** → Google redirects back to Facebook with an **error response**.
    
- **If Allowed** → Google generates an **Authorization Code** (temporary credential).
    

#### 3. Google Redirects Back to Facebook

- Google sends the **Authorization Code** to Facebook’s **Redirect URI**.
    

---

### 📌 Example HTTP Response

When the user **clicks Allow**, the browser redirects to:

```http
GET https://facebook.com/auth/callback?code=4%2F0AbUR...xyz123
```

#### Key Parameters Explained:

1. **code** → `4%2F0AbUR...xyz123`
    
    - This is the **Authorization Code**.
        
    - Short-lived (e.g., 10 minutes).
        
    - Cannot be reused.
        
    - Facebook will later exchange this code for **tokens** in Step 4.
        
2. **state** (if included in Step 2)
    
    - Security feature to prevent CSRF attacks.
        
    - Facebook must validate that the value matches what it originally sent.
        

---

### 📌 Diagram (Step 3)

```
[User Browser]
     |
     | Clicks "Allow" ✅
     v
[Google Authorization Server]
     |
     | Issues Authorization Code
     v
[Redirect URI: Facebook /auth/callback?code=XYZ]
```

---

### 📌 Example Spring Boot Controller (Facebook Side)

```java
@RestController
@RequestMapping("/auth")
public class AuthController {

    @GetMapping("/callback")
    public ResponseEntity<String> handleGoogleCallback(
            @RequestParam("code") String code,
            @RequestParam(value = "state", required = false) String state) {

        // Log the received code
        System.out.println("Authorization Code received: " + code);

        // Validate state (if used)
        if (state != null) {
            System.out.println("State parameter: " + state);
        }

        // Next step: Exchange this code for access token (Step 4)
        return ResponseEntity.ok("Authorization Code received: " + code);
    }
}
```

---

✅ So in **Step 3**, the **user decides** whether to allow Facebook to access their Google account data.  
✅ If allowed → Facebook gets the **Authorization Code** securely via redirect.  
✅ This code is **not an access token yet** — it’s just a **temporary ticket** to request tokens in Step 4.

---

👉 Nanna, do you want me to now **continue with Step 4 (Token Exchange)** where Facebook will use this **Authorization Code** to request the **Access Token and ID Token** from Google?