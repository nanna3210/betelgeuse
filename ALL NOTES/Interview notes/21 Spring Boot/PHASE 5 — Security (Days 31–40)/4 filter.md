---
notion_page_id: 3f5db6aa-17a8-819d-b2ec-ca00c79c3cd3
---
Excellent 👏🔥  
Best way to understand filters = **build one manually**.

We’ll create a **very small Spring Boot project** and add:

1. A normal controller
    
2. A custom filter
    
3. See how request flows
    
4. Then we’ll break it intentionally
    

No Spring Security yet.  
Only pure Servlet filter.

---

# 🏗 Step 1 — Create Minimal Spring Boot Project

Create a new project:

```bash
spring init --dependencies=web filter-demo
```

Or via start.spring.io:

- Project: Maven
    
- Language: Java
    
- Dependency: Spring Web
    

---

# 📁 Project Structure

```plaintext
filter-demo/
 ├── FilterDemoApplication.java
 ├── controller/
 │     └── TestController.java
 ├── filter/
 │     └── LoggingFilter.java
```

---

# 🟢 Step 2 — Create Controller

`TestController.java`

```java
package com.example.filterdemo.controller;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class TestController {

    @GetMapping("/hello")
    public String hello() {
        System.out.println("Inside Controller");
        return "Hello World";
    }
}
```

---

# 🟡 Step 3 — Create Custom Filter

`LoggingFilter.java`

```java
package com.example.filterdemo.filter;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import org.springframework.stereotype.Component;

import java.io.IOException;

@Component
public class LoggingFilter implements Filter {

    @Override
    public void doFilter(
            ServletRequest request,
            ServletResponse response,
            FilterChain chain)
            throws IOException, ServletException {

        System.out.println("Before Controller (Filter)");

        // Continue request
        chain.doFilter(request, response);

        System.out.println("After Controller (Filter)");
    }
}
```

Notice:

- `@Component` automatically registers filter
    
- `chain.doFilter()` is critical
    

---

# 🧠 What Will Happen?

When you call:

```
GET http://localhost:8080/hello
```

Console output will be:

```plaintext
Before Controller (Filter)
Inside Controller
After Controller (Filter)
```

---

# 🏗 Visual Flow

```mermaid
sequenceDiagram
    participant Client
    participant Filter
    participant Controller

    Client->>Filter: GET /hello
    Filter->>Controller: chain.doFilter()
    Controller->>Filter: Return response
    Filter->>Client: Final response
```

Filter wraps the controller.

---

# 🔥 Step 4 — Break It Intentionally

Now modify filter:

```java
@Override
public void doFilter(ServletRequest request,
                     ServletResponse response,
                     FilterChain chain)
        throws IOException {

    System.out.println("Blocking request");

    response.getWriter().write("Blocked by filter");
}
```

Notice:

❌ No `chain.doFilter()`

Now call `/hello`.

Controller will NEVER execute.

Response:

```
Blocked by filter
```

---

# 🧠 Important Lesson

|With chain.doFilter()|Without chain.doFilter()|
|---|---|
|Controller executes|Controller blocked|
|Normal flow|Request stopped|

Filters control flow.

---

# 🧠 Step 5 — Add Condition (Mini Auth Simulation)

Let’s simulate simple authentication.

Modify filter:

```java
@Override
public void doFilter(ServletRequest request,
                     ServletResponse response,
                     FilterChain chain)
        throws IOException, ServletException {

    String token = ((jakarta.servlet.http.HttpServletRequest) request)
            .getHeader("X-TOKEN");

    if (token == null || !token.equals("secret")) {
        response.getWriter().write("Unauthorized");
        return;
    }

    chain.doFilter(request, response);
}
```

Now:

- If header `X-TOKEN: secret` → allowed
    
- Otherwise → blocked
    

Test:

```
GET /hello
```

Response:

```
Unauthorized
```

Now send header:

```
X-TOKEN: secret
```

Now works.

---

# 🧠 Now You Understand Core Security Mechanism

This simple filter is basically:

- Checking token
    
- Blocking request
    
- Allowing request
    

Spring Security does same thing, but advanced.

---

# 🏗 Final Mental Model

```mermaid
flowchart LR
  Client --> Filter --> Controller
```

Filter decides:

- Continue
    
- Or stop
    

---

# 🚀 Next Step

Now that you’ve built basic filter:

We move to:

👉 Add Authentication object manually  
👉 Simulate SecurityContext  
👉 Then see how Spring Security formalizes it

Ready to move to next level?