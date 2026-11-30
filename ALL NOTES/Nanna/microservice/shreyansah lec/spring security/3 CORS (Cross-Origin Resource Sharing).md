---
notion_page_id: 3f5db6aa-17a8-8171-9ccb-c6fa72ec4956
---
Great — let’s make **CORS** (Cross-Origin Resource Sharing) super clear 👇

---

## 🧩 What is CORS?

**CORS (Cross-Origin Resource Sharing)** is a **browser security mechanism** that controls whether a web page can make requests to a **different origin (domain, port, or protocol)** than the one it came from.

It’s enforced by browsers — **not by servers** — to prevent malicious websites from stealing sensitive data from another website.

---

## 🕹️ Example (to understand quickly)

Imagine:

- Your frontend runs at:  
    **[http://localhost:4200](http://localhost:4200/)** (Angular app)
    
- Your backend API runs at:  
    **[http://localhost:8080](http://localhost:8080/)** (Spring Boot)
    

If your frontend JavaScript tries to call:

```js
fetch("http://localhost:8080/api/bookings");
```

Browser says ❌:

> “Blocked by CORS policy: No 'Access-Control-Allow-Origin' header is present.”

Because `4200` and `8080` are **different origins** (ports differ).

---

## 🧱 What is an “Origin”?

An **origin** is defined by 3 parts:

```
Origin = Protocol + Host + Port
```

Examples:

|URL|Origin|
|---|---|
|[http://example.com](http://example.com/)|[http://example.com](http://example.com/)|
|[https://example.com](https://example.com/)|❌ Different (protocol changed)|
|[http://api.example.com](http://api.example.com/)|❌ Different (subdomain changed)|
|[http://example.com:8080](http://example.com:8080/)|❌ Different (port changed)|

So, even if your frontend and backend are on the **same machine**, different ports make them **different origins**.

---

## ⚙️ How CORS works

When the browser detects a cross-origin request, it performs a **CORS check** before sending the real request.

### 1️⃣ Simple request example

Frontend sends:

```js
fetch("http://localhost:8080/api/data");
```

Browser adds a special header automatically:

```
Origin: http://localhost:4200
```

If the backend responds with:

```
Access-Control-Allow-Origin: http://localhost:4200
```

✅ Request allowed.  
If not, ❌ browser blocks it.

---

### 2️⃣ Preflight request (OPTIONS)

For non-simple methods (like `POST`, `PUT`, `DELETE`) or custom headers,  
the browser first sends an **HTTP OPTIONS** request (called a “preflight”).

Example:

```
OPTIONS /api/save
Origin: http://localhost:4200
Access-Control-Request-Method: POST
```

Backend must respond with:

```
Access-Control-Allow-Origin: http://localhost:4200
Access-Control-Allow-Methods: POST, GET, OPTIONS
Access-Control-Allow-Headers: Content-Type, Authorization
```

Then the browser will send the real POST request.

---

## 🛠️ Enabling CORS in **Spring Boot**

You can enable CORS in multiple ways:

### ✅ Option 1: At controller level

```java
@CrossOrigin(origins = "http://localhost:4200")
@RestController
@RequestMapping("/api")
public class BookingController {
    @GetMapping("/bookings")
    public List<Booking> getAllBookings() {
        return bookingService.findAll();
    }
}
```

### ✅ Option 2: Globally using configuration

```java
@Configuration
public class WebConfig implements WebMvcConfigurer {

    @Override
    public void addCorsMappings(CorsRegistry registry) {
        registry.addMapping("/**")
                .allowedOrigins("http://localhost:4200")
                .allowedMethods("GET", "POST", "PUT", "DELETE", "OPTIONS")
                .allowedHeaders("*")
                .allowCredentials(true);
    }
}
```

---

## 🧰 Key CORS Response Headers

|Header|Description|
|---|---|
|`Access-Control-Allow-Origin`|Which origins can access the resource|
|`Access-Control-Allow-Methods`|Allowed HTTP methods (GET, POST, etc.)|
|`Access-Control-Allow-Headers`|Allowed custom headers (e.g., Authorization)|
|`Access-Control-Allow-Credentials`|Allows cookies/authorization headers|
|`Access-Control-Max-Age`|How long to cache preflight result|

---

## 🚫 Without CORS, what happens?

Without proper CORS headers:

- Browser blocks the response before your JavaScript sees it.
    
- The request **might still reach** the backend — but the browser won’t allow the frontend to read it.
    

This protects users from malicious websites making requests on their behalf.

---

## ⚖️ Advantages of CORS

✅ Allows secure, controlled communication between different origins.  
✅ Helps modern SPAs (Angular, React, Vue) talk to APIs hosted elsewhere.  
✅ Gives fine-grained control over what’s allowed.

---

## ⚠️ Disadvantages / Risks

❌ If misconfigured (e.g., `Access-Control-Allow-Origin: *` with `Allow-Credentials: true`), attackers can abuse it.  
❌ Adds preflight latency (especially with OPTIONS requests).  
❌ Can be tricky to debug in browser dev tools.

---

## 🧠 Summary

|Concept|Meaning|
|---|---|
|**Purpose**|Prevent malicious sites from accessing data on another origin|
|**Who enforces it**|Browser|
|**Who configures it**|Server (adds headers)|
|**Common fix**|Set CORS headers or enable via config|

---

If you want, I can show you:

- 🧪 A real browser example of how **preflight** works (OPTIONS request + real call)
    
- ⚙️ The correct **CORS setup for your Angular + Spring Boot microservice** setup
    

Do you want me to show that next?