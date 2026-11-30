Let’s gooo 🔥 Nanna.

Now we build the most important concept:

> 🧠 Our own mini **SecurityContextHolder** using `ThreadLocal`

This is the heart of Spring Security.

---

# 🟢 STEP 3 — Build Our Own SecurityContext (ThreadLocal Based)

---

# 🧠 First Understand The Problem

Right now we store user here:

```java
req.setAttribute("username", "Nanna");
```

❌ Only controller can access  
❌ Service layer can’t access  
❌ Not global  
❌ Not clean

We need:

> A global per-request user storage

But NOT static global for all users 😈

We need:

> Per-request global storage

---

# 🧠 How Spring Solves This?

Using:

```text
ThreadLocal
```

Because:

👉 Each HTTP request runs on a separate thread  
👉 ThreadLocal stores data per thread  
👉 So each request gets its own user

---

# 🧠 Visual Understanding

![Image](https://i.sstatic.net/Dhws6.jpg)

![Image](https://miro.medium.com/v2/resize%3Afit%3A1200/1%2A0Uuwb_z2SgHnUCdN5ecLzg.png)

![Image](https://docs.spring.io/spring-security/site/docs/5.2.11.RELEASE/reference/html/images/security-interception.png)

![Image](https://miro.medium.com/v2/resize%3Afit%3A1200/0%2AciW8p5EXpr70L87_.png)

---

# 🛠️ Step 1 — Create Our Own SecurityContext

## 1️⃣ Create User class

```java
public class UserContext {

    private String username;
    private String role;

    public UserContext(String username, String role) {
        this.username = username;
        this.role = role;
    }

    public String getUsername() {
        return username;
    }

    public String getRole() {
        return role;
    }
}
```

---

## 2️⃣ Create SecurityContextHolder

```java
public class MySecurityContextHolder {

    private static final ThreadLocal<UserContext> contextHolder = new ThreadLocal<>();

    public static void setUser(UserContext user) {
        contextHolder.set(user);
    }

    public static UserContext getUser() {
        return contextHolder.get();
    }

    public static void clear() {
        contextHolder.remove();
    }
}
```

🔥 This is EXACTLY what Spring does internally.

---

# 🛠️ Step 2 — Modify AuthFilter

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
            return;
        }

        // Set user in ThreadLocal
        UserContext user = new UserContext("Nanna", "ADMIN");
        MySecurityContextHolder.setUser(user);

        try {
            chain.doFilter(request, response);
        } finally {
            // IMPORTANT: clear after request
            MySecurityContextHolder.clear();
        }
    }
}
```

---

# 🚨 VERY IMPORTANT

Why clear inside `finally`?

Because:

- Threads are reused in Tomcat
    
- If we don’t clear
    
- Next request may get previous user 😱
    

This is called:

> ThreadLocal memory leak problem

---

# 🛠️ Step 3 — Update Controller

Now controller does NOT need HttpServletRequest.

```java
@RestController
public class TestController {

    @GetMapping("/hello")
    public String hello() {

        UserContext user = MySecurityContextHolder.getUser();

        return "Hello " + user.getUsername() + 
               " with role " + user.getRole();
    }
}
```

---

# 🧪 Test Again

### With Header:

```
Authorization: NANNA
```

Response:

```
Hello Nanna with role ADMIN
```

Works 🎉

---

# 🧠 What You Just Built

You built:

- Authentication
    
- Authorization
    
- Global user context
    
- ThreadLocal security system
    
- Filter based architecture
    

This is 70% of Spring Security internals.

---

# 🔥 Now The Big Reveal

Spring Security internally has:

|Your Code|Spring Security|
|---|---|
|MySecurityContextHolder|SecurityContextHolder|
|UserContext|Authentication|
|AuthFilter|UsernamePasswordAuthenticationFilter / JWT Filter|
|ThreadLocal|ThreadLocal|

You just re-created Spring Security basics.

---

# 🎯 Now Next Level

Now we replace:

```text
MySecurityContextHolder
```

With:

```text
Spring Security's SecurityContextHolder
```

And see how framework formalizes everything.

---

Next Step:

👉 Add Spring Security dependency  
👉 Observe default behavior  
👉 Then manually insert Authentication object

Ready to enter actual Spring Security now? 😎