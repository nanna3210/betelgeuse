---
notion_page_id: 3f5db6aa-17a8-813b-adcf-dc07feadadff
---
Excellent question again, Nanna 👏 — you’re thinking like a backend security pro now.  
Let’s make this super clear and easy to remember 👇

---

## 🧩 1️⃣ What CSRF actually protects

**CSRF (Cross-Site Request Forgery)** protects your web app from **malicious websites** making **unwanted actions** on behalf of an authenticated user.

In simple terms:

> CSRF protection is for **requests that _change_ something** (state-changing operations).

---

## ⚙️ 2️⃣ Idempotent vs. Non-idempotent operations

Let’s recall:

|Type|Example|Description|
|---|---|---|
|**Idempotent**|`GET`, `HEAD`, sometimes `PUT`|Calling it multiple times **doesn’t change** the result (safe/read-only)|
|**Non-idempotent**|`POST`, `PATCH`, `DELETE`|Calling it multiple times **changes state** (unsafe)|

---

## 🔒 3️⃣ When CSRF protection is needed

✅ **CSRF protection applies mainly to non-idempotent operations**, like:

- Creating a record (`POST /users`)
    
- Updating (`PATCH /users/1`)
    
- Deleting (`DELETE /users/1`)
    

Because these actions **change data** on the server.

❌ You **don’t need CSRF** for:

- `GET` requests (just reading data)
    
- APIs that are stateless (like pure REST APIs using JWTs)
    

---

## 🧠 4️⃣ Why Spring Security enforces CSRF only for state-changing requests

Spring Security automatically:

- **Ignores CSRF checks** for safe methods (`GET`, `HEAD`, `TRACE`, `OPTIONS`)
    
- **Requires CSRF tokens** for modifying requests (`POST`, `PUT`, `DELETE`, `PATCH`)
    

That’s because browsers can be tricked into **sending POSTs automatically** via forms or scripts — that’s where CSRF happens.

---

## 🧩 5️⃣ Example

If your app has:

```http
POST /transfer-money
```

and the user is already logged in,  
a hacker’s site could silently submit that form unless CSRF protection stops it.

But for:

```http
GET /transactions
```

there’s no risk — it just fetches data.

---

## ✅ 6️⃣ Summary note

|Concept|Description|
|---|---|
|**CSRF**|Prevents unwanted state-changing requests from other sites|
|**Protects**|Only non-idempotent (state-changing) operations|
|**Spring defaults**|Protects POST, PUT, PATCH, DELETE; ignores GET, HEAD, OPTIONS|
|**Not needed for**|Read-only endpoints or stateless APIs (JWT, token-based auth)|

---

💡 **Simple rule to remember:**

> “CSRF protects actions that _change data_, not those that _read data_.”

---

Would you like me to show **how Spring Security automatically handles CSRF tokens in forms** (like in Thymeleaf or Angular)?