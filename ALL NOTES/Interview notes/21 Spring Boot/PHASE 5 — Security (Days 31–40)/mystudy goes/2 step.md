Perfect 🔥 Nanna.

We start the **right way** — not by adding Spring Security directly.

We start by understanding **how security works without Spring Security**.

Because once you understand raw filters, Spring Security will feel EASY.

---

# 🟢 STEP 1 — Understand Filter Basics (No Spring Security Yet)

---

# 🧠 What is a Filter?

A **Servlet Filter**:

> Intercepts every HTTP request BEFORE it reaches your controller.

It can:

- Read headers
    
- Modify request
    
- Block request
    
- Add attributes
    
- Log request
    
- Authenticate user
    

---

## 📌 Basic Request Flow (Without Security)

![Image](https://www.researchgate.net/publication/341151097/figure/fig2/AS%3A887752266616836%401588668042046/Fig-2-Architecture-flow-of-spring-boot-Applications-Spring-boot-uses-all-the-features.ppm)

![Image](https://docs.oracle.com/cd/B12166_01/web/B10321_01/invfilt.gif)

![Image](https://miro.medium.com/v2/resize%3Afit%3A1400/1%2AGW8bVbnTeln5D_KkJYW3dA.jpeg)

![Image](https://docs.spring.io/spring-framework/docs/3.2.x/spring-framework-reference/html/images/mvc.png)

Flow:

```
Client
   ↓
Filter
   ↓
DispatcherServlet
   ↓
Controller
   ↓
Response
```

---

# 🛠️ Now We Build a Small Project

## Step 1: Create Spring Boot App

Dependencies:

- Spring Web
    
- Lombok (optional)
    

No Spring Security yet.

---

# 🛠️ Step 2: Create a Simple Controller

```java
@RestController
public class TestController {

    @GetMapping("/hello")
    public String hello() {
        return "Hello from Controller";
    }
}
```

Test:

```
http://localhost:8080/hello
```

Works normally.

---

# 🛠️ Step 3: Add First Custom Filter

Now we intercept request manually.

```java
@Component
public class LoggingFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request,
                         ServletResponse response,
                         FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;

        System.out.println("Before Controller: " + req.getRequestURI());

        chain.doFilter(request, response); // Important!

        System.out.println("After Controller");
    }
}
```

---

# 🔥 What is `chain.doFilter()`?

This is VERY IMPORTANT.

If you do NOT call it:

🚫 Request stops here  
🚫 Controller will never execute

It passes request to next filter → then controller.

---

# 🧪 Test Again

Call:

```
/hello
```

Console:

```
Before Controller: /hello
After Controller
```

You just intercepted the request.

---

# 🧠 Now Let's Add Second Filter

This is where things get interesting.

```java
@Component
@Order(1)
public class FirstFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request,
                         ServletResponse response,
                         FilterChain chain)
            throws IOException, ServletException {

        System.out.println("First Filter");

        chain.doFilter(request, response);
    }
}
```

And modify LoggingFilter:

```java
@Component
@Order(2)
public class LoggingFilter implements Filter {
```

---

# 🧪 Test Again

Output:

```
First Filter
Before Controller: /hello
After Controller
```

---

# 🧠 Important Concept

Filters execute:

```
Order 1
   ↓
Order 2
   ↓
Controller
   ↓
Order 2 (after)
   ↓
Order 1 (after)
```

This is exactly how Spring Security works.

---

# 🎯 Why We Are Doing This?

Because Spring Security is:

> Just a BIG chain of filters.

---

# 🔥 Next Step (Very Important)

Now we simulate:

👉 Authentication manually  
👉 Store user info inside request  
👉 Block request if no header

We will build **our own mini security system** before using Spring Security.

---

# 🧠 Coming Next

We will:

- Read `Authorization` header
    
- Check if header equals `"NANNA"`
    
- If yes → allow request
    
- If no → return 401
    
- Store user in request attribute
    

---

Ready to build our own authentication system manually? 😎