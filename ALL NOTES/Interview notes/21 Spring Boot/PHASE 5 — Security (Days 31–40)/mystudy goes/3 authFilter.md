---
notion_page_id: 3f5db6aa-17a8-81a3-bc48-f70d1ddf1f72
---
Perfect 😎 Nanna.

Now we build **our own mini security system** manually.

No Spring Security.  
Just pure filter logic.

This will make Spring Security feel EASY later.

---

# 🟢 STEP 2 — Build Manual Authentication Filter

---

# 🎯 Goal

We will:

- Read `Authorization` header
    
- If header = `"NANNA"` → allow
    
- Else → return **401 Unauthorized**
    
- Store user info inside request
    

---

# 🧠 How It Will Work

```text
Client → AuthFilter → Controller
```

If header missing ❌  
If header wrong ❌  
If header correct ✅

---

# 🛠️ Step 1 — Create AuthFilter

```java
@Component
@Order(1)
public class AuthFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request,
                         ServletResponse response,
                         FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;

        String authHeader = req.getHeader("Authorization");

        if (authHeader == null || !authHeader.equals("NANNA")) {
            res.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            res.getWriter().write("Unauthorized");
            return; // STOP HERE
        }

        // Store user info
        req.setAttribute("username", "Nanna");

        chain.doFilter(request, response);
    }
}
```

---

# 🧠 Important Concept

Notice this line:

```java
return;
```

If we don't call `chain.doFilter()`, request STOPS.

This is exactly how security blocks access.

---

# 🛠️ Step 2 — Update Controller to Read User

```java
@RestController
public class TestController {

    @GetMapping("/hello")
    public String hello(HttpServletRequest request) {
        String username = (String) request.getAttribute("username");
        return "Hello " + username;
    }
}
```

---

# 🧪 Test It

## ❌ Without Header

```http
GET /hello
```

Response:

```
401 Unauthorized
```

---

## ❌ Wrong Header

```http
Authorization: ABC
```

Response:

```
401 Unauthorized
```

---

## ✅ Correct Header

```http
Authorization: NANNA
```

Response:

```
Hello Nanna
```

---

# 🔥 Congratulations

You just built:

- Authentication
    
- Authorization
    
- User context storage
    
- Access control
    

Without Spring Security.

---

# 🧠 What Problem Do We Have Now?

Big problem:

We stored user in:

```java
req.setAttribute("username", "Nanna");
```

This only works:

- Inside controller
    
- Same request
    

But in real apps we need:

- Access user in Service layer
    
- Access user globally
    
- Access user in any class
    

This is why Spring Security created:

> SecurityContext

---

# 🟢 NEXT STEP

Now we will simulate:

👉 Global user storage  
👉 Like Spring Security's `SecurityContextHolder`

We will create:

```text
ThreadLocal based SecurityContext
```

Exactly how Spring Security does it internally.

---

Ready to build our own mini `SecurityContextHolder`? 😎