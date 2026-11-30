---
notion_page_id: 3f5db6aa-17a8-817f-a594-ce48c38c0d85
---
That’s a great question — let’s unpack it step-by-step clearly 👇

---

### 🌐 1. Why GET parameters appear in the URL

When you send a **GET** request, the parameters are part of the **query string** in the URL.  
Example:

```
GET /login?username=nanna&password=1234
```

- Everything after the `?` becomes visible in the browser’s address bar.
    
- Because the URL is stored in browser history, logs, and server access logs — sensitive data can leak.
    

So **GET** requests are considered **not secure for sensitive data** (like passwords or tokens).

---

### 📩 2. Why POST parameters don’t show in the URL

When you send a **POST** request:

- The parameters go in the **request body**, not the URL.
    
- That means they’re not visible in browser history or address bar.
    
- Still, they **can** be intercepted if you’re not using HTTPS — but they’re not exposed in the visible URL.
    

Example:

```
POST /login
Body: username=nanna&password=1234
```

---

### 🛡️ 3. What CSRF does (and doesn’t do)

**CSRF (Cross-Site Request Forgery)** protection doesn’t hide parameters.  
It’s not about visibility — it’s about **trust** and **origin**.

- CSRF protection ensures that **only legitimate requests** from your web app (not from a hacker’s site) are processed.
    
- It does this by using a **CSRF token**, a secret value added to every POST/PUT/DELETE form or AJAX request.
    
- When Spring Security enables CSRF, every **state-changing request** (non-idempotent ones like POST, PUT, DELETE) must include the correct token.
    

So:

> Enabling CSRF doesn’t hide parameters in the URL — it prevents **unauthorized sites** from submitting requests on behalf of an authenticated user.

---

### 🧩 4. How it all connects

|Type|Parameters in URL|Safe from CSRF?|Common Use|
|---|---|---|---|
|GET|✅ Yes (in query)|❌ Not protected (but usually safe because it should not change state)|Fetching data|
|POST|❌ Hidden in body|✅ CSRF token required|Submitting forms / changing data|

---

### 💡 TL;DR (Noob Note)

> 🧠 GET puts data in the URL (you can see it).  
> 🧠 POST hides data in the request body.  
> 🛡️ CSRF doesn’t hide data — it stops **fake requests** from other websites.  
> ⚙️ That’s why CSRF is used only for **POST/PUT/DELETE**, not GET — because GET should never change anything.

---

Would you like me to show how Spring Security actually validates the CSRF token in the filter chain (internally)?