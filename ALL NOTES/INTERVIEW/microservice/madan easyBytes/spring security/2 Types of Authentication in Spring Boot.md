---
notion_page_id: 3f5db6aa-17a8-815c-965b-eb516a7af689
---
Great question, Nanna 👍 Let’s break this down clearly.

---

## 🔑 Types of Authentication in Spring Boot (via Spring Security)

Spring Security supports **multiple types of authentication** out of the box. The most common are:

1. **In-Memory Authentication**
    
    - Users and passwords are stored in memory (hardcoded).
        
    - Good for demos, testing, and POCs.
        
2. **JDBC Authentication**
    
    - Users and roles stored in a relational DB (`users`, `authorities` tables).
        
    - Passwords hashed with bcrypt/argon2.
        
3. **LDAP Authentication**
    
    - Uses LDAP/Active Directory servers.
        
    - Common in enterprises.
        
4. **Form-Based Authentication**
    
    - Standard login form (Spring generates one by default if you don’t provide your own).
        
5. **HTTP Basic Authentication**
    
    - Username/password sent with every request in HTTP headers (`Authorization: Basic ...`).
        
    - Good for APIs and quick setups, but less secure unless over HTTPS.
        
6. **JWT (JSON Web Token) Authentication** _(custom implementation)_
    
    - Not provided as “default” in Spring Boot, but widely implemented in microservices.
        
    - Stateless → No session stored on server.
        
7. **OAuth2 / OpenID Connect Authentication**
    
    - Delegates authentication to external providers (Google, Facebook, GitHub, Okta, Keycloak).
        
    - Useful in microservices or SSO setups.
        
8. **Custom AuthenticationProvider**
    
    - You can implement your own logic (e.g., authenticate against a third-party API).
        

---

## ⚡ By Default (when you add `spring-boot-starter-security`)

- Spring Boot **enables authentication automatically**.
    
- Default is:
    
    - **Form-based login page** (auto-generated).
        
    - One in-memory user:
        
        - Username: `user`
            
        - Password: auto-generated and printed in logs.
            
- All endpoints are **secured** by default (you must log in).
    

---

✅ **Summary in 1 line:**  
Spring Boot provides **in-memory, JDBC, LDAP, Basic Auth, Form Login, JWT (custom), OAuth2, and custom providers**.  
By default → it gives you **form login with one auto-generated in-memory user**.

---

👉 Do you want me to make a **table comparing all these authentication types** (pros, cons, when to use) so it’s easier to remember?