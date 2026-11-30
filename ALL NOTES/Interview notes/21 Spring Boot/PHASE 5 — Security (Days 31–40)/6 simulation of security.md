---
notion_page_id: 3f5db6aa-17a8-81ee-bd9a-cc064f7c8d42
---
Excellent 🔥  
Now we move to the **real core**.

You already understand:

- Filters intercept requests
    
- Order matters
    
- `chain.doFilter()` controls flow
    

Now we simulate what Spring Security actually does:

> Store authenticated user information for the duration of a request.

We will build:

1. A simple `Authentication` object
    
2. A simple `SecurityContext`
    
3. A filter that sets authentication
    
4. Access that authentication inside controller
    

No Spring Security yet.  
We simulate it manually.

---

# 🧠 Step 1 — Create Simple Authentication Model

Create:

```plaintext
security/
  SimpleAuthentication.java
  SimpleSecurityContext.java
  SimpleSecurityContextHolder.java
```

---

## 🟢 SimpleAuthentication

```java
package com.example.filterdemo.security;

public class SimpleAuthentication {

    private final String username;
    private final boolean authenticated;

    public SimpleAuthentication(String username, boolean authenticated) {
        this.username = username;
        this.authenticated = authenticated;
    }

    public String getUsername() {
        return username;
    }

    public boolean isAuthenticated() {
        return authenticated;
    }
}
```

This represents:

> Who is the current user?

---

## 🟡 SimpleSecurityContext

```java
package com.example.filterdemo.security;

public class SimpleSecurityContext {

    private SimpleAuthentication authentication;

    public SimpleAuthentication getAuthentication() {
        return authentication;
    }

    public void setAuthentication(SimpleAuthentication authentication) {
        this.authentication = authentication;
    }
}
```

---

## 🔴 SimpleSecurityContextHolder (IMPORTANT)

```java
package com.example.filterdemo.security;

public class SimpleSecurityContextHolder {

    private static final ThreadLocal<SimpleSecurityContext> contextHolder =
            new ThreadLocal<>();

    public static SimpleSecurityContext getContext() {
        SimpleSecurityContext context = contextHolder.get();
        if (context == null) {
            context = new SimpleSecurityContext();
            contextHolder.set(context);
        }
        return context;
    }

    public static void clearContext() {
        contextHolder.remove();
    }
}
```

---

# 🧠 Why ThreadLocal?

Each HTTP request runs on a separate thread.

ThreadLocal ensures:

- User A’s authentication does NOT mix with User B’s.
    
- Context is per request.
    

This is exactly how Spring Security works internally.

---

# 🧪 Step 2 — Create Authentication Filter

`SimpleAuthFilter.java`

```java
package com.example.filterdemo.filter;

import com.example.filterdemo.security.SimpleAuthentication;
import com.example.filterdemo.security.SimpleSecurityContextHolder;
import jakarta.servlet.*;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;

import java.io.IOException;

@Component
@Order(1)
public class SimpleAuthFilter implements Filter {

    @Override
    public void doFilter(
            ServletRequest request,
            ServletResponse response,
            FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest httpRequest = (HttpServletRequest) request;

        String username = httpRequest.getHeader("X-USER");

        if (username != null) {
            SimpleAuthentication auth =
                    new SimpleAuthentication(username, true);

            SimpleSecurityContextHolder
                    .getContext()
                    .setAuthentication(auth);
        }

        chain.doFilter(request, response);

        // Clear context after request completes
        SimpleSecurityContextHolder.clearContext();
    }
}
```

---

# 🧪 Step 3 — Use It Inside Controller

Modify your controller:

```java
package com.example.filterdemo.controller;

import com.example.filterdemo.security.SimpleAuthentication;
import com.example.filterdemo.security.SimpleSecurityContextHolder;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class TestController {

    @GetMapping("/hello")
    public String hello() {

        SimpleAuthentication auth =
                SimpleSecurityContextHolder
                        .getContext()
                        .getAuthentication();

        if (auth == null || !auth.isAuthenticated()) {
            return "Not authenticated";
        }

        return "Hello " + auth.getUsername();
    }
}
```

---

# 🧪 Step 4 — Test It

### Without Header

```http
GET /hello
```

Response:

```
Not authenticated
```

---

### With Header

```http
GET /hello
X-USER: nanna
```

Response:

```
Hello nanna
```

---

# 🧠 What Just Happened?

Flow:

```mermaid
sequenceDiagram
    participant Client
    participant SimpleAuthFilter
    participant SecurityContext
    participant Controller

    Client->>SimpleAuthFilter: Request + X-USER header
    SimpleAuthFilter->>SecurityContext: Set Authentication
    SimpleAuthFilter->>Controller: chain.doFilter()
    Controller->>SecurityContext: Read Authentication
    Controller->>Client: Response
```

---

# 🔥 This Is Exactly What Spring Security Does

Replace:

|Our Manual Version|Spring Security Version|
|---|---|
|SimpleAuthentication|Authentication|
|SimpleSecurityContext|SecurityContext|
|SimpleSecurityContextHolder|SecurityContextHolder|
|SimpleAuthFilter|JwtAuthenticationFilter|

Same concept.

---

# 🧠 Now You Understand Core Idea

SecurityContext is:

> A per-request container that stores the authenticated user.

Filter sets it.  
Controller reads it.

---

# 🎯 Why This Is Powerful

Because now:

- Controllers don’t parse headers.
    
- Controllers don’t validate tokens.
    
- Controllers just read SecurityContext.
    

Security is centralized.

---

# 🚀 Next Step

Now we can move to:

👉 Replace X-USER header with JWT token  
👉 Implement real JWT validation filter  
👉 Connect it with real Spring Security  
👉 See how SecurityContextHolder works internally

Which one do you want next?