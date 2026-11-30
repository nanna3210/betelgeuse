---
notion_page_id: 3f5db6aa-17a8-815f-8105-eedcc7f202f7
---
Great question—this is **very practical + interview favorite** 🔥  
Let’s break it down in a way you’ll actually _use in real apps_.

---

# 🧠 1. `window` Object (Most Common Usage)

👉 `window` is the **global object** in the browser.

## ✅ Common Uses

### 🔹 Navigation

```ts
window.location.href = '/login';
```

### 🔹 Reload / Redirect

```ts
window.location.reload();
```

### 🔹 Access browser info

```ts
console.log(window.innerWidth);
```

### 🔹 Timers

```ts
window.setTimeout(() => console.log('Hi'), 1000);
```

### 🔹 Storage access

```ts
window.localStorage.setItem('token', '123');
```

---

## 💼 Real-world Use Cases

- Redirect after login
    
- Detect screen size (responsive UI)
    
- Global event handling
    

---

# 🧠 2. `localStorage` (Most Used Storage 🔥)

👉 Persistent storage (NO expiry)

## ✅ Common Uses

### 🔹 Store JWT Token

```ts
localStorage.setItem('token', 'abc123');
```

### 🔹 Get Token

```ts
const token = localStorage.getItem('token');
```

### 🔹 Remove

```ts
localStorage.removeItem('token');
```

---

## 💼 Real-world Use Cases

- Auth token (JWT)
    
- User preferences (theme, language)
    
- Remember login
    

---

## ⚠️ Important

- Stored as **string only**
    

```ts
localStorage.setItem('user', JSON.stringify(user));
```

---

# 🧠 3. `sessionStorage`

👉 Same as localStorage BUT:

- Cleared when tab closes
    

---

## ✅ Common Uses

```ts
sessionStorage.setItem('otp', '123456');
```

---

## 💼 Real-world Use Cases

- OTP/session data
    
- Temporary form data
    
- Multi-step forms
    

---

# 🧠 4. Cookies

👉 Small data stored with requests

---

## ✅ Common Uses

```ts
document.cookie = "token=abc123";
```

---

## 💼 Real-world Use Cases

- Authentication (secure cookies)
    
- Tracking / analytics
    
- Server-side session
    

---

# ⚔️ Comparison (VERY IMPORTANT)

|Feature|localStorage|sessionStorage|Cookies|
|---|---|---|---|
|Expiry|No|Tab close|Configurable|
|Size|~5MB|~5MB|~4KB|
|Sent to server|❌|❌|✅|
|Use case|Token, prefs|Temp data|Auth/session|

---

# ⚡ When to Use What

|Scenario|Use|
|---|---|
|JWT token|localStorage ⚠️ (or cookie better)|
|OTP|sessionStorage|
|Theme (dark mode)|localStorage|
|Secure auth|Cookies (HttpOnly)|

---

# 🔥 Angular Real Example

## Save token after login

```ts
login() {
  this.http.post('/api/login', body).subscribe((res: any) => {
    localStorage.setItem('token', res.token);
  });
}
```

---

## Use token in interceptor

```ts
const token = localStorage.getItem('token');
```

---

# 🚨 Security Warning (VERY IMPORTANT)

❌ Don’t store sensitive data in localStorage  
👉 Vulnerable to **XSS attacks**

✅ Better:

- Use **HttpOnly cookies** for auth
    

---

# ⚡ Flow

```mermaid
graph TD
A[User Login] --> B[Store Token]
B --> C[localStorage / Cookie]
C --> D[Send with API]
```

---

# 🎯 Interview Answer (Perfect)

👉

> `window` is the global browser object used for navigation, timers, and accessing browser APIs.  
> `localStorage` is used for persistent client-side storage, `sessionStorage` for temporary session data, and cookies for server communication and authentication.

---

# ❓ Common & Tricky Interview Questions

### 1. localStorage vs sessionStorage?

👉 Persistence vs session-based

---

### 2. Why cookies for auth?

👉 Can be **HttpOnly + Secure**

---

### 3. Can localStorage store objects?

👉 Yes → using `JSON.stringify`

---

### 4. Is localStorage secure?

👉 ❌ No (XSS risk)

---

# 🚀 Pro Tips

- Use **Interceptor + localStorage** combo
    
- Use **cookies for production auth**
    
- Always **handle null values**
    

---

If you want next 🔥  
I can show:

- Angular Auth Flow (JWT + interceptor + refresh token)
    
- Secure login system (Spring Boot + Angular)
    

Just say 👍