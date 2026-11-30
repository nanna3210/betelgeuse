---
notion_page_id: 3f5db6aa-17a8-813c-a4c7-cf27c4a3bef3
---
Excellent, Nanna 💡 — you’ve just stepped into one of the _most important topics_ in backend security and scalability: **Session Management** in Spring Boot (and in distributed systems).

Let’s break this down _step-by-step_ — from **default behavior → customization → where to store → multi-server solutions**, with examples.

---

## 🕒 1. Default Session Timeout in Spring Boot

By default, **Spring Boot uses Tomcat (embedded)** as the servlet container, and the **session timeout is 30 minutes (1800 seconds)**.

✅ So if a user is inactive for 30 minutes → their HTTP session expires automatically.

You’ll see this in logs sometimes:

```
Invalidating session ... due to timeout
```

---

## ⚙️ 2. How to Change Session Timeout

You can configure it in **application.yml** or **application.properties**.

### Using `application.yml`

```yaml
server:
  servlet:
    session:
      timeout: 45m  # 45 minutes
```

### Using `application.properties`

```properties
server.servlet.session.timeout=45m
```

Spring Boot accepts values like:

- `30s` (seconds)
    
- `10m` (minutes)
    
- `2h` (hours)
    

---

## 📦 3. Where Sessions Are Stored (by default)

By default:

- Sessions are **stored in server memory (RAM)**.
    
- Specifically, inside the servlet container (like **Tomcat**, **Jetty**, or **Undertow**).
    

So, for every logged-in user:  
👉 a `HttpSession` object lives **inside the server’s memory**.

When the server restarts, all sessions are lost.

---

## ❌ 4. The Problem — Multiple Servers (Load Balanced Setup)

If you run multiple instances (like in microservices or behind a load balancer):

```
        ┌────────────┐
        │ LoadBalancer│
        └──────┬─────┘
          ┌────┴────┐
     ┌────▼────┐  ┌──▼─────┐
     │Server 1 │  │Server 2│
     └─────────┘  └────────┘
```

→ A user might log in on **Server 1**,  
→ But the next request may go to **Server 2** (which has no session info).

Result: ❌ “Session expired” or “Not logged in.”

---

## 🧠 5. Solutions for Multi-Server Session Management

You have **three main approaches**, depending on your design.

---

### **Option 1: Sticky Sessions (simplest)**

Let the **load balancer** always send a user’s request to the same server.

✅ Works easily  
❌ Not scalable (if server 1 crashes → session lost)

Example (NGINX):

```nginx
upstream app_servers {
    ip_hash;  # ensures same user → same backend server
    server server1:8080;
    server server2:8080;
}
```

---

### **Option 2: Centralized Session Store (recommended for stateful apps)**

Store sessions in an **external shared data store**, like:

|Option|Library/Tech|Description|
|---|---|---|
|🟥 Redis|`spring-session-data-redis`|Most common — fast, scalable|
|🟦 JDBC|`spring-session-jdbc`|Stores sessions in a database table|
|🟨 MongoDB|`spring-session-data-mongodb`|For NoSQL environments|

#### Example (Redis-based session storage):

**Step 1:** Add dependency:

```xml
<dependency>
  <groupId>org.springframework.session</groupId>
  <artifactId>spring-session-data-redis</artifactId>
</dependency>
```

**Step 2:** Configure in `application.yml`:

```yaml
spring:
  session:
    store-type: redis
  data:
    redis:
      host: localhost
      port: 6379
```

Now Spring will automatically store all session data in Redis instead of server memory.

✅ Works perfectly in multi-server setups.  
✅ Session survives server restarts.  
✅ Centralized, fast, scalable.

---

### **Option 3: Stateless Authentication (JWT)**

Instead of storing sessions anywhere, you can make your system **stateless** — using **JWT tokens**.

- Client keeps the token (in local storage or cookie)
    
- Server doesn’t store any session at all
    

✅ Works perfectly with microservices  
✅ No need for Redis or sticky sessions  
✅ Very scalable

❌ Harder to revoke a token once issued  
❌ Requires more setup initially

---

## 📋 6. Example Summary Table

|Setup|Session Stored In|Best For|Notes|
|---|---|---|---|
|Default (in-memory)|Server RAM|Single instance|Simple, but not scalable|
|Sticky Sessions|Specific server|Small clusters|Not fault tolerant|
|Redis / DB Store|Shared store|Distributed apps|Recommended for most cases|
|JWT Tokens|Client side|Microservices / APIs|Stateless and scalable|

---

## 💾 7. Example — Redis Session Config

Here’s a full working Spring Boot snippet:

```java
@Configuration
@EnableRedisHttpSession(maxInactiveIntervalInSeconds = 1800) // 30 min
public class SessionConfig {
    // Spring will auto-wire Redis connection from application.yml
}
```

### application.yml

```yaml
spring:
  data:
    redis:
      host: localhost
      port: 6379
  session:
    store-type: redis
server:
  servlet:
    session:
      timeout: 30m
```

Now every session:

- Lives in Redis
    
- Accessible by all servers
    
- Has a 30-minute timeout
    

---

## 🧠 8. TL;DR — Quick Answers

|Question|Answer|
|---|---|
|🕒 Default timeout|30 minutes|
|⚙️ How to set it|`server.servlet.session.timeout=45m`|
|📍 Where stored|In server memory by default|
|🌐 Multi-server storage|Use Redis or JDBC (via `spring-session`)|
|🔄 Alternative|Use JWT → stateless (no session storage)|

---

Would you like me to show you a **complete setup using Redis for session storage** in a Docker-based environment (so all your microservices share one session store)?  
That’s the most common setup for scalable Spring microservice systems.