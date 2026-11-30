---
notion_page_id: 3f5db6aa-17a8-8120-9313-c58035c708a1
---
If your goal is to **master RBAC (Role-Based Access Control)** in a real Spring Boot project and be able to answer interview questions confidently, I would learn it in this order.

# Phase 1: Security Fundamentals

Before RBAC, understand Spring Security basics.

## 1. Authentication vs Authorization

Learn:

- Authentication = Who are you?
    
- Authorization = What can you do?
    

Example:

```text
Username: naba
Password: ****
```

Authentication success.

Then:

```text
Can naba delete customer?
```

Authorization check.

---

## 2. Spring Security Architecture

Topics:

- SecurityFilterChain
    
- Filters
    
- UsernamePasswordAuthenticationFilter
    
- AuthenticationManager
    
- AuthenticationProvider
    
- UserDetailsService
    
- UserDetails
    
- GrantedAuthority
    
- SecurityContextHolder
    

Understand flow:

```mermaid
flowchart LR

A[Login Request]
--> B[AuthenticationManager]
--> C[AuthenticationProvider]
--> D[UserDetailsService]
--> E[Database]

E --> D
D --> C
C --> F[Authentication Object]
F --> G[SecurityContext]
```

---

# Phase 2: JWT Security

## 3. JWT Fundamentals

Topics:

- Stateless Authentication
    
- Access Token
    
- Refresh Token
    
- Claims
    
- Expiration
    

Build:

```text
POST /login
```

Returns:

```json
{
  "token":"jwt-token"
}
```

---

## 4. JWT Implementation

Create:

```text
JwtService
JwtFilter
JwtAuthenticationEntryPoint
SecurityConfig
```

Learn:

```java
OncePerRequestFilter
```

and

```java
SecurityContextHolder
```

---

# Phase 3: Basic RBAC

## 5. User-Role Model

Tables:

```text
users
```

|id|username|
|---|---|

```text
roles
```

|id|name|
|---|---|

```text
user_roles
```

| user_id | role_id |

---

Entities:

```java
User
Role
```

Relationship:

```java
@ManyToMany
```

---

## 6. Role Based Access

Roles:

```text
ADMIN
MANAGER
USER
```

Example:

```java
.hasRole("ADMIN")
```

Endpoints:

```java
/admin/**
```

```java
/user/**
```

```java
/manager/**
```

Learn:

```java
@PreAuthorize
```

```java
@Secured
```

```java
@RolesAllowed
```

---

# Phase 4: Permission-Based RBAC

Most companies stop at roles.

Enterprise systems use permissions.

## 7. Role → Permission Design

Example:

```text
ROLE_ADMIN
ROLE_MANAGER
ROLE_USER
```

Permissions:

```text
USER_READ
USER_WRITE
USER_DELETE

CUSTOMER_READ
CUSTOMER_WRITE
CUSTOMER_DELETE

ACCOUNT_READ
ACCOUNT_WRITE
```

---

Database

```text
permissions
```

| id | name |

```text
role_permissions
```

| role_id | permission_id |

---

Relationship

```text
User
  ↓
Role
  ↓
Permission
```

Example:

```text
ADMIN
 ├── USER_READ
 ├── USER_WRITE
 ├── USER_DELETE
```

---

## 8. GrantedAuthority Mapping

Convert roles and permissions into authorities.

Example:

```java
@Override
public Collection<? extends GrantedAuthority> getAuthorities()
```

Return:

```java
ROLE_ADMIN
USER_READ
USER_WRITE
CUSTOMER_READ
```

Understand this deeply.

This is the heart of RBAC.

---

# Phase 5: Method Level Security

## 9. Enable Method Security

```java
@EnableMethodSecurity
```

Learn:

```java
@PreAuthorize
```

Examples:

```java
@PreAuthorize("hasRole('ADMIN')")
```

```java
@PreAuthorize("hasAuthority('USER_DELETE')")
```

```java
@PreAuthorize("hasAnyRole('ADMIN','MANAGER')")
```

---

## 10. Custom Security Expressions

Example:

```java
@PreAuthorize("@securityService.canAccess(#userId)")
```

Create:

```java
SecurityService
```

for dynamic checks.

---

# Phase 6: Enterprise RBAC

## 11. Dynamic Permissions

Admin creates roles dynamically.

Example:

```text
Role:
    Branch Manager

Permissions:
    ACCOUNT_READ
    ACCOUNT_UPDATE
```

No code change needed.

Everything stored in DB.

---

## 12. Multi-Tenant RBAC

Example:

```text
Company A
  ADMIN

Company B
  ADMIN
```

Same role name.

Different permissions.

Learn:

```text
Tenant Based Security
```

---

## 13. Resource Ownership

Example:

```java
GET /customer/10
```

User should only access:

```text
customer.ownerId == loggedInUser
```

Learn:

```java
@PostAuthorize
```

```java
PermissionEvaluator
```

---

# Phase 7: Audit & Security

## 14. Security Auditing

Store:

```text
who
what
when
```

Example:

```text
User ADMIN deleted Customer 101
```

Table:

```text
audit_log
```

---

## 15. Login Tracking

Store:

```text
login time
logout time
ip address
device
```

---

# Phase 8: Advanced Spring Security

## 16. ACL (Access Control List)

Difference:

### RBAC

```text
ADMIN
 -> delete customer
```

### ACL

```text
User A
 -> delete Customer 101

User B
 -> cannot delete Customer 101
```

Object-level permissions.

---

## 17. OAuth2 + RBAC

Learn:

- OAuth2
    
- OpenID Connect
    
- Keycloak
    

Role extraction:

```java
realm_access.roles
```

from JWT.

---

# Final Project (Must Build)

Build:

## Banking User Management System

Modules:

```text
User Management
Role Management
Permission Management
Authentication
Authorization
Audit
```

Tables:

```text
users
roles
permissions
user_roles
role_permissions
audit_logs
```

Features:

### Admin

```text
Create User
Assign Role
Assign Permission
Delete User
```

### Manager

```text
View Users
Update Users
```

### User

```text
View Profile
Update Own Profile
```

Security:

```java
@PreAuthorize("hasAuthority('USER_CREATE')")
@PreAuthorize("hasAuthority('USER_UPDATE')")
@PreAuthorize("hasAuthority('USER_DELETE')")
```

---

# Interview Topics Checklist

Master these 100%:

- Authentication vs Authorization
    
- UserDetailsService
    
- UserDetails
    
- GrantedAuthority
    
- AuthenticationManager
    
- AuthenticationProvider
    
- SecurityContextHolder
    
- JWT
    
- SecurityFilterChain
    
- OncePerRequestFilter
    
- Roles vs Permissions
    
- hasRole vs hasAuthority
    
- @PreAuthorize
    
- @Secured
    
- @RolesAllowed
    
- Method Security
    
- Dynamic RBAC
    
- ACL
    
- OAuth2 + Keycloak Integration
    

If you finish all of the above and build the banking project, you'll be operating at a strong mid-to-senior Spring Security level rather than just knowing basic JWT authentication.