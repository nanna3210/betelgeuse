---
notion_page_id: 3f5db6aa-17a8-81fb-9cc0-ffdcec1bf840
---
# `AuthenticationFailureBadCredentialsEvent` in Spring Security

This is a Spring Security event published when:

```text
Login fails due to WRONG username/password
```

---

# Real-world Meaning

Suppose user enters:

```text
username = nanna
password = wrong123
```

Spring Security authentication fails.

Then Spring automatically publishes:

# `AuthenticationFailureBadCredentialsEvent`

---

# Big Picture Flow

```mermaid
flowchart TD

    A[Login Request]

    A --> B[Spring Security Authentication]

    B --> C{Credentials Correct?}

    C -->|No| D[AuthenticationFailureBadCredentialsEvent]

    C -->|Yes| E[Login Success]
```

---

# WHY IMPORTANT?

Very useful for:

✅ audit logging  
✅ brute-force detection  
✅ suspicious login tracking  
✅ account locking  
✅ security monitoring  
✅ alerting

---

# PART 1 — Basic Listener

---

# Example

```java
@Component
public class AuthFailureListener {

    @EventListener
    public void onFailure(
        AuthenticationFailureBadCredentialsEvent event
    ) {

        System.out.println(
            "Bad login attempt"
        );
    }
}
```

---

# What Happens

Whenever login fails:

```text
onFailure()
```

executes automatically.

---

# PART 2 — Access Username

VERY common requirement.

---

# Example

```java
@Component
public class AuthFailureListener {

    @EventListener
    public void onFailure(
        AuthenticationFailureBadCredentialsEvent event
    ) {

        String username =
            (String) event.getAuthentication()
                          .getPrincipal();

        System.out.println(
            "Failed login for: "
            + username
        );
    }
}
```

---

# Example Output

```text
Failed login for: nanna
```

---

# PART 3 — Get Exception Details

---

# Example

```java
Exception ex =
    event.getException();

System.out.println(
    ex.getMessage()
);
```

---

# Common Exception Message

```text
Bad credentials
```

---

# PART 4 — Real Production Use Cases

VERY IMPORTANT.

---

# 1. Brute-force Protection

Suppose same user fails login:

```text
5 times
```

Lock account.

---

# Example Table

---

# login_attempts

|username|failed_attempts|
|---|---|
|nanna|5|

---

# Mermaid

```mermaid
flowchart TD

    A[Failed Login]

    A --> B[Increment Counter]

    B --> C{Attempts > 5?}

    C -->|Yes| D[Lock Account]
```

---

# 2. Security Alerts

Example:

```text
100 failed logins from same IP
```

Could indicate attack.

---

# 3. Audit Logging

Store failed login history.

---

# audit_login

|username|ip|time|success|
|---|---|---|---|
|nanna|1.2.3.4|10:00|false|

---

# PART 5 — Success vs Failure Events

Spring Security publishes MANY events.

---

# Success Event

```java
AuthenticationSuccessEvent
```

---

# Failure Event

```java
AuthenticationFailureBadCredentialsEvent
```

---

# Mermaid

```mermaid
flowchart LR

    A[Authentication]

    A --> B[Success Event]

    A --> C[Failure Event]
```

---

# PART 6 — Full Real Example

---

# Listener

```java
@Component
public class SecurityEventListener {

    @EventListener
    public void handleFailure(
        AuthenticationFailureBadCredentialsEvent event
    ) {

        String username =
            (String) event.getAuthentication()
                          .getPrincipal();

        System.out.println(
            "Failed login: " + username
        );
    }

    @EventListener
    public void handleSuccess(
        AuthenticationSuccessEvent event
    ) {

        System.out.println(
            "Login success: "
            + event.getAuthentication()
                   .getName()
        );
    }
}
```

---

# Login Flow

```mermaid
sequenceDiagram

    participant U as User
    participant S as Spring Security
    participant L as Listener

    U->>S: Login Request

    S->>L: Success/Failure Event
```

---

# PART 7 — Important Internal Detail

VERY IMPORTANT.

Spring Security internally uses:

```java
ApplicationEventPublisher
```

to publish authentication events.

Exactly same event system you learned earlier.

---

# PART 8 — Common Authentication Failure Events

|Event|Meaning|
|---|---|
|`AuthenticationFailureBadCredentialsEvent`|Wrong password|
|`AuthenticationFailureLockedEvent`|Account locked|
|`AuthenticationFailureDisabledEvent`|Account disabled|
|`AuthenticationFailureExpiredEvent`|Account expired|

---

# Example

```java
@EventListener
public void onLocked(
    AuthenticationFailureLockedEvent event
) {

}
```

---

# PART 9 — Common Mistakes

---

# 1. Logging Raw Passwords

NEVER do this.

---

# BAD

```java
System.out.println(password);
```

Security disaster.

---

# 2. Blocking Inside Listener

Heavy DB calls can slow authentication.

---

# 3. No Rate Limiting

Brute-force attacks possible.

---

# 4. No IP Tracking

Harder to detect attacks.

---

# 5. Ignoring Failed Logins

Misses security visibility.

---

# PART 10 — Production Security Enhancements

VERY IMPORTANT.

Usually combined with:

✅ Redis counters  
✅ CAPTCHA  
✅ rate limiting  
✅ IP blacklisting  
✅ device fingerprinting  
✅ geo anomaly detection

---

# Example Production Flow

```mermaid
flowchart TD

    A[Failed Login]

    A --> B[Publish Failure Event]

    B --> C[Increment Redis Counter]

    C --> D{Too Many Attempts?}

    D -->|Yes| E[Lock Account]

    D -->|No| F[Allow Retry]
```

---

# MOST IMPORTANT THINGS TO REMEMBER

---

# 1. Event fires on wrong credentials

---

# 2. Part of Spring Security authentication events

---

# 3. Useful for auditing and brute-force protection

---

# 4. Uses Spring's event system internally

---

# 5. Can access username and exception details

---

# Common Interview Questions

---

# Q1. When is `AuthenticationFailureBadCredentialsEvent` triggered?

When authentication fails due to invalid credentials.

---

# Q2. Common use cases?

Audit logging, brute-force detection, account locking.

---

# Q3. How to listen for event?

Using:

```java
@EventListener
```

---

# Q4. Difference between success and failure authentication events?

One triggered on successful login, another on authentication failure.

---

# Q5. Why important in production?

Helps detect attacks and secure authentication flows.