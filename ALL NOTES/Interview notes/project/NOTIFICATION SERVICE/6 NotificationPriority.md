---
notion_page_id: 3f5db6aa-17a8-81d4-b588-ca04a74fcf1b
---
```java
package com.enterprise.notification.common.enums;  
  
/**  
 * Priority tiers that drive queue selection, SLA, and bypass rules. * CRITICAL notifications (fraud, OTP, account-locked) bypass quiet hours, * frequency caps, and bundling. */public enum NotificationPriority {  
  
    /** Fraud alerts, OTP, account lock/unlock, security incidents. Bypasses quiet hours & caps. */  
    CRITICAL(0, "Security/Fraud - immediate delivery, bypasses suppression"),  
  
    /** Transactional: payments, transfers, statements ready. */  
    HIGH(1, "Transactional - delivered promptly, subject to quiet hours"),  
  
    /** Account updates, non-urgent service notices. */  
    MEDIUM(2, "Informational - may be bundled or delayed"),  
  
    /** Marketing, promotions, nudges. */  
    LOW(3, "Marketing - subject to all suppression/frequency rules");  
  
    private final int rank;  
    private final String description;  
  
    NotificationPriority(int rank, String description) {  
        this.rank = rank;  
        this.description = description;  
    }  
  
    public int getRank() {  
        return rank;  
    }  
  
    public String getDescription() {  
        return description;  
    }  
  
    public boolean isCritical() {  
        return this == CRITICAL;  
    }  
  
    /** Lower rank = higher priority (0 is highest). */  
    public boolean outranks(NotificationPriority other) {  
        return this.rank < other.rank;  
    }  
}
```



Excellent. Now we're starting to see how the architects designed the system.

Before this class, we knew:

```text
NotificationEvent
        |
        ▼
NotificationCategory
```

Now we understand:

```text
NotificationCategory
        |
        ▼
NotificationPriority
        |
        ▼
Rules Engine Decisions
```

---

# What Is NotificationPriority?

Think of it as:

```text
How urgently should this notification be delivered?
```

Not all notifications are equal.

Example:

```text
Fraud Alert
```

and

```text
50% Cashback on Credit Card
```

should not be treated the same.

---

# The 4 Priority Levels

```java
CRITICAL
HIGH
MEDIUM
LOW
```

---

# Priority Hierarchy

```text
CRITICAL
    ↑
HIGH
    ↑
MEDIUM
    ↑
LOW
```

or

```text
0  -> CRITICAL
1  -> HIGH
2  -> MEDIUM
3  -> LOW
```

Notice:

```java
CRITICAL(0)
HIGH(1)
MEDIUM(2)
LOW(3)
```

Smaller number = More important

---

# CRITICAL

```java
CRITICAL(
   0,
   "Security/Fraud - immediate delivery..."
)
```

Examples:

```text
OTP Verification

Fraud Alert

Account Locked

Security Incident
```

---

## Real Banking Scenario

At 2:00 AM:

```text
Fraud transaction detected
```

Customer has enabled:

```text
Quiet Hours
10 PM - 7 AM
```

Should bank wait until 7 AM?

Absolutely not.

Send immediately.

That's why:

```java
CRITICAL
```

bypasses rules.

---

Comment says:

```java
Bypasses quiet hours & caps
```

Meaning:

```text
Quiet Hours     ❌ Ignored
Frequency Caps  ❌ Ignored
Bundling        ❌ Ignored
```

---

# HIGH

```java
HIGH(
   1,
   "Transactional..."
)
```

Examples:

```text
Payment Success

Transaction Alert

Money Transfer

Statement Ready
```

---

These are important but not emergencies.

Example:

```text
₹500 debited
```

Important.

But not necessarily:

```text
Wake customer at 3 AM
```

important.

---

Therefore:

```text
Subject to quiet hours
```

---

# MEDIUM

```java
MEDIUM(
   2,
   "Informational..."
)
```

Examples:

```text
Account Profile Updated

Service Maintenance Notice

Product Update
```

---

Can be delayed.

Can be grouped.

Example:

Instead of:

```text
Message 1

Message 2

Message 3
```

system can send:

```text
Daily Summary
```

---

# LOW

```java
LOW(
   3,
   "Marketing..."
)
```

Examples:

```text
Personal Loan Offer

Credit Card Offer

Cashback Promotion
```

---

Lowest importance.

Most restrictions apply.

```text
Quiet Hours      ✓
Frequency Caps   ✓
Suppression      ✓
Bundling         ✓
```

---

# Understanding rank

```java
private final int rank;
```

---

Why not use:

```java
ordinal()
```

?

Bad practice.

Because:

```java
CRITICAL
HIGH
MEDIUM
LOW
```

If someone later inserts:

```java
VERY_HIGH
```

all ordinals change.

Bug.

---

Using:

```java
CRITICAL(0)
HIGH(1)
MEDIUM(2)
LOW(3)
```

gives stable ordering.

---

# getRank()

```java
public int getRank()
```

Example:

```java
CRITICAL.getRank()
```

returns:

```text
0
```

---

```java
LOW.getRank()
```

returns:

```text
3
```

---

# getDescription()

```java
public String getDescription()
```

Useful for:

```text
Admin UI
Monitoring Dashboard
Logs
```

Example:

```java
CRITICAL.getDescription()
```

returns:

```text
Security/Fraud - immediate delivery...
```

---

# isCritical()

```java
public boolean isCritical()
```

Implementation:

```java
return this == CRITICAL;
```

---

Usage:

```java
if(priority.isCritical()) {
    bypassQuietHours();
}
```

---

This will be heavily used in Rules Engine.

---

# Most Interesting Method

```java
public boolean outranks(
       NotificationPriority other)
```

Code:

```java
return this.rank < other.rank;
```

---

Remember:

```text
Lower number = Higher priority
```

---

Example

```java
CRITICAL.outranks(HIGH)
```

Check:

```text
0 < 1
```

Result:

```text
true
```

---

Example

```java
LOW.outranks(HIGH)
```

Check:

```text
3 < 1
```

Result:

```text
false
```

---

Think:

```text
Can this notification jump ahead
in the queue?
```

---

# Real Queue Example

Suppose queue contains:

```text
Marketing Email

Marketing Email

Fraud Alert

Marketing Email
```

Processing order:

```text
Fraud Alert
Marketing
Marketing
Marketing
```

because:

```java
CRITICAL.outranks(LOW)
```

returns:

```text
true
```

---

# How Category Uses Priority

Earlier we saw:

```java
OTP_VERIFICATION(
    NotificationPriority.CRITICAL,
    false
)
```

This means:

```text
Default Priority = CRITICAL
```

---

And in NotificationEvent:

```java
effectivePriority()
```

does:

```java
priorityOverride != null
   ? priorityOverride
   : category.getDefaultPriority()
```

Example:

```java
OTP_VERIFICATION
```

automatically becomes:

```text
CRITICAL
```

---

# System Flow So Far

```text
NotificationEvent
       |
       ▼
NotificationCategory
       |
       ▼
Default Priority
       |
       ▼
NotificationPriority
       |
       ▼
Rules Engine
```

---

# What We Have Learned Until Now

### NotificationEvent

Represents:

```text
Something happened.
Notify customer.
```

---

### NotificationCategory

Represents:

```text
What kind of notification?
```

Examples:

```text
OTP
Fraud
Marketing
Statement
```

---

### NotificationPriority

Represents:

```text
How urgently should it be delivered?
```

Examples:

```text
CRITICAL
HIGH
MEDIUM
LOW
```

---

# Next Class (Recommended)

Now I would move to:

```java
Channel.java
```

Why?

Because after understanding:

```text
What happened?
(NotificationEvent)

What category?
(NotificationCategory)

How urgent?
(NotificationPriority)
```

the next question becomes:

```text
How will it be delivered?
```

That's exactly what `Channel` answers.

Paste:

```java
Channel.java
```

next.
