---
notion_page_id: 3f5db6aa-17a8-8100-b4ff-fcf22ddba91e
---
Great question. This table exists because of a fundamental security problem with JWTs.

---

## The Problem With JWTs Alone

A JWT is **self-contained and stateless**. Once you issue it, you have no control over it. The server doesn't remember it exists. If someone's refresh token gets stolen, you **cannot invalidate it** — it's valid until it expires, and refresh tokens typically live for 7–30 days. That's a massive window for an attacker.

So you need a way to **track, control, and revoke** refresh tokens server-side. That's exactly what this table does.

---

## Column by Column — What Each Field Does and Why

```sql
id VARCHAR(36) PRIMARY KEY
```

A UUID like `"a3f1c2d4-..."`. Just the unique identifier for each refresh token record. 36 chars = UUID with hyphens.

---

```sql
user_id VARCHAR(36) NOT NULL
CONSTRAINT fk_refresh_token_user FOREIGN KEY (user_id) REFERENCES auth_user (id)
```

Links this token to a specific user. The foreign key enforces integrity — you can never have a refresh token pointing to a user that doesn't exist. If the user is deleted, their tokens go too.

---

```sql
token VARCHAR(512) NOT NULL
CONSTRAINT uk_refresh_token_token UNIQUE (token)
```

The actual JWT refresh token string stored here. 512 chars because JWTs can get long. The `UNIQUE` constraint ensures no two rows ever have the same token — prevents duplication bugs and makes lookups unambiguous.

---

```sql
expiry_date TIMESTAMP NOT NULL
```

When this token expires. Even though the JWT itself encodes expiry inside it, you store it here too so you can query and clean up expired tokens with plain SQL without parsing JWTs:

```sql
DELETE FROM refresh_token WHERE expiry_date < NOW();
```

---

```sql
revoked BOOLEAN NOT NULL DEFAULT FALSE
```

This is the **most important column**. This is what gives you control. When a user logs out, or you suspect their token is stolen, you flip this to `TRUE`. Now even if someone presents a valid, unexpired JWT — your server checks this column and rejects it.

Without this column, logout is essentially fake — you can't actually invalidate a JWT.

---

## The Two Indexes — Why They Exist

```sql
CREATE INDEX idx_refresh_token_user_id ON refresh_token (user_id);
```

When a user logs out or you want to revoke **all sessions** for a user (e.g. "log out of all devices"), you do:

```sql
UPDATE refresh_token SET revoked = TRUE WHERE user_id = ?
```

Without the index, this scans the entire table. With it, instant lookup.

---

```sql
CREATE INDEX idx_refresh_token_revoked ON refresh_token (revoked);
```

For cleanup jobs that periodically delete old revoked or expired tokens:

```sql
DELETE FROM refresh_token WHERE revoked = TRUE OR expiry_date < NOW();
```

Without the index, full table scan every time. With it, fast.

---

## The Full Token Lifecycle This Table Enables

```
REGISTER / LOGIN
      ↓
Generate refresh token (JWT string)
      ↓
INSERT into refresh_token table
  id = new UUID
  user_id = user's id
  token = "eyJhbGci..."
  expiry_date = now + 30 days
  revoked = false
      ↓
Send token to client (stored in httpOnly cookie or client storage)


CLIENT USES REFRESH TOKEN (to get new access token)
      ↓
Client sends refresh token string
      ↓
Server: SELECT * FROM refresh_token WHERE token = ?
      ↓
Check 1: row exists?           → if not: REJECT
Check 2: revoked = false?      → if true: REJECT
Check 3: expiry_date > NOW()?  → if expired: REJECT
      ↓
All checks pass → issue new access token
(optionally: rotate refresh token — delete old, insert new)


LOGOUT
      ↓
UPDATE refresh_token SET revoked = TRUE WHERE token = ?
      ↓
Token is now dead even though the JWT itself is still technically valid


LOG OUT ALL DEVICES
      ↓
UPDATE refresh_token SET revoked = TRUE WHERE user_id = ?
      ↓
Every session for that user is instantly killed
```

---

## Why Not Just Use Short-Lived Access Tokens and Skip This?

You could make access tokens expire in 5 minutes and never issue refresh tokens. But then the user has to log in again every 5 minutes. The refresh token system exists to balance two competing needs:

|Need|Solution|
|---|---|
|Good UX — stay logged in for days|Long-lived refresh token (30 days)|
|Security — limit damage if stolen|Short-lived access token (15 min)|
|Ability to revoke sessions|`refresh_token` table with `revoked` column|

The access token is stateless and fast — validated by signature alone, no DB hit. The refresh token is stateful and controlled — DB lookup required, but only happens every 15 minutes when a new access token is needed. Best of both worlds.

---

## In Short

This table turns refresh tokens from **uncontrollable JWTs floating in the wild** into **server-controlled sessions** that you can inspect, revoke, expire, and clean up at any time. Without it, logout doesn't really work and a stolen refresh token is a 30-day open door into someone's account.