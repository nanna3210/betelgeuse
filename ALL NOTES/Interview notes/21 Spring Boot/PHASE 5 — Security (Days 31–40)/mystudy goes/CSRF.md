---
notion_page_id: 3f5db6aa-17a8-8197-8434-e103bd7f454c
---
**A CSRF (Cross‑Site Request Forgery) attack tricks a logged‑in user’s browser into sending unauthorized requests to a trusted site, exploiting the fact that cookies and session tokens are automatically attached to requests. This can lead to actions like fund transfers, password changes, or privilege escalation without the user’s knowledge.**

---

## 🔑 How CSRF Works

- **Victim is logged in**: The user has an active session with a trusted site (e.g., online banking).
- **Attacker crafts malicious request**: A hidden form or image tag points to the trusted site’s endpoint.
- **Browser auto‑sends cookies**: When the victim visits the attacker’s page, the browser includes the session cookie in the forged request.
- **Server trusts the request**: The server sees a valid session cookie and executes the action, believing it’s legitimate.

---

## ⚙️ Example Attack

### Malicious Form

```html
<form action="https://bank.example.com/transfer" method="POST">
  <input type="hidden" name="recipient" value="attacker" />
  <input type="hidden" name="amount" value="1000" />
</form>
<script>document.forms[0].submit();</script>
```

- Victim visits attacker’s site → form auto‑submits → funds transferred.

### Malicious Image (GET request)

```html
<img src="https://bank.example.com/transfer?recipient=attacker&amount=1000" />
```

- Browser loads image → actually sends a transaction request.

---

## 📊 Key Characteristics

- **Relies on browser behavior**: Cookies, HTTP authentication headers are sent automatically.
- **Requires victim interaction**: Visiting a malicious site, clicking a link, or opening an email.
- **Scope limited by victim’s privileges**: Attack can only perform actions the victim is authorized to do.

---

## 🛡️ Defenses Against CSRF

- **CSRF tokens**: Unique, unpredictable values included in forms and validated server‑side.
- **SameSite cookies**: Restrict cookies from being sent with cross‑site requests.
- **Origin/Referer header checks**: Verify requests come from trusted domains.
- **User interaction checks**: Require re‑authentication or CAPTCHA for sensitive actions.

---

## ✅ Summary

- **CSRF attacks exploit trust between browser and server** by piggybacking on authenticated sessions.
- They are **different from XSS**: CSRF forces unwanted actions, XSS injects malicious scripts.
- Proper **token validation and cookie settings** are the strongest defenses.

---

Nav, since you’re diving into concurrency and security, do you want me to also show you a **Mermaid sequence diagram of a CSRF attack flow** (User → Attacker Site → Trusted Site → Server executes action) so you can visualize how the browser automatically carries the session cookie across domains?
Here’s a **Mermaid sequence diagram** showing the flow of a CSRF attack:

```mermaid
sequenceDiagram
    participant U as User (Victim)
    participant A as Attacker Site
    participant B as Browser
    participant T as Trusted Site (Bank)

    U->>A: Visit malicious page
    A->>B: Inject hidden request (form/img/script)
    B->>T: Send forged request with session cookie
    T->>T: Validate cookie (looks valid)
    T->>T: Execute action (e.g., transfer funds)
    T->>U: Response (user unaware of attack)
```

---

## 🔑 Explanation

- **User (Victim)** is logged into the trusted site (e.g., online banking).
- **Attacker Site** hosts malicious content (hidden form, image, or script).
- **Browser** automatically attaches cookies/session tokens when sending requests.
- **Trusted Site** sees a valid session and executes the action, believing it’s legitimate.
- The **User** never realizes their account was used to perform the action.

---

## ✅ Key Takeaway

- CSRF exploits the **implicit trust between browser and server**.
- The attack works because browsers **automatically send cookies** with requests, even if triggered from another site.
- Defenses include **CSRF tokens**, **SameSite cookies**, and **Origin/Referer checks**.

---

Would you like me to also show you a **side‑by‑side diagram comparing CSRF vs XSS** so you can visually see how CSRF abuses _requests_ while XSS abuses _scripts_? That contrast is often helpful.
Here’s a **side‑by‑side Mermaid diagram** comparing how **CSRF** and **XSS** attacks work:

```mermaid
flowchart LR
    subgraph CSRF_Attack
        U[User logged in] --> A[Attacker Site]
        A --> B[Browser auto-sends cookies]
        B --> T[Trusted Site]
        T --> T[Executes action unknowingly]
    end

    subgraph XSS_Attack
        U2[User visits Trusted Site] --> T2[Trusted Site with injected script]
        T2 --> B2[Browser executes malicious JS]
        B2 --> A2[Attacker receives stolen data/session]
    end
```

---

## 🔑 Contrast

- **CSRF**:
    
    - Exploits the **browser’s automatic cookie handling**.
    - Attacker site tricks the browser into sending requests to the trusted site.
    - Victim’s session is abused to perform unintended actions.
- **XSS**:
    
    - Exploits **script injection** into a trusted site.
    - Malicious JavaScript runs in the victim’s browser.
    - Attacker can steal cookies, tokens, or manipulate the DOM.

---

## ✅ Summary

- **CSRF** = “Force the victim’s browser to send requests.”
- **XSS** = “Inject and run malicious scripts in victim’s browser.”
- Both abuse trust, but CSRF abuses **requests**, while XSS abuses **scripts**.

---

Would you like me to also walk through **real‑world defenses** side‑by‑side (CSRF tokens vs input sanitization) in a table so you can see exactly which countermeasure applies to which attack?
Here’s a **side‑by‑side defense table** showing how to mitigate **CSRF** vs **XSS**:

|Attack Type|How It Works|Primary Defense|Secondary Defense|
|---|---|---|---|
|**CSRF**|Exploits browser auto‑sending cookies with forged requests|**CSRF tokens** (unique, validated per request)|SameSite cookies, Origin/Referer checks, re‑authentication for sensitive actions|
|**XSS**|Injects malicious JavaScript into trusted site, runs in victim’s browser|**Input sanitization & output encoding** (escape HTML/JS)|Content Security Policy (CSP), HttpOnly cookies, strict validation of user input|

---

## 🔑 Key Takeaways

- **CSRF defenses** focus on **request validation** (tokens, cookie policies).
- **XSS defenses** focus on **script prevention** (sanitization, CSP).
- Both attacks abuse trust, but CSRF abuses _requests_, while XSS abuses _scripts_.

---

Would you like me to also show you a **Mermaid diagram mapping each attack → defense flow** (CSRF request blocked by token check vs XSS script blocked by sanitization)? That way you’ll see visually how the defenses intercept the attack paths.
Here’s a **Mermaid diagram** mapping each attack to its defense flow — showing how **CSRF** and **XSS** are intercepted by their respective protections:

```mermaid
flowchart LR
    subgraph CSRF_Flow
        U[User logged in] --> A[Attacker Site]
        A --> B[Browser sends forged request]
        B --> T[Trusted Site]
        T -->|Token check fails| BlockCSRF[CSRF Defense: Token/SameSite]
    end

    subgraph XSS_Flow
        U2[User visits Trusted Site] --> T2[Trusted Site with injected script]
        T2 --> B2[Browser executes malicious JS]
        B2 -->|Sanitization/CSP blocks| BlockXSS[XSS Defense: Sanitization/CSP]
    end
```

---

## 🔑 Explanation

- **CSRF flow**:
    
    - Attacker site tricks the browser into sending a forged request.
    - Trusted site validates a **CSRF token** or enforces **SameSite cookies**.
    - If the token is missing/invalid → request blocked.
- **XSS flow**:
    
    - Malicious script injected into a trusted site.
    - Browser tries to execute it.
    - **Sanitization** (escaping HTML/JS) or **Content Security Policy (CSP)** blocks execution.

---

## ✅ Summary

- **CSRF defenses** stop unauthorized requests by requiring proof the request came from the legitimate site.
- **XSS defenses** stop malicious scripts from running in the browser.
- Both attacks abuse trust, but each defense intercepts at a different point in the flow.

---

Would you like me to also expand this into a **timeline sequence diagram** showing step‑by‑step how CSRF is blocked at the server vs how XSS is blocked at the browser? That would give you a chronological view of the interception.
In Spring Boot, CSRF protection is usually handled automatically by:

👉 Spring Security

But understanding **how to properly implement it** is very important because the implementation differs between:

- Server-side rendered apps (Thymeleaf/JSP)
    
- SPA apps (Angular/React)
    
- JWT APIs
    

Let’s do this production-style 👇

---

# 🧠 First: When Do You Need CSRF Protection?

## ✅ REQUIRED

When authentication uses:

- Session cookies
    
- JSESSIONID
    
- Browser auto-attached cookies
    

Example:

```text
Browser → automatically sends session cookie
```

---

## ❌ Usually NOT Needed

When using:

```http
Authorization: Bearer JWT
```

because browser does NOT auto-attach Authorization headers.

---

# 🚨 How Spring Security Protects Against CSRF

Spring:

1. Generates CSRF token
    
2. Stores token in session
    
3. Expects token in every state-changing request
    

Protected methods:

- POST
    
- PUT
    
- DELETE
    
- PATCH
    

---

# ⚙️ 1. Default CSRF Protection (Already Enabled)

If you use Spring Security:

```xml
spring-boot-starter-security
```

then CSRF is enabled automatically.

---

# 🏗️ 2. Basic Security Config

```java
@Configuration
@EnableWebSecurity
public class SecurityConfig {

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {

        http
            .authorizeHttpRequests(auth -> auth
                .anyRequest().authenticated()
            )
            .formLogin(Customizer.withDefaults())
            .csrf(Customizer.withDefaults());

        return http.build();
    }
}
```

---

# 🔄 What Happens Internally

```text
User logs in
      ↓
Session created
      ↓
Spring generates CSRF token
      ↓
Token stored in session
      ↓
Frontend must send token back
      ↓
Spring validates token
```

---

# 🧩 3. Thymeleaf Example (Easy Case)

Spring automatically injects CSRF token.

```html
<form th:action="@{/transfer}" method="post">

    <input type="hidden"
           th:name="${_csrf.parameterName}"
           th:value="${_csrf.token}" />

    <button type="submit">Transfer</button>

</form>
```

---

# 🛡️ 4. Angular / SPA Implementation (VERY IMPORTANT)

For SPAs:

- frontend fetches token
    
- sends in header
    

---

## Backend Config

```java
@Bean
public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {

    http
        .csrf(csrf -> csrf
            .csrfTokenRepository(CookieCsrfTokenRepository.withHttpOnlyFalse())
        );

    return http.build();
}
```

---

# 🧠 Why This Is Important

Spring sends token in cookie:

```text
XSRF-TOKEN
```

Frontend reads it and sends:

```http
X-XSRF-TOKEN
```

---

# 🔄 Angular Automatically Supports This

👉 Angular automatically:

- reads `XSRF-TOKEN`
    
- sends `X-XSRF-TOKEN`
    

So Angular + Spring Security work beautifully together.

---

# 📦 Request Flow

```text
GET /login
     ↓
Spring returns:
Cookie: XSRF-TOKEN=abc123

Frontend reads token
     ↓
POST /payment
Header: X-XSRF-TOKEN=abc123
     ↓
Spring validates
```

---

# 🔥 5. REST API with JWT

If using:

```http
Authorization: Bearer JWT
```

then typically:

```java
http.csrf(csrf -> csrf.disable());
```

because:

- JWT in Authorization header
    
- browser won't auto-send it
    

---

# ⚠️ BUT VERY IMPORTANT

If JWT stored in:

```text
HttpOnly cookie
```

then CSRF protection is STILL needed.

Many developers misunderstand this.

---

# 🔐 6. SameSite Cookie Protection

Modern defense:

```http
Set-Cookie: JSESSIONID=abc123; SameSite=Strict
```

---

## Modes

|Mode|Behavior|
|---|---|
|Strict|Never send cross-site|
|Lax|Partial protection|
|None|Cross-site allowed|

---

# 🏗️ 7. Production Security Setup

## Recommended

### Session-based apps

✅ Enable CSRF  
✅ SameSite cookies  
✅ Secure cookies  
✅ HTTPS

---

### JWT APIs

✅ Authorization header  
✅ Disable CSRF  
✅ Never store JWT in localStorage if sensitive

---

# 🚨 Common Mistakes

## ❌ Disabling CSRF blindly

```java
http.csrf().disable();
```

without understanding auth mechanism.

---

## ❌ Using cookies + disabling CSRF

Very dangerous.

---

## ❌ Ignoring SameSite

Modern browsers rely heavily on it.

---

# 🧠 Real Production Example (Your Domain)

Suppose your banking/payment app uses:

- Spring Session
    
- Browser login
    

Without CSRF:

```text
evil.com → silently triggers POST /pay
```

With CSRF:

- attacker cannot know token
    
- request rejected
    

---

# 🎯 Interview-Ready Answer

> In Spring Boot, CSRF protection is provided by Spring Security using synchronizer tokens. The server generates a CSRF token, stores it in the session, and requires the client to send it back for state-changing requests like POST, PUT, and DELETE. For SPAs, CookieCsrfTokenRepository is commonly used so the frontend can read the token from a cookie and send it in a custom header. CSRF protection is generally disabled only for stateless JWT APIs using Authorization headers.

---

# 🔥 Advanced Topics You Should Learn Next

I can explain:

- Spring Security filter chain internals
    
- How CsrfFilter works internally
    
- JWT + refresh token security architecture
    
- OAuth2 + CSRF
    
- Session fixation attack
    
- SameSite=None + CORS issues
    
- Full Angular + Spring Boot CSRF implementation
    

Just tell me 👍

Here’s a **Mermaid sequence diagram** showing how CSRF defense works in a Spring Boot app with Spring Security:

```mermaid
sequenceDiagram
    participant U as User
    participant B as Browser
    participant S as Spring Boot Server

    U->>S: Login request
    S->>B: Response + CSRF token cookie
    U->>B: Fill form / AJAX request
    B->>S: Submit request + CSRF token header
    S->>S: Validate CSRF token
    alt Token valid
        S->>S: Execute action
        S->>U: Success response
    else Token invalid/missing
        S->>U: Reject request (403 Forbidden)
    end
```

---

## 🔑 Flow Explanation

- **Spring Boot Server** issues a CSRF token when the user logs in.
- **Browser** stores the token (in a cookie or hidden form field).
- Every **state‑changing request** (POST, PUT, DELETE) must include the token.
- **Server validates** the token before executing the action.
- If the token is missing or invalid → request is blocked with **403 Forbidden**.

---

## ✅ In Code (Spring Boot)

You already saw the key config:

```java
http
    .csrf(csrf -> csrf
        .csrfTokenRepository(CookieCsrfTokenRepository.withHttpOnlyFalse())
    );
```

- This stores the CSRF token in a cookie (`XSRF-TOKEN`).
- JavaScript clients can read it and send it back in the `X-XSRF-TOKEN` header.
- Spring Security validates it automatically.

---

Would you like me to also show you a **side‑by‑side table of CSRF defense in Spring Boot vs XSS defense in Spring Boot** (e.g., CSRF tokens vs input sanitization with Spring MVC/Thymeleaf)? That way you’ll see how both protections are implemented differently in code.