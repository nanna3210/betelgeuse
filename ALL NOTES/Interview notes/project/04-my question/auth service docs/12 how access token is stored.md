---
notion_page_id: 3f5db6aa-17a8-812c-9e2d-f50e3cea818f
---
You’ve touched on the "paradox" of statelessness!

When we say JWT is **stateless**, we mean the **server** doesn't keep a record of your session in its memory or database. It just trusts the "stamp of authenticity" on the token.

However, the **client** (your Angular app) has to be the one responsible for "remembering" it. Here is the lifecycle of how that token gets sent every time you hit the home page:

---

### 1. The Storage Phase (The "Wallet")

Once your Angular app logs in and receives the JWT from the backend, it needs to put it somewhere persistent so it doesn't vanish if you refresh the page.

- **Option A: `localStorage`** (Most common for beginners/SPAs). It stays there even if you close the browser.
    
- **Option B: `sessionStorage`** (Deleted when the tab is closed).
    
- **Option C: HttpOnly Cookie** (Most secure, as JavaScript can't touch it, but requires a specific backend setup).
    

### 2. The Automatic Sending (The "Passport")

In a Spring Boot + Angular setup, you don't manually attach the token in every single component's code. That would be messy. Instead, you use an **HTTP Interceptor**.

Think of an Interceptor like a "Security Guard" at the airport who checks every single suitcase (request) leaving your app.

**How it works in Angular:**

1. You write one piece of code (an `HttpInterceptor`).
    
2. Every time you call `http.get('/api/home')`, the Interceptor "intercepts" the request.
    
3. It grabs the token from `localStorage`.
    
4. It clones the request and adds the **Authorization Header**:
    
    `Authorization: Bearer <your_jwt_token>`
    
5. The request is then sent to the Spring Boot server.
    

### 3. The Server Verification (The "Scanner")

When the request hits your Spring Boot `/home` controller:

1. **Spring Security** intercepts the request.
    
2. It looks at the `Authorization` header.
    
3. It validates the signature. If the signature is valid, it says, _"I don't know who this person was 5 minutes ago, but this token is signed by me, so come on in!"_
    
4. It extracts the username from the token and sets the `SecurityContext`.
    

---

### The Flow Diagram

Plaintext

```
[ Angular App ]                                  [ Spring Boot API ]
      |                                                 |
1. Click "Home"                                         |
      |                                                 |
2. Interceptor: Get JWT from LocalStorage               |
      |                                                 |
3. Send Request: GET /home + [Header: Bearer JWT] ----> |
                                                        | 4. Security Filter: 
                                                        |    Is token valid? YES.
                                                        |    Is it expired? NO.
                                                        |
<-------------------- 5. Send Home Data (JSON) ---------|
```

### Why is this better than Sessions?

In a traditional session-based app, if you had 1,000,000 users, the server would have to store 1,000,000 session IDs in its RAM. With JWT, the server stores **zero**. The 1,000,000 users carry their own "session" in their pocket (the browser storage).

### A Common "Gotcha"

Since the server is stateless, **you cannot "log out" a user from the server-side.** To log a user out with JWT, your Angular app simply deletes the token from `localStorage`. The server doesn't even know it happened!

Would you like to see a simple **Angular Interceptor** code snippet that automatically adds the JWT to your requests?