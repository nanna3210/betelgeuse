---
notion_page_id: 3f5db6aa-17a8-814d-be62-d977b9538374
---
Perfect. We'll build RBAC the same way it's implemented in real enterprise applications.

# Chapter 1: Authentication vs Authorization

This is the foundation of everything in Spring Security.

---

# What is Authentication?

Authentication answers:

```text
Who are you?
```

Example:

You go to internet banking.

```text
Username : naba
Password : ********
```

System verifies credentials.

If valid:

```text
Authentication Successful
```

Now the application knows:

```text
Current User = naba
```

This is Authentication.

---

## Real Life Example

Imagine an office building.

Security guard asks:

```text
Show your ID card.
```

You show it.

Guard verifies.

```text
Yes, you are Naba.
```

This is Authentication.

---

# What is Authorization?

Authorization answers:

```text
What are you allowed to do?
```

After login:

```text
Can Naba view account?
```

YES

```text
Can Naba delete all customers?
```

NO

These checks are Authorization.

---

## Real Life Example

After entering office:

```text
Can you enter CEO cabin?
Can you enter Server Room?
Can you enter Cafeteria?
```

These permissions are Authorization.

---

# Authentication Happens First

Always:

```mermaid
flowchart LR

A[User Login]
--> B[Authentication]

B --> C[Identity Verified]

C --> D[Authorization]

D --> E[Access Granted]
```

You cannot authorize someone whose identity is unknown.

---

# Spring Security Flow

When a request comes:

```http
POST /login
```

Spring performs:

```mermaid
flowchart LR

A[Username Password]
--> B[AuthenticationManager]

B --> C[AuthenticationProvider]

C --> D[UserDetailsService]

D --> E[Database]

E --> D

D --> C

C --> F[Authenticated User]
```

---

# Example

Database:

```text
users
```

|id|username|password|
|---|---|---|
|1|naba|123|

---

User sends:

```json
{
  "username":"naba",
  "password":"123"
}
```

Spring checks DB.

If match:

```java
Authentication authentication
```

created.

---

# What is Authentication Object?

Very important.

Spring stores logged-in user details in:

```java
Authentication
```

Example:

```java
Authentication auth =
SecurityContextHolder
.getContext()
.getAuthentication();
```

Contains:

```text
Username
Password
Authorities
Authenticated Flag
```

Example:

```text
Username = naba

Authorities =
ROLE_ADMIN
USER_READ
USER_WRITE
```

---

# What is Principal?

Principal means:

```text
Current Logged In User
```

Example:

```java
auth.getPrincipal()
```

returns:

```java
UserDetails
```

---

# Authentication vs Authorization Table

|Authentication|Authorization|
|---|---|
|Who are you?|What can you do?|
|Login|Access Control|
|Username Password|Roles Permissions|
|Happens First|Happens After|
|User Identity|User Access|

---

# Small Banking Example

User:

```text
Naba
```

Role:

```text
CUSTOMER
```

Permissions:

```text
ACCOUNT_VIEW
ACCOUNT_TRANSFER
```

Flow:

```text
Step 1
Login
```

Authentication Success

```text
Step 2
GET /account
```

Authorization checks:

```text
ACCOUNT_VIEW ?
```

YES

Access granted.

---

```text
Step 3
DELETE /customer/100
```

Authorization checks:

```text
CUSTOMER_DELETE ?
```

NO

Return:

```http
403 Forbidden
```

---

# Important Interview Question

### Is JWT Authentication or Authorization?

Answer:

```text
JWT itself is used for Authentication.

The roles and permissions inside JWT are used for Authorization.
```

Example JWT:

```json
{
   "sub":"naba",
   "roles":["ADMIN"],
   "permissions":[
      "USER_READ",
      "USER_WRITE"
   ]
}
```

User identity:

```text
Authentication
```

Roles & permissions:

```text
Authorization
```

---

# Next Chapter

We'll learn the **Spring Security Architecture** in depth:

- SecurityFilterChain
    
- Filter Chain
    
- AuthenticationManager
    
- AuthenticationProvider
    
- UserDetailsService
    
- UserDetails
    
- SecurityContextHolder
    
- GrantedAuthority
    

This is the chapter where most developers get confused, and once you understand it, RBAC becomes much easier.