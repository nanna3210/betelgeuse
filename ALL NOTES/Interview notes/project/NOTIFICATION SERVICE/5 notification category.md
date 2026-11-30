---
notion_page_id: 3f5db6aa-17a8-8190-80f2-d0428a84febb
---
```java
package com.enterprise.notification.common.enums;  
  
/**  
 * Granular notification category. Consent and channel preferences are * keyed by category, not just by channel — e.g. a customer can allow SMS * for SECURITY but block SMS for MARKETING. */public enum NotificationCategory {  
  
    SECURITY_ALERT(NotificationPriority.CRITICAL, false),  
    FRAUD_ALERT(NotificationPriority.CRITICAL, false),  
    OTP_VERIFICATION(NotificationPriority.CRITICAL, false),  
    ACCOUNT_LOCK(NotificationPriority.CRITICAL, false),  
  
    TRANSACTION_ALERT(NotificationPriority.HIGH, true),  
    PAYMENT_CONFIRMATION(NotificationPriority.HIGH, true),  
    STATEMENT_READY(NotificationPriority.MEDIUM, true),  
  
    ACCOUNT_SERVICE(NotificationPriority.MEDIUM, true),  
    PRODUCT_UPDATE(NotificationPriority.MEDIUM, true),  
  
    MARKETING_PROMOTIONAL(NotificationPriority.LOW, true),  
    MARKETING_NUDGE(NotificationPriority.LOW, true),  
  
    REGULATORY_NOTICE(NotificationPriority.HIGH, false);  
  
    private final NotificationPriority defaultPriority;  
    /** Whether this category can be opted out of. Regulatory/security categories cannot. */  
    private final boolean optOutAllowed;  
  
    NotificationCategory(NotificationPriority defaultPriority, boolean optOutAllowed) {  
        this.defaultPriority = defaultPriority;  
        this.optOutAllowed = optOutAllowed;  
    }  
  
    public NotificationPriority getDefaultPriority() {  
        return defaultPriority;  
    }  
  
    public boolean isOptOutAllowed() {  
        return optOutAllowed;  
    }  
  
    public boolean isMandatory() {  
        return !optOutAllowed;  
    }  
}
```

Excellent. This is actually one of the most important classes in the entire system because it defines the **business meaning** of notifications.

# First Understand the Purpose

Many beginners think notifications are categorized by channel:

```text
EMAIL
SMS
PUSH
```

But banks don't think that way.

Banks think:

```text
Fraud Alert
OTP
Marketing
Statement Ready
Regulatory Notice
```

because customers make decisions based on **what the notification is about**, not how it is delivered.

That's why the comment says:

```java
Consent and channel preferences are keyed by category,
not just by channel
```

---

# Real Banking Example

Suppose customer Naba configures preferences:

|Category|SMS|Email|
|---|---|---|
|OTP|✅|✅|
|Fraud Alert|✅|✅|
|Marketing|❌|✅|

Customer is saying:

```text
Send me SMS for security matters.

Do NOT send marketing SMS.
```

This is impossible if preferences are stored only by channel.

That's why category exists.

---

# Enum Structure

```java
public enum NotificationCategory
```

Each category contains:

```java
defaultPriority
optOutAllowed
```

Think:

```text
Category
   |
   +--> Default Priority
   |
   +--> Can customer disable it?
```

---

# Group 1: Security Notifications

```java
SECURITY_ALERT(CRITICAL, false)
FRAUD_ALERT(CRITICAL, false)
OTP_VERIFICATION(CRITICAL, false)
ACCOUNT_LOCK(CRITICAL, false)
```

---

## Why CRITICAL?

Imagine:

```text
Fraud detected on account
```

Would you want:

```text
LOW Priority
```

No.

Bank wants immediate delivery.

Therefore:

```java
NotificationPriority.CRITICAL
```

---

## Why false?

```java
optOutAllowed = false
```

Customer cannot disable them.

Imagine customer says:

```text
Don't tell me if my account is hacked.
```

Bank cannot allow that.

Therefore:

```java
Mandatory Notification
```

---

# Security Group Summary

```text
SECURITY_ALERT
FRAUD_ALERT
OTP_VERIFICATION
ACCOUNT_LOCK
```

Properties:

```text
Priority = CRITICAL
Opt Out = NO
```

---

# Group 2: Financial Transaction Notifications

```java
TRANSACTION_ALERT(HIGH, true)
PAYMENT_CONFIRMATION(HIGH, true)
```

Examples:

```text
₹5000 Debited
UPI Payment Successful
Credit Card Payment Success
```

---

## Why HIGH and not CRITICAL?

Because:

```text
Fraud Alert > Transaction Alert
```

A normal debit notification is important.

A fraud alert is an emergency.

---

## Why opt-out allowed?

Some customers don't want:

```text
Every small transaction alert
```

Bank may allow disabling.

---

# Group 3: Medium Importance Notifications

```java
STATEMENT_READY(MEDIUM, true)

ACCOUNT_SERVICE(MEDIUM, true)

PRODUCT_UPDATE(MEDIUM, true)
```

Examples:

```text
Monthly Statement Available

Profile Updated

New Banking Feature Available
```

---

These are useful but not urgent.

Hence:

```java
MEDIUM
```

---

# Group 4: Marketing

```java
MARKETING_PROMOTIONAL(LOW, true)

MARKETING_NUDGE(LOW, true)
```

Examples:

```text
Get Personal Loan

Apply Credit Card

Special Cashback Offer
```

---

Why LOW?

Because if delivery fails:

```text
No customer harm
```

---

Why opt-out allowed?

Because regulations require customers to unsubscribe from marketing.

---

# Group 5: Regulatory

```java
REGULATORY_NOTICE(HIGH, false)
```

Examples:

```text
Terms & Conditions Changed

RBI Compliance Notice

Privacy Policy Update
```

---

Why false?

Bank is legally required to notify.

Customer cannot disable.

---

# Constructor

```java
NotificationCategory(
    NotificationPriority defaultPriority,
    boolean optOutAllowed)
```

Each enum value stores metadata.

Example:

```java
FRAUD_ALERT(CRITICAL, false)
```

means:

```text
Default Priority = CRITICAL

Opt-Out Allowed = NO
```

---

# Method 1

```java
public NotificationPriority getDefaultPriority()
```

Used by:

```java
NotificationEvent.effectivePriority()
```

Remember this method?

```java
return priorityOverride != null
       ? priorityOverride
       : category.getDefaultPriority();
```

Now it makes sense.

---

Example

```java
OTP_VERIFICATION
```

returns:

```java
CRITICAL
```

automatically.

---

# Method 2

```java
public boolean isOptOutAllowed()
```

Example:

```java
MARKETING_PROMOTIONAL
```

returns:

```java
true
```

Customer may disable it.

---

Example:

```java
FRAUD_ALERT
```

returns:

```java
false
```

Customer may NOT disable it.

---

# Method 3

```java
public boolean isMandatory()
```

Code:

```java
return !optOutAllowed;
```

Very elegant.

---

Example:

```java
OTP_VERIFICATION
```

returns:

```java
true
```

---

Example:

```java
MARKETING_PROMOTIONAL
```

returns:

```java
false
```

---

# Where This Enum Is Used

This enum will be used everywhere:

## 1. NotificationEvent

```java
NotificationCategory category
```

Example:

```java
OTP_VERIFICATION
```

---

## 2. Consent Service

Checks:

```text
Can customer receive this category?
```

Example:

```text
Marketing = Disabled

Fraud Alert = Always Allowed
```

---

## 3. Rules Engine

Rules like:

```text
CRITICAL
 → SMS + Push

LOW
 → Email Only
```

---

## 4. Template Service

Maps:

```text
OTP_VERIFICATION
        ↓
otp-template

FRAUD_ALERT
        ↓
fraud-template

MARKETING_PROMOTIONAL
        ↓
marketing-template
```

---

# Interview Question

### Why use NotificationCategory instead of only Channel?

Answer:

> Channels represent delivery mechanisms (Email, SMS, Push), while categories represent business intent (Fraud Alert, OTP, Marketing). Customer preferences, compliance rules, priorities, and templates are all determined by business category rather than delivery channel.

---

# What We Understand So Far

```text
NotificationEvent
    |
    +-- Category
           |
           +-- Default Priority
           +-- Mandatory?
           +-- Can Opt Out?
```

Now the next class I would choose is:

```java
NotificationPriority.java
```

because we already saw:

```java
LOW
MEDIUM
HIGH
CRITICAL
```

in both `NotificationEvent` and `NotificationCategory`.

Once we understand priority, the Rules Engine and Orchestrator logic will become very easy.