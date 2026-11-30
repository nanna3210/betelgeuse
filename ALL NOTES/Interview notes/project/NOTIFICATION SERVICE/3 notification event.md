---
notion_page_id: 3f5db6aa-17a8-81f9-9b8a-ce127803adaa
---
Exactly. Since you're new to the project, **don't decide the order based on files. Decide based on architecture.**

This `NotificationEvent` is actually the **best starting point** because it is the **entry point of the entire notification platform**.

---

# Where Does This Class Sit?

Imagine a bank customer logs in.

```text
Customer Login
      ↓
OTP Generated
      ↓
Core Banking System
      ↓
Creates NotificationEvent
      ↓
Kafka Topic
(notification.events.in)
      ↓
Orchestrator
      ↓
Dispatcher
      ↓
SMS / Email / Push
```

This class is the **message that enters the notification platform**.

Think:

```text
NotificationEvent
=
Request to notify a customer
```

---

# First Read The Comment

```java
Canonical event contract published by upstream systems
```

What is an upstream system?

Examples:

```text
Core Banking
Fraud Engine
Payment Service
Card Service
Loan Service
```

They don't send emails directly.

Instead they create:

```java
NotificationEvent
```

and publish it to Kafka.

---

# Real Example

Fraud Engine detects suspicious transaction.

Instead of:

```java
smsService.send(...)
```

it does:

```java
NotificationEvent event = new NotificationEvent(...)
```

and sends it to Kafka.

---

# Why Kafka?

Because the Fraud System should not care about:

```text
Email
SMS
Push
Templates
Consent
Audit
Retries
```

Its only job is:

```text
Something happened.
Notify customer.
```

---

# Field 1

```java
UUID eventId
```

This is the identity of the business event.

Example:

```text
Transaction Id
TXN-1001
```

Generate:

```text
eventId = 8f4c2...
```

---

## Why Needed?

Suppose Kafka retries.

Same event comes again.

Without eventId:

```text
SMS Sent
SMS Sent Again
SMS Sent Again
```

Customer gets spammed.

---

With eventId:

```text
Already processed?
YES
Ignore
```

This is called:

## Idempotency

Same event processed multiple times.

Result remains same.

---

# Field 2

```java
String correlationId
```

This is very important in microservices.

---

Imagine:

```text
Account Locked
Reason Notification
Next Steps Notification
```

Three events.

All belong to same journey.

Example:

```text
correlationId = LOCK-100
```

Now all events can be linked together.

---

Without correlationId:

```text
Random independent events
```

With correlationId:

```text
Part of same business flow
```

---

# Field 3

```java
Integer sequenceNumber
```

Ordering.

Example:

```text
Event 1 → Account Locked
Event 2 → Reason
Event 3 → Next Steps
```

You don't want:

```text
Next Steps
Account Locked
Reason
```

wrong order.

---

Therefore:

```java
1
2
3
```

Sequence numbers.

---

# Field 4

```java
String customerId
```

Who should receive notification?

Example:

```text
CUST1001
```

Later:

```text
Customer Service
        ↓
Email
Phone
Devices
```

are looked up.

---

# Field 5

```java
NotificationCategory category
```

This is the business category.

Examples:

```java
OTP
TRANSACTION_ALERT
MARKETING
FRAUD_ALERT
PASSWORD_RESET
```

This drives:

```text
Template Selection
Priority
Rules
Consent
```

---

Example

```java
OTP
```

System may automatically choose:

```text
SMS
Push
```

---

# Field 6

```java
NotificationPriority priorityOverride
```

Notice the name carefully.

Not:

```java
priority
```

It is:

```java
priorityOverride
```

Why?

Because category already has a default priority.

Example:

```text
OTP
=
HIGH
```

normally.

But one special OTP event may be:

```text
CRITICAL
```

Override allows that.

---

# Method

```java
public NotificationPriority effectivePriority()
```

Code:

```java
return priorityOverride != null
       ? priorityOverride
       : category.getDefaultPriority();
```

Meaning:

```text
Override exists?
Use it

Else
Use category default
```

---

Example

Category:

```text
OTP
```

Default:

```text
HIGH
```

Override:

```text
null
```

Result:

```text
HIGH
```

---

Override:

```text
CRITICAL
```

Result:

```text
CRITICAL
```

---

# Field 7

```java
String eventType
```

More specific than category.

Category:

```text
FRAUD_ALERT
```

Event Types:

```text
FRAUD_TXN_DECLINED
FRAUD_CARD_BLOCKED
FRAUD_SUSPICIOUS_LOGIN
```

---

Think:

```text
Category = Folder
EventType = File
```

---

# Field 8

```java
String sourceSystem
```

Who produced this event?

Examples:

```text
fraud-engine
core-banking
card-service
loan-service
```

Useful for:

```text
Audit
Debugging
Metrics
```

---

# Field 9

```java
Map<String,Object> templateVariables
```

Most important field for templates.

Example:

```java
{
   "name":"Naba",
   "otp":"123456"
}
```

Template:

```html
Hello {{name}}

OTP: {{otp}}
```

Rendered:

```html
Hello Naba

OTP: 123456
```

---

# Field 10

```java
Map<String,String> context
```

Extra metadata.

Comment says:

```java
device id
ip
geo
channel hints
```

Example:

```java
{
  "ip":"192.168.1.10",
  "country":"IN",
  "device":"Android"
}
```

Not displayed to customer.

Used internally.

---

# Field 11

```java
Instant occurredAt
```

When event actually happened.

Example:

```text
10:00:00
```

transaction occurred.

Maybe notification reaches:

```text
10:00:05
```

OccurredAt remains:

```text
10:00:00
```

---

# Field 12

```java
Instant expiresAt
```

Very important.

Example:

```text
OTP valid for 5 minutes
```

Generated:

```text
10:00
```

Expiry:

```text
10:05
```

After:

```text
10:06
```

don't send.

OTP is useless.

---

# Field 13

```java
boolean bypassSuppression
```

Suppression means:

```text
Don't send too many notifications
```

Example:

Customer already received:

```text
10 marketing messages
```

System suppresses more.

---

But fraud alert arrives.

Set:

```java
bypassSuppression = true
```

Meaning:

```text
Send anyway
```

---

Typical examples:

```text
Fraud Alert
Account Locked
Password Reset
```

---

# Field 14

```java
String preferredLocale
```

Language.

Examples:

```text
en_US
hi_IN
fr_FR
```

---

English Template

```text
Your OTP is 123456
```

Hindi Template

```text
आपका OTP 123456 है
```

---

# Method

```java
public boolean isPartOfSequence()
```

Code:

```java
return correlationId != null &&
       sequenceNumber != null;
```

Meaning:

```text
Does this event belong to an ordered flow?
```

---

Example

```text
correlationId = LOCK-100
sequenceNumber = 2
```

Returns:

```text
true
```

---

# Why Record?

```java
public record NotificationEvent(...)
```

Because events should be:

```text
Immutable
Thread Safe
Kafka Friendly
Simple
```

Once published:

```text
No modifications
```

---

# Most Important Thing To Remember

This class is **NOT an Email**.

This class is **NOT an SMS**.

This class simply says:

```text
Something happened.
Customer should be notified.
```

The system will later decide:

```text
Which channel?
Which template?
Which language?
Which priority?
Can we send?
Should we suppress?
```

All of that happens after this class.

---

### Next Class (the natural next step)

Before touching orchestrator or dispatcher, send:

```java
NotificationCategory.java
```

Because `NotificationEvent` depends heavily on the category, and once we understand categories, the `effectivePriority()` method and rules engine will make complete sense.