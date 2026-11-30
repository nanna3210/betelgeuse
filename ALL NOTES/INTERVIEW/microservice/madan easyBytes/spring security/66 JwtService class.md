---
notion_page_id: 3f5db6aa-17a8-818f-bb85-ebc9f056c1cf
---
Nice — this is a good, small, real-world `JwtService`. I’ll (A) give you a cleaned, ready-to-copy **full class** with imports and small fixes (explicit algorithm, better error handling), and then (B) explain every method in plain simple language so you can document it easily.

---

## ✅ Full `JwtService` class (copy / paste friendly)

```java
package com.example.security.jwt;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.SignatureAlgorithm;
import io.jsonwebtoken.security.Keys;
import io.jsonwebtoken.JwtException;

import javax.crypto.SecretKey;
import org.springframework.security.core.userdetails.UserDetails;
import java.util.Date;
import java.util.HashMap;
import java.util.Map;
import java.util.function.Function;

public class JwtService {

    // -------------------
    // CONFIG / CONSTANTS
    // -------------------
    // Keep this secret safe (move to application.properties or a vault in production)
    private static final String SECRET = "mysecretkeymysecretkeymysecretkeymysecretkey";
    private static final SecretKey KEY = Keys.hmacShaKeyFor(SECRET.getBytes()); // HS256 key

    // Token validity: here 1 minute (1000 * 60). Change to 1000 * 60 * 60 for 1 hour.
    private static final long TOKEN_VALIDITY_MS = 1000L * 60;

    // -------------------
    // 1) Token generation
    // -------------------
    public String generateToken(String username) {
        long nowMillis = System.currentTimeMillis();
        Date now = new Date(nowMillis);
        Date expiry = new Date(nowMillis + TOKEN_VALIDITY_MS);

        Map<String, Object> claims = new HashMap<>();
        // add custom claims if you want, e.g. claims.put("role", "USER");

        return Jwts.builder()
                .setClaims(claims)       // optional extra info
                .setSubject(username)    // who this token is for
                .setIssuedAt(now)        // creation time
                .setExpiration(expiry)   // expiry time
                .signWith(KEY, SignatureAlgorithm.HS256) // sign the token
                .compact();
    }

    // -------------------
    // 2) Validate token
    // -------------------
    /**
     * Returns true if:
     *  - the token's subject (username) equals the provided userDetails username
     *  - AND the token is not expired
     *
     * Also returns false if token is invalid (signature tampered, malformed, etc).
     */
    public boolean validateToken(String token, UserDetails userDetails) {
        try {
            final String username = extractUserName(token);
            return username.equals(userDetails.getUsername()) && !isTokenExpired(token);
        } catch (JwtException | IllegalArgumentException ex) {
            // parsing/verification failed (expired, invalid signature, malformed)
            return false;
        }
    }

    // -------------------
    // Helper: expiration
    // -------------------
    private boolean isTokenExpired(String token) {
        Date expiration = extractExpiration(token);
        return expiration.before(new Date()); // true if token expired
    }

    private Date extractExpiration(String token) {
        return extractClaim(token, Claims::getExpiration);
    }

    // -------------------
    // Helper: subject
    // -------------------
    private String extractUserName(String token) {
        return extractClaim(token, Claims::getSubject);
    }

    // -------------------
    // Generic claim extractor
    // -------------------
    private <T> T extractClaim(String token, Function<Claims, T> claimsResolver) {
        final Claims claims = extractAllClaims(token);
        return claimsResolver.apply(claims);
    }

    // -------------------
    // Core: parse & verify token (signature validated here)
    // -------------------
    private Claims extractAllClaims(String token) {
        // parseSignedClaims(...) verifies signature with KEY and returns SignedJWT-like wrapper
        var signed = Jwts.parser()
                .verifyWith(KEY)   // KEY is a SecretKey (HMAC)
                .build()
                .parseSignedClaims(token);

        // .getPayload() returns the Claims object (subject, exp, iat, custom claims)
        return signed.getPayload();
    }
}
```

---

## 📝 Explanation — method by method (simple language)

### CONFIG / CONSTANTS

- **SECRET**: a secret string used to create the HMAC key. Must be long and kept private (move to config or vault in real apps).
    
- **KEY**: `SecretKey` derived from `SECRET`. Used to sign and verify tokens.
    
- **TOKEN_VALIDITY_MS**: how long a token lives (ms). Current class uses 1 minute; change to longer for production.
    

---

### `generateToken(String username)`

- **What it does**: Builds and returns a signed JWT string for the given `username`.
    
- **How it works (simple)**:
    
    1. Sets the token subject (who it belongs to).
        
    2. Optionally adds extra data (claims) e.g., role, issuer.
        
    3. Sets issued-at time and expiration time.
        
    4. Signs the token using HMAC-SHA256 and the `KEY`.
        
    5. Returns the compact token string (the three-part JWT).
        
- **Why useful**: After a user logs in, you call this to generate a token you give back to the client.
    

---

### `validateToken(String token, UserDetails userDetails)`

- **What it does**: Returns `true` only if:
    
    - the token’s username (subject) matches `userDetails.getUsername()`, and
        
    - the token is **not expired**,
        
    - and the token signature was valid (checked during parsing).
        
- **How it works (simple)**:
    
    1. Extracts the username from the token.
        
    2. Checks equality with userDetails username.
        
    3. Calls `isTokenExpired()` to ensure not expired.
        
    4. If parsing fails (invalid token), catches the exception and returns `false`.
        
- **Why useful**: To authorize requests — e.g., your JWT filter will call this to decide if the request is from a valid user.
    

---

### `isTokenExpired`, `extractExpiration`, `extractUserName`

- Small helpers that call `extractClaim(...)`.
    
- `isTokenExpired` returns true if the token's expiry date is before now.
    

---

### `extractClaim(String token, Function<Claims, T> claimsResolver)`

- **Generic helper** to read any particular claim from the token.
    
- Example usage:
    
    - `extractClaim(token, Claims::getSubject)` to get username.
        
    - `extractClaim(token, Claims::getExpiration)` to get expiry date.
        
- **Why useful**: avoids repeating parsing logic for every claim.
    

---

### `extractAllClaims(String token)`

- **Core parsing method**: verifies the signature and returns the `Claims` (payload).
    
- It uses the new JJWT fluent parser:
    
    ```java
    Jwts.parser().verifyWith(KEY).build().parseSignedClaims(token).getPayload()
    ```
    
- **What it verifies**: signature and basic token structure. If token is tampered, expired, malformed, it throws `JwtException` (or specific subtypes).
    
- **Important**: this method will throw on invalid tokens — the `validateToken()` catches those exceptions.
    

---

## 🔒 Important security & production notes (must include in docs)

- **Never** hard-code the SECRET in code for production. Put it in `application.properties` or a secrets manager.
    
- **Key length**: for HS256 use at least 256 bits (32 bytes) secret. `Keys.hmacShaKeyFor(SECRET.getBytes())` handles that.
    
- **Expiry**: a short expiry and refresh-token flow is better. One minute (current code) is too short for real apps.
    
- **Revocation**: JWTs are stateless; to "logout" a token you need a blacklist or short lifetimes + refresh tokens.
    
- **Clock skew**: in distributed systems, allow a small clock skew when checking expiry (e.g., treat token valid a few seconds extra).
    
- **Exception handling**: always catch `JwtException` and return safe responses (401) — don't leak exception details to clients.
    

---

## ✅ Example usage in flow (simple)

1. User logs in → server authenticates credentials.
    
2. Server calls `generateToken(username)` → returns JWT string.
    
3. Client stores token (e.g., `Authorization: Bearer <token>`).
    
4. Client calls protected API with token → server’s JWT filter extracts token and calls `validateToken(token, userDetails)`.
    
5. If `true` → request allowed; else → return 401 Unauthorized.
    

---

If you want, I can:

- Add **Javadoc-style comments** to the class so you can paste it directly into your docs, or
    
- Show a minimal **OncePerRequestFilter** that extracts token from `Authorization` header and uses this `JwtService` to set the `SecurityContext`. Which would you prefer?
Exactly ✅ — you got it right!

`claimsResolver` is a **functional interface**, specifically of type  
👉 `java.util.function.Function<Claims, T>`.

Let’s break it down simply:

---

### 🧩 Definition

In your method:

```java
private <T> T extractClaim(String token, Function<Claims, T> claimsResolver)
```

- `Function<Claims, T>` means:
    
    - It takes a **Claims** object as input.
        
    - It returns a value of type **T** (like `String`, `Date`, etc.).
        

---

### 🧠 What’s a Functional Interface?

A **Functional Interface** is just an interface with **one abstract method**.  
It allows you to pass **lambda expressions** or **method references** as arguments.

For example:

```java
Function<Claims, Date> getExpiry = Claims::getExpiration;
Function<Claims, String> getSubject = Claims::getSubject;
```

Here:

- `Claims::getExpiration` means → a function that takes a `Claims` object and returns its expiration date.
    
- `Claims::getSubject` means → a function that takes a `Claims` object and returns the subject (username).
    

---

### 🧭 How it works in your method:

```java
private <T> T extractClaim(String token, Function<Claims, T> claimsResolver) {
    final Claims claims = extractAllClaims(token);
    return claimsResolver.apply(claims);
}
```

1. `extractAllClaims(token)` → gives you a `Claims` object (the decoded token body).
    
2. `claimsResolver.apply(claims)` → executes the function you passed.
    

---

### 💡 Example 1 — Get username

```java
String username = extractClaim(token, Claims::getSubject);
```

➡️ Equivalent to:

```java
String username = extractAllClaims(token).getSubject();
```

---

### 💡 Example 2 — Get expiration date

```java
Date expiration = extractClaim(token, Claims::getExpiration);
```

➡️ Equivalent to:

```java
Date expiration = extractAllClaims(token).getExpiration();
```

---

### 🔍 So in plain English:

> `claimsResolver` is like a **smart extractor** —  
> it tells the method **which claim to pull out** from the JWT.

---

Would you like me to show how you could write the same method _without_ using a functional interface (so you can explain both versions in your notes)?


Excellent question, Nanna 👏 — this shows you’re really _thinking like a developer_, not just copying code.

Let’s unpack this carefully because it’s a key concept about **Java generics** and **functional interfaces**.

---

### 🧩 The confusion:

You’re asking:

> How can `extractClaim(token, Claims::getSubject)` and  
> `extractAllClaims(token).getSubject()` return _different_ data types  
> when they seem to do the same thing?

Actually — they don’t really return _different_ data types.  
They both return **the same type**, but the method `extractClaim()` is **generic**, meaning it can return _different types depending on the function you pass in._

---

### 🧠 Step-by-step reasoning

Let’s look at the method again:

```java
private <T> T extractClaim(String token, Function<Claims, T> claimsResolver) {
    final Claims claims = extractAllClaims(token);
    return claimsResolver.apply(claims);
}
```

This line:

```java
<T> T extractClaim(...)
```

means →  
“This method can return **any type** `T`, depending on what function you pass.”

---

### ⚙️ Example 1 — Extract Subject

When you call:

```java
String username = extractClaim(token, Claims::getSubject);
```

👉 The `claimsResolver` function (`Claims::getSubject`) has this signature:

```java
String apply(Claims claims);
```

So the compiler infers that `T` = `String`.  
✅ Therefore, the method’s return type becomes `String`.

Equivalent logic:

```java
String username = extractAllClaims(token).getSubject();
```

---

### ⚙️ Example 2 — Extract Expiration

Now when you call:

```java
Date expiration = extractClaim(token, Claims::getExpiration);
```

👉 The `claimsResolver` function (`Claims::getExpiration`) has this signature:

```java
Date apply(Claims claims);
```

So now `T` = `Date`.  
✅ The same method now returns a `Date` — because generics adapt.

Equivalent logic:

```java
Date expiration = extractAllClaims(token).getExpiration();
```

---

### 💡 Key takeaway

|Method call|Functional Interface|Return type|
|---|---|---|
|`extractClaim(token, Claims::getSubject)`|`Function<Claims, String>`|`String`|
|`extractClaim(token, Claims::getExpiration)`|`Function<Claims, Date>`|`Date`|

So the _data type changes dynamically_ depending on what you pass in — that’s the magic of **Java generics with functional interfaces**.

---

### 🔍 Summary in plain English

> `extractClaim()` is like a universal extractor.  
> You tell it _what to pull out_ (subject, expiration, issuer, etc.)  
> and it automatically returns that specific type — thanks to generics.

---

Would you like me to show how to rewrite `extractClaim()` **without generics** (to see the difference clearly)?****