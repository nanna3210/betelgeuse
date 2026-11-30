---
notion_page_id: 3f5db6aa-17a8-81a6-a6e5-e25f004ae582
---
```java
  
public enum ConsentStatus {  
    GRANTED,  
    DENIED,  
    WITHDRAWN,      // explicit opt-out after previously granted  
    NOT_CAPTURED,   // no record exists - treat conservatively per category  
    PENDING_CONFIRMATION // double opt-in flows  
}
```

Excellent. Now we're entering the **Consent Module**, which is usually the first thing the Orchestrator checks after receiving a `NotificationEvent`.

---

# Where Does Consent Fit?

Current flow:

```text
NotificationEvent
        |
        ▼
   Consent Check   ← We are here
        |
        ▼
    Rules Engine
        |
        ▼
 Channel Selection
        |
        ▼
ChannelDispatchCommand
        |
        ▼
   Dispatcher
```

---

# Why Does Consent Exist?

Imagine a customer says:

```text
Don't send me marketing SMS.
```

The bank must respect that preference.

Without a consent system:

```text
Marketing SMS
Marketing SMS
Marketing SMS
```

Customer gets annoyed.

Potential regulatory violations.

---

# The Enum

```java
public enum ConsentStatus {
    GRANTED,
    DENIED,
    WITHDRAWN,
    NOT_CAPTURED,
    PENDING_CONFIRMATION
}
```

This represents:

```text
Customer's permission state
```

for a category/channel combination.

Example:

```text
Customer: CUST1001

Category: MARKETING_PROMOTIONAL

Channel: SMS

Status: DENIED
```

---

# GRANTED

```java
GRANTED
```

Meaning:

```text
Customer has explicitly allowed it.
```

Example:

Customer settings:

```text
Receive Marketing Emails?
☑ YES
```

Result:

```java
ConsentStatus.GRANTED
```

---

## Orchestrator Behavior

```text
Can send notification
```

---

# DENIED

```java
DENIED
```

Meaning:

```text
Customer explicitly refused consent.
```

Example:

```text
Receive Promotional SMS?
☐ NO
```

Result:

```java
DENIED
```

---

## Orchestrator Behavior

Marketing event arrives:

```text
MARKETING_PROMOTIONAL
```

Consent check:

```text
DENIED
```

Result:

```text
Drop notification
```

No SMS sent.

---

# WITHDRAWN

```java
WITHDRAWN
```

Comment:

```java
// explicit opt-out after previously granted
```

This is different from DENIED.

---

## Example Timeline

Day 1:

```text
Receive Marketing Emails?
YES
```

Status:

```java
GRANTED
```

---

Day 20:

Customer clicks:

```text
Unsubscribe
```

Status becomes:

```java
WITHDRAWN
```

---

Meaning:

```text
Customer changed their mind
```

---

Why keep a separate state?

Audit.

You can prove:

```text
Customer once consented
Later withdrew consent
```

Very important in banking and compliance.

---

# NOT_CAPTURED

```java
NOT_CAPTURED
```

Comment:

```java
// no record exists
```

This is one of the most important statuses.

---

Example:

New customer.

System asks:

```text
Receive marketing notifications?
```

Customer never answered.

Database:

```text
No row exists
```

Result:

```java
NOT_CAPTURED
```

---

## Why Not Default To GRANTED?

Bad idea.

Imagine:

```text
No consent record
```

and system assumes:

```text
Allowed
```

You might violate regulations.

---

Therefore many systems do:

```text
No consent record
      ↓
Treat conservatively
```

---

Example:

```text
MARKETING
```

Result:

```text
Do not send
```

---

But:

```text
FRAUD_ALERT
```

can still be sent because:

```java
category.isMandatory()
```

returns:

```text
true
```

---

# PENDING_CONFIRMATION

```java
PENDING_CONFIRMATION
```

Comment:

```java
// double opt-in flows
```

This is common in Europe and many regulated systems.

---

## Example

Customer enters:

```text
naba@gmail.com
```

System sends:

```text
Click this link to confirm
```

Before confirmation:

```java
PENDING_CONFIRMATION
```

---

Meaning:

```text
Customer started consent process
but has not completed it
```

---

## Orchestrator Behavior

Marketing email arrives:

```text
PENDING_CONFIRMATION
```

Result:

```text
Don't send
```

Wait for confirmation.

---

# Why Not Use Boolean?

Many beginners design:

```java
boolean consentGiven;
```

Bad design.

---

Because it cannot distinguish:

```text
GRANTED

DENIED

WITHDRAWN

NOT_CAPTURED

PENDING_CONFIRMATION
```

---

With boolean:

```text
true / false
```

You lose business meaning.

---

# Real Banking Examples

## Fraud Alert

```text
Category:
FRAUD_ALERT
```

Customer consent:

```text
DENIED
```

Should bank send?

Usually:

```text
YES
```

Because:

```java
category.isMandatory()
```

returns:

```text
true
```

---

## Marketing SMS

```text
MARKETING_PROMOTIONAL
```

Consent:

```java
WITHDRAWN
```

Result:

```text
Do not send
```

---

## Welcome Offer Email

```text
MARKETING_PROMOTIONAL
```

Consent:

```java
PENDING_CONFIRMATION
```

Result:

```text
Do not send
```

---

# Likely Orchestrator Logic

Something like:

```java
if (category.isMandatory()) {
    return true;
}

return consentStatus == GRANTED;
```

Or more explicitly:

```java
switch(consentStatus) {
    case GRANTED:
        return true;

    case DENIED:
    case WITHDRAWN:
    case NOT_CAPTURED:
    case PENDING_CONFIRMATION:
        return false;
}
```

---

# Interview Question

### Why have both DENIED and WITHDRAWN?

**Answer:**

`DENIED` means consent was never granted. `WITHDRAWN` means consent was previously granted and later revoked. Keeping both states provides a complete audit trail and supports regulatory compliance.

---

# What We Know Now

```text
NotificationEvent
       |
       ▼
NotificationCategory
       |
       ▼
Consent Check
       |
       ├── GRANTED
       ├── DENIED
       ├── WITHDRAWN
       ├── NOT_CAPTURED
       └── PENDING_CONFIRMATION
```

---

### Next class I want to see

Don't send another enum.

Now I want the **actual consent model/entity**.

Look for something like:

```java
CustomerConsent.java
```

or

```java
ConsentPreference.java
```

or

```java
NotificationConsent.java
```

inside the `notification-consent` module.

That class will show how:

```text
Customer
+
Category
+
Channel
+
ConsentStatus
```

are stored together. That's where the real business logic starts.