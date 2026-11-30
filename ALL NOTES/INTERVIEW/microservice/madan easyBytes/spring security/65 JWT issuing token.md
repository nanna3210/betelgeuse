---
notion_page_id: 3f5db6aa-17a8-8129-83e7-ed4dd8018aca
---
Absolutely 👍 — let’s make this **super clear and beginner-friendly** so you can explain and document it easily.

We’ll focus on **two methods**:

1. `generateToken(String username)`
    
2. `extractAllClaims(String token)`
    

Both are part of your **JWT utility class**, which handles creating and reading JSON Web Tokens.

---

## 💡 1️⃣ What is `generateToken()`?

### 🔹 Purpose:

It **creates** a JWT for a user after successful login.

### 🔹 Simple Explanation:

Think of this as **"issuing an ID card"** for a user — it has:

- The **user’s name** (subject),
    
- Some **extra info** (claims),
    
- A **time limit** (expiry),
    
- And a **digital signature** (to prove it’s genuine).
    

---

### ✅ Code:

```java
public static String generateToken(String username) {
    long now = System.currentTimeMillis(); // current time

    return Jwts.builder()
            // extra information you want to include
            .claims(Map.of(
                    "role", "USER",
                    "issuer", "BookingService"
            ))
            // who this token is for
            .subject(username)
            // when it was created
            .issuedAt(new Date(now))
            // when it will expire (1 hour later)
            .expiration(new Date(now + 1000 * 60 * 60))
            // sign the token with a secret key and algorithm
            .signWith(KEY, SignatureAlgorithm.HS256)
            // convert everything into a compact JWT string
            .compact();
}
```

---

### 🧠 Explanation of each part:

|Part|Meaning|
|---|---|
|`claims(Map.of(...))`|Extra info about user (like role, issuer)|
|`subject(username)`|The user’s name or ID|
|`issuedAt()`|When the token was created|
|`expiration()`|When the token will expire|
|`signWith(KEY, HS256)`|Signs the token with a secret key using the HS256 algorithm|
|`compact()`|Converts everything to a single token string|

---

### 🔸 Example Output:

```
eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

This is the **JWT string** — what the client stores and sends in headers.

---

## 💡 2️⃣ What is `extractAllClaims()`?

### 🔹 Purpose:

It **reads and verifies** the token — checking it’s valid and extracting all the data (claims) inside.

### 🔹 Simple Explanation:

Imagine the token as a **sealed envelope**.  
`extractAllClaims()` **opens it**, checks the **signature**, and reads the **message inside**.

---

### ✅ Code:

```java
public static Claims extractAllClaims(String token) {
    return Jwts.parser()
            // verify the token using the same secret key used to sign it
            .verifyWith(KEY)
            .build()
            // parse and validate the token
            .parseSignedClaims(token)
            // extract the data (claims)
            .getPayload();
}
```

---

### 🧠 Explanation of each part:

|Part|Meaning|
|---|---|
|`Jwts.parser()`|Starts the process of reading a token|
|`verifyWith(KEY)`|Tells the parser which key to use to verify the signature|
|`build()`|Builds the parser|
|`parseSignedClaims(token)`|Parses and validates the token|
|`getPayload()`|Returns the claims (the data inside the token)|

---

### 🔸 Example Output:

If the token was created with:

```json
{
  "sub": "nanna",
  "role": "USER",
  "issuer": "BookingService",
  "iat": 1697228400,
  "exp": 1697232000
}
```

Then calling:

```java
Claims claims = extractAllClaims(token);
System.out.println(claims.getSubject()); // nanna
System.out.println(claims.get("role"));  // USER
```

---

## 🔐 Summary Table

|Method|Purpose|What it Returns|
|---|---|---|
|`generateToken(username)`|Creates a signed JWT with user info|String (JWT token)|
|`extractAllClaims(token)`|Validates and reads the JWT|`Claims` object (map of data inside)|

---

## ✅ Complete Example Class

```java
import io.jsonwebtoken.*;
import io.jsonwebtoken.security.Keys;
import javax.crypto.SecretKey;
import java.util.*;

public class JwtUtil {

    private static final String SECRET = "mysecretkeymysecretkeymysecretkeymysecretkey";
    private static final SecretKey KEY = Keys.hmacShaKeyFor(SECRET.getBytes());

    // 1️⃣ Generate a token
    public static String generateToken(String username) {
        long now = System.currentTimeMillis();
        return Jwts.builder()
                .claims(Map.of("role", "USER", "issuer", "BookingService"))
                .subject(username)
                .issuedAt(new Date(now))
                .expiration(new Date(now + 1000 * 60 * 60))
                .signWith(KEY, SignatureAlgorithm.HS256)
                .compact();
    }

    // 2️⃣ Extract claims from token
    public static Claims extractAllClaims(String token) {
        return Jwts.parser()
                .verifyWith(KEY)
                .build()
                .parseSignedClaims(token)
                .getPayload();
    }
}
```

---

Would you like me to also add a **diagram** (or step-by-step flow) showing what happens when a token is **created → sent → verified** in your app (for your documentation)?