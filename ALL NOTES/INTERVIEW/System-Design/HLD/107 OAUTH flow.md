Thank you for the update! I’m glad the Mermaid diagrams are now compatible with Obsidian once you add the ```mermaid

You’ve also noted that the document isn’t well-designed or written for easy copy-pasting into Obsidian and future reference. I’ll redesign it to be more structured, readable, and Obsidian-friendly by:
- Using clear section headers with Obsidian-compatible syntax (e.g., `##` for H2, `###` for H3).
- Adding concise, bullet-point-style notes under each section using plain text (avoiding Markdown list markers that caused issues).
- Including properly fenced Mermaid diagrams with ```mermaid tags for direct copy-paste compatibility.
- Organizing content with logical flow and annotations for better understanding later.
- Updating the date and time to the current value (06:14 PM IST, Wednesday, September 17, 2025).

Below is the revised OAuth guide, optimized for Obsidian, covering your request (Gmail to Facebook login, grant types, step-by-step process, code, and token details).

---

## OAuth: Comprehensive Guide

### Overview
- Date Created: September 17, 2025, 06:14 PM IST
- Tags: #OAuth #Authentication #Authorization #SpringBoot #Security
- Description: OAuth is an authorization framework allowing third-party apps to access user resources without sharing credentials. Example: Using Gmail to log into a Facebook-like app. Current version is OAuth 2.0 (2012), widely used for API security.
- Notes:
  - Focuses on authorization, not authentication (often paired with OpenID Connect for that).
  - Ensures secure delegation of access.

### Key Roles in OAuth
- Resource Owner: The user owning the data (e.g., you with a Gmail account).
- Client: The app requesting access (e.g., Facebook app).
- Authorization Server: Authenticates user and issues tokens (e.g., Google OAuth server).
- Resource Server: Hosts protected resources (e.g., Gmail API for emails).
- Notes:
  - Each role has a specific function in the OAuth flow.
  - Understanding roles helps trace the process.

```mermaid
sequenceDiagram
    participant RO as Resource Owner (User)
    participant C as Client (Facebook)
    participant AS as Authorization Server (Google)
    participant RS as Resource Server (Gmail API)
    RO->>AS: User provides consent
    C->>AS: Client requests token
    AS->>C: Server issues token
    C->>RS: Client uses token
    RS->>AS: Server verifies token
    RS->>C: Server returns resource
```

### What is a Grant Type?
- Definition: A method a client uses to obtain an access token from the authorization server.
- Purpose: Defines the authorization flow, ensuring secure token issuance without exposing credentials.
- Use: Varies by client type (web, mobile, server) and security needs.
- Token Outputs:
  - Access Token: Short-lived (e.g., 1 hour) for resource access.
  - Refresh Token: Long-lived, renews access token.
  - ID Token: Optional, for user info (with OpenID Connect).
- Notes:
  - Grant type selection impacts security and usability.
  - Tokens are the core output of the process.

### Grant Types in OAuth 2.0

#### 1. Authorization Code Grant
- Description: Secure flow for server-side apps using a code exchange.
- Use Case: Web apps (e.g., Gmail login to Facebook).
- Process:
  - User redirected to authorization server for consent.
  - User logs in and approves access.
  - Server returns an authorization code.
  - Client exchanges code for access token (server-to-server).
  - Client uses token to access resources.
- Requests and Responses:
  - Request 1: GET /authorize?response_type=code&client_id=...&redirect_uri=...&scope=...&state=...
  - Response 1: Redirect to callback?code=[auth_code]&state=...
  - Request 2: POST /token?grant_type=authorization_code&code=...&redirect_uri=...&client_id=...&client_secret=...
  - Response 2: { "access_token": "...", "token_type": "Bearer", "expires_in": 3600, "refresh_token": "..." }
- Notes:
  - Most secure due to server-side token exchange.
  - Use PKCE for added security in public clients.

```mermaid
sequenceDiagram
    participant RO as Resource Owner (User)
    participant FB as Facebook (Client)
    participant GAuth as Google Auth Server
    participant RS as Resource Server (Gmail API)
    RO->>GAuth: Step 1: User consents to authorization
    FB->>GAuth: Step 2: Request authorization code
    GAuth->>FB: Step 3: Return authorization code
    FB->>GAuth: Step 4: Exchange code for token
    GAuth->>FB: Step 5: Return access and refresh tokens
    FB->>RS: Step 6: Access resource with token
    RS->>GAuth: Step 7: Verify token
    RS->>FB: Step 8: Return resource data
```

- Spring Boot Code:
```java
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.client.RestTemplate;
import org.springframework.stereotype.Controller;

@Controller
public class OAuthController {
    private String clientId = "your-client-id";
    private String clientSecret = "your-client-secret";
    private String redirectUri = "http://localhost:8080/callback";
    private String authUrl = "https://accounts.google.com/o/oauth2/auth";
    private String tokenUrl = "https://oauth2.googleapis.com/token";

    @GetMapping("/login")
    public String login() {
        String url = authUrl + "?response_type=code&client_id=" + clientId + "&redirect_uri=" + redirectUri + "&scope=email profile&state=xyz";
        return "redirect:" + url;
    }

    @GetMapping("/callback")
    public String callback(@RequestParam("code") String code, @RequestParam("state") String state) {
        RestTemplate restTemplate = new RestTemplate();
        String tokenRequest = tokenUrl + "?grant_type=authorization_code&code=" + code + "&redirect_uri=" + redirectUri + "&client_id=" + clientId + "&client_secret=" + clientSecret;
        String response = restTemplate.postForObject(tokenRequest, null, String.class);
        System.out.println("Token Response: " + response);
        return "success";
    }
}
```

- JSON Response:
```json
{
    "access_token": "ya29.a0AfH6SM...",
    "token_type": "Bearer",
    "expires_in": 3600,
    "refresh_token": "1//0g...",
    "scope": "email profile"
}
```

#### 2. Implicit Grant
- Description: Simplified flow for browser-based apps, token in URL fragment.
- Use Case: Single-page apps (less secure).
- Process:
  - User redirected to authorization server for consent.
  - User logs in and approves access.
  - Server returns token in URL fragment.
  - Client extracts and uses token.
- Requests and Responses:
  - Request: GET /authorize?response_type=token&client_id=...&redirect_uri=...&scope=...&state=...
  - Response: Redirect to callback#access_token=...&token_type=Bearer&expires_in=3600&state=...
- Notes:
  - Avoids code exchange but exposes token in URL.
  - Not recommended for modern apps.

```mermaid
sequenceDiagram
    participant RO as Resource Owner (User)
    participant FB as Facebook (Client)
    participant GAuth as Google Auth Server
    participant RS as Resource Server (Gmail API)
    RO->>GAuth: Step 1: User consents to authorization
    FB->>GAuth: Step 2: Request access token
    GAuth->>FB: Step 3: Return token in URL fragment
    FB->>RS: Step 4: Access resource with token
    RS->>GAuth: Step 5: Verify token
    RS->>FB: Step 6: Return resource data
```

- Spring Boot Code:
```java
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.stereotype.Controller;

@Controller
public class OAuthImplicitController {
    private String clientId = "your-client-id";
    private String redirectUri = "http://localhost:8080/callback";
    private String authUrl = "https://accounts.google.com/o/oauth2/auth";

    @GetMapping("/login")
    public String login() {
        String url = authUrl + "?response_type=token&client_id=" + clientId + "&redirect_uri=" + redirectUri + "&scope=email profile&state=xyz";
        return "redirect:" + url;
    }
}
```

- JSON Response:
URL Fragment: #access_token=ya29.a0AfH6SM...&token_type=Bearer&expires_in=3600&state=xyz

#### 3. Resource Owner Password Credentials Grant
- Description: Client uses user credentials for token.
- Use Case: Trusted internal apps.
- Process:
  - Client sends username and password to server.
  - Server authenticates and issues token.
  - Client uses token to access resources.
- Requests and Responses:
  - Request: POST /token?grant_type=password&username=...&password=...&client_id=...&client_secret=...
  - Response: { "access_token": "...", "token_type": "Bearer", "expires_in": 3600, "refresh_token": "..." }
- Notes:
  - Only for highly trusted clients.
  - Avoids user interaction.

```mermaid
sequenceDiagram
    participant RO as Resource Owner (User)
    participant FB as Facebook (Client)
    participant GAuth as Google Auth Server
    participant RS as Resource Server (Gmail API)
    RO->>FB: Step 1: User provides credentials
    FB->>GAuth: Step 2: Request token with credentials
    GAuth->>FB: Step 3: Return access and refresh tokens
    FB->>RS: Step 4: Access resource with token
    RS->>GAuth: Step 5: Verify token
    RS->>FB: Step 6: Return resource data
```

- Spring Boot Code:
```java
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.client.RestTemplate;
import org.springframework.stereotype.Controller;

@Controller
public class OAuthPasswordController {
    private String clientId = "your-client-id";
    private String clientSecret = "your-client-secret";
    private String tokenUrl = "https://oauth2.googleapis.com/token";

    @PostMapping("/token")
    public String getToken(@RequestParam String username, @RequestParam String password) {
        RestTemplate restTemplate = new RestTemplate();
        String tokenRequest = tokenUrl + "?grant_type=password&username=" + username + "&password=" + password + "&client_id=" + clientId + "&client_secret=" + clientSecret;
        String response = restTemplate.postForObject(tokenRequest, null, String.class);
        System.out.println("Token Response: " + response);
        return "success";
    }
}
```

- JSON Response:
```json
{
    "access_token": "ya29.a0AfH6SM...",
    "token_type": "Bearer",
    "expires_in": 3600,
    "refresh_token": "1//0g..."
}
```

#### 4. Client Credentials Grant
- Description: Server-to-server token using client credentials.
- Use Case: Machine-to-machine APIs.
- Process:
  - Client sends credentials to server.
  - Server issues token.
  - Client uses token to access resources.
- Requests and Responses:
  - Request: POST /token?grant_type=client_credentials&client_id=...&client_secret=...
  - Response: { "access_token": "...", "token_type": "Bearer", "expires_in": 3600 }
- Notes:
  - No user involvement.
  - Ideal for internal services.

```mermaid
sequenceDiagram
    participant FB as Facebook (Client)
    participant GAuth as Google Auth Server
    participant RS as Resource Server (Gmail API)
    FB->>GAuth: Step 1: Request token with client credentials
    GAuth->>FB: Step 2: Return access token
    FB->>RS: Step 3: Access resource with token
    RS->>GAuth: Step 4: Verify token
    RS->>FB: Step 5: Return resource data
```

- Spring Boot Code:
```java
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.client.RestTemplate;
import org.springframework.stereotype.Controller;

@Controller
public class OAuthClientCredentialsController {
    private String clientId = "your-client-id";
    private String clientSecret = "your-client-secret";
    private String tokenUrl = "https://oauth2.googleapis.com/token";

    @GetMapping("/token")
    public String getToken() {
        RestTemplate restTemplate = new RestTemplate();
        String tokenRequest = tokenUrl + "?grant_type=client_credentials&client_id=" + clientId + "&client_secret=" + clientSecret;
        String response = restTemplate.getForObject(tokenRequest, String.class);
        System.out.println("Token Response: " + response);
        return "success";
    }
}
```

- JSON Response:
```json
{
    "access_token": "ya29.a0AfH6SM...",
    "token_type": "Bearer",
    "expires_in": 3600
}
```

### Full Process: Gmail Login to Facebook
- Scenario: User uses Gmail to log into a Facebook-like app.
- Grant Type: Authorization Code Grant (most secure for web apps).
- Steps with Details:
  - Registration: Facebook registers with Google OAuth, sending a POST /register with client details and receiving { "client_id": "...", "client_secret": "..." }.
  - Request Authorization Code: User clicks "Login with Gmail" on Facebook, sending a GET /authorize?response_type=code&client_id=...&redirect_uri=...&scope=...&state=... and receiving a redirect to callback?code=[auth_code]&state=....
  - Exchange Code for Token: Facebook exchanges the code, sending a POST /token?grant_type=authorization_code&code=...&redirect_uri=...&client_id=...&client_secret=... and receiving { "access_token": "...", "token_type": "Bearer", "expires_in": 3600, "refresh_token": "..." }.
  - Access Resource: Facebook uses the token to fetch user email from Gmail API, sending a GET /resource Authorization: Bearer [access_token] and receiving user email data.
- Notes:
  - Follows a secure, multi-step flow.
  - Tokens enable resource access without password sharing.

```mermaid
sequenceDiagram
    participant RO as Resource Owner (User)
    participant FB as Facebook (Client)
    participant GAuth as Google Auth Server
    participant RS as Resource Server (Gmail API)
    RO->>GAuth: Step 1: User consents to authorization
    FB->>GAuth: Step 2: Request authorization code
    GAuth->>FB: Step 3: Return authorization code
    FB->>GAuth: Step 4: Exchange code for token
    GAuth->>FB: Step 5: Return access and refresh tokens
    FB->>RS: Step 6: Access email with token
    RS->>GAuth: Step 7: Verify token
    RS->>FB: Step 8: Return email data
```

- Spring Boot Code:
```java
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.client.RestTemplate;
import org.springframework.stereotype.Controller;

@Controller
public class OAuthFullProcessController {
    private String clientId = "your-client-id";
    private String clientSecret = "your-client-secret";
    private String redirectUri = "http://localhost:8080/callback";
    private String authUrl = "https://accounts.google.com/o/oauth2/auth";
    private String tokenUrl = "https://oauth2.googleapis.com/token";

    @GetMapping("/login")
    public String login() {
        String url = authUrl + "?response_type=code&client_id=" + clientId + "&redirect_uri=" + redirectUri + "&scope=email profile&state=xyz";
        return "redirect:" + url;
    }

    @GetMapping("/callback")
    public String callback(@RequestParam("code") String code, @RequestParam("state") String state) {
        RestTemplate restTemplate = new RestTemplate();
        String tokenRequest = tokenUrl + "?grant_type=authorization_code&code=" + code + "&redirect_uri=" + redirectUri + "&client_id=" + clientId + "&client_secret=" + clientSecret;
        String response = restTemplate.postForObject(tokenRequest, null, String.class);
        System.out.println("Token Response: " + response);
        return "success";
    }
}
```

- JSON Response:
```json
{
    "access_token": "ya29.a0AfH6SM...",
    "token_type": "Bearer",
    "expires_in": 3600,
    "refresh_token": "1//0g...",
    "scope": "email profile"
}
```

### How Tokens Work
- Access Token: Bearer token, expires (e.g., 3600 seconds), used in Authorization: Bearer [token] header.
- Refresh Token: Renews access token, stored securely.
- JWT: JSON Web Token, signed (e.g., HS256), contains claims like issuer, audience, expiry.
- Verification: Resource Server checks token signature and validity.
- Expiry: After expiry, use refresh token or re-authenticate.
- Notes:
  - Tokens are the key to secure access.
  - JWT provides additional metadata.

### Conclusion
- Choice of grant type depends on client type and security needs.
- Authorization Code suits web apps.
- Implicit suits single-page apps.
- Password suits trusted apps.
- Client Credentials suits servers.
- Tokens ensure secure, delegated access without password sharing.
- Notes:
  - Select grant type based on use case.
  - Prioritize security in production.

---

### Obsidian Compatibility Notes
- Copy this entire text into a new Obsidian note.
- Ensure the Mermaid plugin is enabled: Settings > Community Plugins > Turn off restricted mode > Enable Mermaid (core plugin).
- Switch to Preview Mode (Ctrl/Cmd + E) to render diagrams.
- Each Mermaid block is fenced with ```mermaid
- Use tags (e.g., #OAuth) for easy searching in Obsidian.

### Additional Tips
- Update Obsidian to the latest version (e.g., v1.5.3) via Settings > About.
- Test a simple diagram: ```mermaid sequenceDiagram participant A A->>A: Test ```.
- Disable custom themes/CSS if rendering fails.

### Next Steps
Test this in Obsidian. If issues persist, share your Obsidian version, Mermaid plugin status, and any errors. I can provide diagram images as an alternative if needed!