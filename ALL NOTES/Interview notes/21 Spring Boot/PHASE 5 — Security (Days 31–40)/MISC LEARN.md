---
notion_page_id: 3f5db6aa-17a8-8194-9e9a-f2c10411d63f
---
Perfect 👊  
Now we stop random pieces and build a **clear learning path**.

Spring Security feels confusing because people learn it in fragments:

- JWT here
    
- Filters there
    
- SecurityContext somewhere
    
- Stateless config randomly
    

Instead, you need a **mental model first**.

---

# 🧠 FIRST: What Is Spring Security?

At its core:

> Spring Security is a filter-based security engine that runs before your controller.

It intercepts every HTTP request and decides:

- Who are you?
    
- Are you authenticated?
    
- Are you authorized?
    
- Should this request continue?
    

---

# 🔥 FULL SPRING SECURITY FILTER CHAIN DIAGRAM

This is what happens when a request hits your app:

```mermaid
flowchart TD

Client --> F1[Security Filter Chain]

F1 --> F2[UsernamePasswordAuthenticationFilter]
F2 --> F3[JWT Authentication Filter (Custom)]
F3 --> F4[SecurityContext Persistence Filter]
F4 --> F5[Authorization Filter]
F5 --> F6[ExceptionTranslationFilter]
F6 --> Controller

Controller --> Response
Response --> Client
```

Important:

👉 Your controller is reached **only if filters allow it**.

---

# 🧠 What Is a Filter Chain?

Think of it like airport security:

1. ID check
    
2. Luggage scan
    
3. Metal detector
    
4. Boarding gate validation
    

Each filter does one job.

---

# 🧠 Now Let’s Understand the Core Concept

Spring Security has 3 main concepts:

1. Authentication
    
2. SecurityContext
    
3. Authorization
    

If you understand these 3 → everything becomes clear.

---

# 🧩 1️⃣ Authentication

Authentication answers:

> Who are you?

In JWT-based systems:

- Client sends access token
    
- JWT filter validates it
    
- If valid → user is authenticated
    

---

# 🧩 2️⃣ SecurityContext (Very Important)

SecurityContext is:

> A container that holds the currently authenticated user.

It lives per request (ThreadLocal).

```mermaid
flowchart LR
  JWTFilter --> SecurityContext
  SecurityContext --> Authorization
```

If JWT is valid:

```java
SecurityContextHolder.getContext()
    .setAuthentication(authenticationObject);
```

Now the request is considered authenticated.

---

# 🧩 3️⃣ Authorization

Authorization answers:

> Are you allowed to access this resource?

Example:

```java
@PreAuthorize("hasRole('ADMIN')")
```

Spring checks:

- Does SecurityContext contain role ADMIN?
    

If yes → continue  
If no → 403 Forbidden

---

# 🔥 How JWT Filter Integrates With SecurityContext

Let’s walk step-by-step.

---

## Step 1 — Request Comes With Token

```http
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

---

## Step 2 — JWT Filter Extracts Token

Your custom filter:

```java
public class JwtAuthenticationFilter extends OncePerRequestFilter
```

Inside:

```java
String token = resolveToken(request);
```

---

## Step 3 — Validate Token

```java
if (jwtProvider.validate(token)) {
    String userId = jwtProvider.getUserId(token);
}
```

---

## Step 4 — Create Authentication Object

```java
UsernamePasswordAuthenticationToken auth =
    new UsernamePasswordAuthenticationToken(
        userId,
        null,
        authorities
    );
```

---

## Step 5 — Set SecurityContext

```java
SecurityContextHolder.getContext()
    .setAuthentication(auth);
```

Now the request is authenticated.

---

# 🔥 Full JWT Flow Diagram

```mermaid
sequenceDiagram
    participant Client
    participant JwtFilter
    participant SecurityContext
    participant Controller

    Client->>JwtFilter: Request + Bearer Token
    JwtFilter->>JwtFilter: Validate Token
    JwtFilter->>SecurityContext: Set Authentication
    JwtFilter->>Controller: Continue Filter Chain
    Controller->>Client: 200 OK
```

---

# ⚡ Stateless Session Configuration

Default Spring Security uses:

- HTTP session
    
- JSESSIONID cookie
    
- Server-side session storage
    

JWT systems should disable that.

---

## Stateless Configuration

```java
http
  .csrf().disable()
  .sessionManagement()
  .sessionCreationPolicy(SessionCreationPolicy.STATELESS);
```

What this means:

- Do not create HTTP session
    
- Do not store authentication server-side
    
- Every request must authenticate itself
    

---

# 🔥 Stateless vs Stateful

|Stateful|Stateless|
|---|---|
|Uses session|Uses JWT|
|Server stores session|Client stores token|
|Needs session DB|No session storage|
|Harder to scale|Easy horizontal scaling|

For microservices → ALWAYS stateless.

---

# 🧠 Now The Real Question

You asked:

> HOW SHOULD I UNDERSTAND SPRING SECURITY?  
> What after what should I study?

Perfect. Here is the structured path.

---

# 🏗 SPRING SECURITY LEARNING PATH (Step-by-Step)

---

## 🥇 Step 1 — Understand Filters

Study:

- What is a Servlet Filter?
    
- How FilterChain works?
    
- What is OncePerRequestFilter?
    

Without this → nothing makes sense.

---

## 🥈 Step 2 — Understand Authentication Object

Study:

- Authentication interface
    
- UsernamePasswordAuthenticationToken
    
- GrantedAuthority
    
- Principal
    

Understand:

```java
SecurityContextHolder.getContext().getAuthentication()
```

This is central.

---

## 🥉 Step 3 — Understand SecurityContext

Study:

- ThreadLocal
    
- How SecurityContextHolder works
    
- How it is cleared per request
    

This is the brain.

---

## 🏅 Step 4 — Default Spring Security Login Flow

Before JWT, understand:

- Form login
    
- Basic authentication
    
- AuthenticationManager
    
- UserDetailsService
    

Learn traditional authentication first.

---

## 🏅 Step 5 — Stateless Configuration

Learn:

- SessionCreationPolicy
    
- CSRF disabling
    
- Why CSRF not needed in JWT APIs
    

---

## 🏅 Step 6 — Custom JWT Filter

Learn:

- Where to add filter in chain
    
- Before which filter?
    
- How to extract token
    
- How to set SecurityContext
    

---

## 🏅 Step 7 — Method-Level Security

Study:

```java
@PreAuthorize
@Secured
```

Understand role-based access.

---

# 🧠 Final Mental Model

Spring Security =

```mermaid
flowchart TD
    Request --> FilterChain
    FilterChain --> Authentication
    Authentication --> SecurityContext
    SecurityContext --> Authorization
    Authorization --> Controller
```

Everything revolves around:

👉 SecurityContext

---

# 🚀 How We Should Proceed

We will go in this exact order:

1. Filters concept (deep dive)
    
2. Authentication object anatomy
    
3. SecurityContext internals
    
4. Default Spring Security flow
    
5. Stateless configuration
    
6. JWT filter implementation
    
7. Full production-grade configuration
    

Step-by-step.

No jumping.

---

# 🎯 Tell Me

Do you want to start with:

👉 **Step 1 — Filters deep dive (foundation)**

Or

👉 Jump to **SecurityContext internals**

Choose one and we go deep properly.