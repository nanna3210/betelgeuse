---
notion_page_id: 3f5db6aa-17a8-8102-892f-fb3a3117e45b
---
Excellent follow-up, Nanna 👏

You’re absolutely right — while **CSRF** is one of the most common causes of a `403 Forbidden` in Spring Boot, there are **multiple other reasons** why Spring Security can block a request with 403.

Let’s go through them clearly and deeply — so next time you see `403`, you can pinpoint the _exact_ cause in seconds 🔍

---

## 💥 1️⃣ CSRF Token Issue (Most Common for Browser or Form POST Requests)

**Log example:**

```
Invalid CSRF token found for http://localhost:8080/add/bapi
```

**Why it happens:**

- CSRF protection is **enabled by default** in Spring Security.
    
- Any **state-changing HTTP method** (`POST`, `PUT`, `PATCH`, `DELETE`) requires a **valid CSRF token**.
    
- The token is expected to be sent as a hidden form field or request header (`X-CSRF-TOKEN`).
    

**Fix:**

- For APIs: disable CSRF
    
    ```java
    http.csrf(csrf -> csrf.disable());
    ```
    
- For HTML forms: include the token in the form
    
    ```html
    <input type="hidden" name="_csrf" value="${_csrf.token}">
    ```
    

---

## 💥 2️⃣ Missing or Invalid Role / Authority

**Log example:**

```
Access is denied (user does not have required authority)
```

**Why it happens:**

- The authenticated user is **valid** but lacks the required **role or permission**.
    

**Fix:**

- Check `.hasRole()` or `.hasAuthority()` conditions in your config or controller.
    
    ```java
    .authorizeHttpRequests(auth -> auth
        .requestMatchers("/admin/**").hasRole("ADMIN")
        .anyRequest().authenticated()
    )
    ```
    
- Ensure user authorities are correctly returned by your `UserDetailsService`.
    

**Example issue:**  
You required `ROLE_ADMIN` but user only has `ROLE_USER`.

---

## 💥 3️⃣ Method Security Denied (`@PreAuthorize` / `@Secured`)

**Log example:**

```
AccessDeniedException: Access is denied
```

**Why it happens:**

- The controller method uses annotations like:
    
    ```java
    @PreAuthorize("hasRole('ADMIN')")
    ```
    
- The current user doesn’t have that role, or method-level security is not enabled.
    

**Fix:**

- Enable global method security:
    
    ```java
    @EnableMethodSecurity(prePostEnabled = true)
    ```
    
- Verify roles returned from database match the required ones.
    

---

## 💥 4️⃣ HTTP Method Not Allowed / Filter Interference

**Log example:**

```
Access is denied (user is authenticated); request type: OPTIONS
```

**Why it happens:**

- Spring Security blocks **CORS preflight (OPTIONS)** requests or disallowed methods.
    

**Fix:**  
Enable CORS properly:

```java
http.cors(cors -> cors.configurationSource(request -> {
    var config = new CorsConfiguration();
    config.setAllowedOrigins(List.of("http://localhost:4200"));
    config.setAllowedMethods(List.of("GET", "POST", "PUT", "DELETE", "OPTIONS"));
    config.setAllowedHeaders(List.of("*"));
    return config;
}));
```

Or if you’re not using CORS, verify that the endpoint allows the method:

```java
@PostMapping("/add/bapi")
```

but if you’re sending a GET request — it will 403 or 405.

---

## 💥 5️⃣ Custom `AccessDeniedHandler` or `Filter` Blocking Requests

**Why it happens:**

- You added a custom filter or handler that’s prematurely rejecting requests (e.g., token validation logic).
    

**Fix:**

- Check custom filters (`OncePerRequestFilter`, etc.) for conditions like:
    
    ```java
    if (tokenInvalid) {
        response.setStatus(HttpServletResponse.SC_FORBIDDEN);
        return;
    }
    ```
    
- Add proper logging inside those filters to debug.
    

---

## 💥 6️⃣ Anonymous Access Blocked (No Authentication Yet)

**Log example:**

```
Access is denied (user is anonymous); redirecting to login page
```

**Why it happens:**

- You’re trying to access a protected resource **without being logged in**.
    
- The endpoint is not in `.permitAll()` list.
    

**Fix:**  
Add to security rules:

```java
.requestMatchers("/login", "/register", "/public/**").permitAll()
```

---

## 💥 7️⃣ Session / Cookie Timeout or Invalid Session ID

**Why it happens:**

- Session expired or user logged out.
    
- Spring Security invalidates the session — any subsequent POST triggers a 403.
    

**Fix:**

- Re-login.
    
- Increase session timeout if needed.
    
- For APIs, prefer stateless JWT/Bearer authentication.
    

---

## 💥 8️⃣ CORS Policy + Security Filter Conflict

**Log example:**

```
Access to fetch at 'http://localhost:8080/api' from origin 'http://localhost:4200' has been blocked by CORS policy
```

**Why it happens:**

- Browser preflight request rejected before Spring Security can handle it.
    
- CORS misconfiguration combined with security filters.
    

**Fix:**  
Enable proper CORS mapping as shown above, and call:

```java
http.cors(Customizer.withDefaults());
```

---

## 💥 9️⃣ Misconfigured Ant Matchers

**Why it happens:**

- Overlapping or incorrect URL patterns cause some requests to fall under more restrictive rules.
    

**Example:**

```java
.requestMatchers("/api/*").permitAll() // only matches one level (e.g. /api/foo)
```

But your URL is `/api/foo/bar` → blocked!

**Fix:**  
Use:

```java
.requestMatchers("/api/**").permitAll()
```

---

## 💥 10️⃣ CSRF Token Mismatch on Redirect

**Why it happens:**

- You logged in or changed session state, then sent another POST from the old tab/form with stale token.
    
- Session and token no longer match.
    

**Fix:**

- Refresh the page before submitting again.
    
- Or disable CSRF for APIs.
    

---

### 🧠 TL;DR — Quick Debug Checklist

|Error Type|Typical Log|Common Fix|
|---|---|---|
|Invalid CSRF token|`Invalid CSRF token found`|Disable or send valid token|
|Missing role|`does not have required authority`|Assign correct role|
|CORS blocked|`blocked by CORS policy`|Enable CORS config|
|Anonymous user|`user is anonymous`|`.permitAll()` or authenticate|
|Method not allowed|`Request method 'POST' not supported`|Fix mapping|
|Session invalid|`Invalid session ID`|Re-login / reissue token|

---

Would you like to show me your current **`SecurityConfig`** and the **controller method** for `/add/bapi`?  
Then I can tell you _exactly_ which of these 403 causes applies to you and how to fix it cleanly.