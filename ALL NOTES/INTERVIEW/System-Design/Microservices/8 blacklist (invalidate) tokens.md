---
notion_page_id: 3f5db6aa-17a8-8131-8017-c04bfc91fd0d
---
Perfect 👌 — this is a very **common and practical JWT problem**. JWTs by design are **stateless**, which makes “blacklisting” tricky because the server doesn’t store them.  
Let’s go step-by-step on **how you can blacklist (invalidate) tokens** and what options exist 👇

---

## 🔍 Problem

JWTs are **self-contained** — all authentication info (user, roles, expiry, etc.) is inside the token.  
So once a token is issued, it’s **valid until it expires**, unless you have **a custom mechanism** to invalidate it early.

Example case:

- User logs out before token expiry.
    
- User’s account is compromised.
    
- You want to force logout from all devices.
    

---

## ✅ Solutions for Blacklisting JWTs

### **1️⃣ In-memory or Database Blacklist**

Store invalidated tokens (or their IDs) somewhere so that you can reject them manually.

#### Example

When user logs out:

```java
blacklistService.addToBlacklist(token);
```

When validating token:

```java
if (blacklistService.isBlacklisted(token)) {
    throw new InvalidTokenException("Token is blacklisted");
}
```

#### Storage options

|Storage|Description|Suitable for|
|---|---|---|
|In-memory (e.g., `ConcurrentHashMap`)|Fast, but lost on server restart|Single server|
|Redis|Distributed, fast|Multi-server setup|
|Database (MySQL, PostgreSQL)|Persistent, slower|Smaller-scale apps|

💡 Tip: Instead of storing the whole token, store its **JTI** (JWT ID claim) or hash.

---

### **2️⃣ Use JWT “jti” (JWT ID) Claim**

When issuing a token, include a unique identifier:

```java
String token = Jwts.builder()
    .setSubject(username)
    .setId(UUID.randomUUID().toString())  // JTI
    .setIssuedAt(new Date())
    .setExpiration(new Date(System.currentTimeMillis() + EXPIRATION))
    .signWith(secretKey)
    .compact();
```

Then store that `jti` in Redis or DB when blacklisted:

```java
redisTemplate.opsForValue().set("blacklist:" + jti, true, Duration.ofMinutes(15));
```

While validating:

```java
String jti = extractClaim(token, Claims::getId);
if (redisTemplate.hasKey("blacklist:" + jti)) {
    throw new InvalidTokenException("Token blacklisted");
}
```

---

### **3️⃣ Short Token Lifetime + Refresh Tokens**

Instead of long-lived access tokens:

- Use **short-lived (5–15 min)** access tokens.
    
- Use **refresh tokens** (stored securely) to get new ones.
    

Then if you blacklist a refresh token, the user can’t get new tokens even if the old one is valid for a few minutes.

✅ Reduces need for large blacklists  
✅ Better scalability

---

### **4️⃣ Version-based Token Invalidation**

Each user has a field like `tokenVersion` in the DB.  
When you issue a token:

```java
.setClaim("version", user.getTokenVersion())
```

When validating:

```java
if (tokenVersionFromDB != tokenVersionFromToken) {
    throw new InvalidTokenException("Token outdated");
}
```

If you want to invalidate all tokens (e.g., password reset):

```java
user.setTokenVersion(user.getTokenVersion() + 1);
```

✅ Scalable, no need to store blacklist  
❌ Invalidates _all_ tokens for a user, not specific ones

---

### ✅ Best Real-world Setup

For large or distributed systems:

- Use **Redis blacklist** (with token expiry = JWT expiry)
    
- Add **short token lifespan (15 min)** + refresh token
    
- Optional: version-based invalidation for user-wide logout
    

---

If you tell me your setup (e.g., **Spring Boot + Redis** or **single instance app with DB**),  
I can show you **the exact implementation code** for blacklisting tokens.

Would you like me to do that?