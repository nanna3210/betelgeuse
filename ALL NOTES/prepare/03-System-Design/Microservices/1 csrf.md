---
notion_page_id: 3f5db6aa-17a8-8168-b20e-fcf06b5d83d9
---
Nice — CSRF is a classic web-security topic. I’ll explain it clearly: what it is, how it works, why it’s dangerous, and exactly how to prevent it (with concrete examples, including Spring Security and front-end notes).

---

# What is a CSRF attack?

**CSRF (Cross-Site Request Forgery)** tricks a user’s browser into sending an authenticated request to a web site **where the user is already logged in**, without the user’s intent. The attacker leverages the browser’s automatic credentials (cookies, HTTP auth, etc.) to perform actions as the victim (e.g., change password, transfer money).

---

# How it works (simple flow)

1. Alice is logged into `bank.example.com` and has a valid session cookie.
    
2. Alice visits `evil.example.com` (attacker-controlled).
    
3. `evil.example.com` contains HTML or JS that causes Alice’s browser to issue a request to `bank.example.com` (e.g. `<img src="https://bank.example.com/transfer?to=attacker&amt=1000">` or a form POST submitted via JS).
    
4. The browser automatically attaches Alice’s `bank.example.com` cookies.
    
5. `bank.example.com` receives an authenticated request and executes it — thinking Alice asked for it.
    

Key point: the request is **authenticated by the browser**, not intentionally created by the user.

---

# Example attack vectors

- HTML form auto-submit: attacker page posts to victim site.
    
- `<img>`, `<script>`, `<link>` tags that cause GETs (unsafe actions via GET are a problem).
    
- `fetch` or `XMLHttpRequest`? Modern browsers restrict cross-origin fetches unless CORS allows it — but cookies can still be sent on simple cross-origin GET/POST if attacker crafts a form or image.
    
- Malicious email with link that triggers state-changing GET/POST.
    

---

# Why CSRF is dangerous

- Exploits authenticated sessions — no need to steal credentials.
    
- Can perform state-changing operations (buy, delete, transfer).
    
- Harder to detect because requests look legitimate to server logs.
    

---

# Core defenses & best practices (server-side first)

### 1) Use CSRF tokens (recommended)

- Server generates a unique, unpredictable token per user/session (or per request).
    
- Token must be included in each state-changing request (typically in request body or custom header).
    
- Server verifies token matches expected value.
    

**Why it works:** attacker site cannot read tokens from the victim origin (same-origin policy), so cannot include valid token in forged requests.

#### Spring Security example (cookie-based token):

```java
http
  .csrf(csrf -> csrf
    .csrfTokenRepository(CookieCsrfTokenRepository.withHttpOnlyFalse())
  );
```

- Spring will emit a `XSRF-TOKEN` cookie your front-end can read and send back in `X-XSRF-TOKEN` header.
    
- For SPA frameworks (Angular, Axios) this pattern is common.
    

#### Form approach:

Server renders a hidden `<input name="_csrf" value="...">` into HTML forms; server checks that token.

---

### 2) Use SameSite cookies (additional protection)

Set session cookies `SameSite=Lax` or `SameSite=Strict`.

- `Lax` prevents cookies being sent on most cross-site requests (but allows top-level GET navigation).
    
- `Strict` is more restrictive (can break some flows).
    

Example (Set-Cookie header):

```
Set-Cookie: JSESSIONID=...; SameSite=Lax; Secure; HttpOnly
```

**Note:** SameSite reduces the attack surface but is not a substitute for CSRF tokens for complex apps.

---

### 3) Double Submit Cookie (alternative)

- Server sets a cookie with CSRF token.
    
- Client JavaScript reads cookie and sends token in a header (e.g., `X-CSRF-Token`) on each request.
    
- Server checks header matches cookie.
    

Works because attacker can’t read cross-origin cookies to copy the token into the header.

---

### 4) Verify Origin / Referer headers

- For HTTPS sites, require `Origin` or `Referer` header to be same origin for state-changing requests.
    
- Many frameworks do this as extra check.
    

Caveats: Some browsers or corporate proxies may remove/modify referer/origin headers; use as defense-in-depth, not sole protection.

---

### 5) Use custom headers + CORS for APIs

- If your API requires a custom header (e.g., `X-Auth-Token` or `Authorization: Bearer <token>`), browsers will perform a CORS preflight for cross-origin requests; a malicious site cannot send such headers without the server allowing the origin via CORS.
    
- For stateless APIs, prefer token-in-header (Bearer/JWT) rather than cookie authentication — this makes CSRF less relevant because the attacker can’t make the browser add an Authorization header to cross-origin requests.
    

---

### 6) Avoid using GET for state-changing operations

- Keep GET safe/idempotent — use POST/PUT/DELETE for changes.
    
- Even GETs can be exploited in some cases (image tags), so don't change server state on GET.
    

---

# Spring Security specifics (practical)

- Spring Security **enables CSRF protection by default** for browser-based sessions.
    
- For form-based apps, Spring auto-injects CSRF tokens into forms if you use `<input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>`.
    
- For REST APIs used by SPAs, common approaches:
    
    - Keep CSRF enabled and use `CookieCsrfTokenRepository` with front-end reading `XSRF-TOKEN` cookie and sending header `X-XSRF-TOKEN`.
        
    - Or disable CSRF in Spring (only if you use stateless token auth like JWT in Authorization header): `http.csrf().disable();` — only safe if cookies are not used for authentication.
        

**Example: enable cookie repo and allow Angular-style XSRF flow**

```java
http
  .csrf(csrf -> csrf
    .csrfTokenRepository(CookieCsrfTokenRepository.withHttpOnlyFalse())
  )
  .authorizeHttpRequests(auth -> auth.anyRequest().authenticated());
```

Front-end should read `XSRF-TOKEN` cookie and send value as header `X-XSRF-TOKEN`. Angular’s default `$http`/HttpClient does that automatically if cookie name is `XSRF-TOKEN`.

---

# Front-end considerations

- If using cookies for auth:
    
    - Read CSRF token cookie and send as header on every state-changing request.
        
    - Use frameworks’ built-in XSRF support (Angular, Axios interceptor).
        
- If using Bearer tokens in Authorization header:
    
    - Store tokens in memory or in a secure storage (avoid localStorage if XSS is a concern).
        
- Don’t rely on JavaScript `fetch` from attacker origin — CORS prevents cross-origin headers unless server allows it.
    

---

# When can you disable CSRF?

- For stateless APIs that use token-based auth in headers (e.g., `Authorization: Bearer <JWT>`) and **do not** use cookies for auth, CSRF risk is minimal — you may disable server-side CSRF.
    
- For purely non-browser clients (mobile apps) that never rely on cookies, CSRF is irrelevant.
    

**Important:** Do **not** disable CSRF if session cookie auth or any automatic credential mechanism is used and the users access via browser.

---

# How to test for CSRF vulnerabilities

- Check state-changing endpoints and try to invoke them via crafted cross-origin HTML (form, img, script) while logged in — see if action completes.
    
- Use browser devtools to inspect whether CSRF tokens are required and validated.
    
- Penetration testing tools can simulate CSRF attacks.
    
- Ensure state-changing endpoints reject requests missing tokens or with invalid tokens.
    

---

# Quick checklist (practical)

-  State-changing actions require CSRF protection.
    
-  Use CSRF tokens for browser-based sessions.
    
-  Use `SameSite` cookies where feasible.
    
-  Use token-in-header (Authorization) for APIs → consider disabling CSRF.
    
-  Use `Origin`/`Referer` checks as additional layer (HTTPS only).
    
-  Don’t perform data-changing actions on GET.
    
-  Test endpoints with cross-origin forged requests.
    
-  Front-end send CSRF token via header (e.g., `X-XSRF-TOKEN`).
    

---

# Minimal code examples

### Spring form (Thymeleaf) — auto insert token

```html
<form th:action="@{/transfer}" method="post">
  <input type="hidden" th:name="${_csrf.parameterName}" th:value="${_csrf.token}" />
  <!-- fields -->
  <button type="submit">Send</button>
</form>
```

### Angular uses cookie -> header automatically

- Spring cookie name: `XSRF-TOKEN`
    
- Angular HttpClient by default reads `XSRF-TOKEN` cookie and sends header `X-XSRF-TOKEN`.
    

### Spring Security disable only for JWT APIs

```java
http
  .csrf().disable()
  .sessionManagement().sessionCreationPolicy(SessionCreationPolicy.STATELESS)
  .and()
  .authorizeHttpRequests(...);
```

(Only if auth is stateless via Authorization header.)

---

If you want, I can:

- show a **demo** with Spring Boot + frontend (Angular or plain JS) demonstrating `CookieCsrfTokenRepository` and the full flow, or
    
- provide a short **checklist script** you can run to test whether your endpoints are CSRF-safe.
    

Which would you like?