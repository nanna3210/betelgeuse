---
notion_page_id: 3f5db6aa-17a8-813c-a54f-f75a9fbd392d
---

```java
  
public enum Channel {  
    EMAIL,  
    SMS,  
    PUSH,  
    IN_APP,  
    VOICE,  
    WHATSAPP  
}
```


Perfect. This looks like a very simple enum, but architecturally it's extremely important.

---

# Where Does Channel Fit?

So far we know:

```text
NotificationEvent
       |
       ▼
NotificationCategory
       |
       ▼
NotificationPriority
```

But we still don't know:

> "How should the notification reach the customer?"

That's what `Channel` answers.

---

# What is a Channel?

A channel is simply a **delivery mechanism**.

Think:

```text
Notification Category
      ↓
What to send?

Channel
      ↓
How to send?
```

Example:

```text
OTP_VERIFICATION
```

can be delivered through:

```text
SMS
PUSH
WHATSAPP
```

---

# The Enum

```java
public enum Channel {
    EMAIL,
    SMS,
    PUSH,
    IN_APP,
    VOICE,
    WHATSAPP
}
```

---

# EMAIL

```java
EMAIL
```

Traditional email notifications.

Examples:

```text
Monthly Statement

Welcome Email

Marketing Offer

Password Reset Link
```

Real flow:

```text
Dispatcher
     ↓
Email Adapter
     ↓
AWS SES / SendGrid / SMTP
```

---

# SMS

```java
SMS
```

Used when:

```text
Immediate attention needed
```

Examples:

```text
OTP

Fraud Alert

Transaction Alert
```

Real flow:

```text
Dispatcher
     ↓
SmsChannelAdapter
     ↓
Twilio / MSG91 / Vonage
```

---

# PUSH

```java
PUSH
```

Mobile app notifications.

Examples:

```text
Money Debited

New Login

Fraud Alert

Offer Available
```

Real flow:

```text
Dispatcher
     ↓
PushAdapter
     ↓
FCM / APNS
```

---

# IN_APP

```java
IN_APP
```

Displayed inside banking application.

Example:

```text
Bell Icon
```

Customer opens app:

```text
🔔 You have a new message
```

Examples:

```text
Statement Ready

KYC Reminder

Profile Update
```

---

# VOICE

```java
VOICE
```

Automated phone call.

Example:

```text
Your OTP is 123456
```

or

```text
Suspicious activity detected.
Press 1 to confirm.
```

Used rarely.

Mostly for:

```text
High-value customers

Critical alerts

Accessibility support
```

---

# WHATSAPP

```java
WHATSAPP
```

Increasingly common in banking.

Examples:

```text
Transaction Alert

Loan Reminder

Statement Notification
```

Flow:

```text
Dispatcher
     ↓
WhatsApp Adapter
     ↓
Meta Business API
```

---

# Why Channel is Separate from Category

This is the most important concept.

Many beginners think:

```text
OTP = SMS
```

Wrong.

The system is designed as:

```text
Category
      ↓
OTP
```

and later:

```text
Rules Engine decides

SMS
PUSH
WHATSAPP
```

---

Example:

```text
OTP_VERIFICATION
```

Today:

```text
SMS
```

Tomorrow:

```text
SMS + WhatsApp
```

No code change in producer systems.

Only rules change.

---

# Real Example

Customer preferences:

```text
SMS        ❌ Disabled
EMAIL      ❌ Disabled
PUSH       ✅ Enabled
WHATSAPP   ✅ Enabled
```

OTP Event arrives:

```text
OTP_VERIFICATION
```

Rules Engine evaluates:

```text
PUSH
WHATSAPP
```

Notification still reaches customer.

This is why:

```text
Category
```

and

```text
Channel
```

must be separate.

---

# How This Fits Into ChannelDispatchCommand

Earlier we saw:

```java
ChannelDispatchCommand
```

contains:

```java
Channel channel
```

Example:

```java
channel = EMAIL
```

Dispatcher receives:

```text
Send via EMAIL
```

or

```java
channel = SMS
```

Dispatcher receives:

```text
Send via SMS
```

---

# What Happens Internally

Example:

```text
NotificationEvent
      |
      ▼
OTP_VERIFICATION
```

Orchestrator:

```text
Check Consent
Check Rules
```

Creates:

```text
Dispatch #1
Channel = SMS

Dispatch #2
Channel = PUSH
```

Each becomes:

```java
ChannelDispatchCommand
```

Then:

```text
Dispatcher
      |
      ├── SMS Adapter
      └── Push Adapter
```

---

# Architecture So Far

```text
NotificationEvent
        |
        ▼
NotificationCategory
        |
        ▼
NotificationPriority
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
        |
 ┌──────┼────────┬────────┬─────────┐
 ▼      ▼        ▼        ▼         ▼
EMAIL  SMS     PUSH    IN_APP    WHATSAPP
```

---

# Important Observation

Notice this enum contains:

```java
EMAIL
SMS
PUSH
IN_APP
VOICE
WHATSAPP
```

but your project currently has modules:

```text
notification-channel-email
notification-channel-sms
notification-channel-push
```

I don't yet see:

```text
notification-channel-whatsapp
notification-channel-voice
notification-channel-inapp
```

That tells me the architects designed the platform to be **future extensible**.

They can later add:

```text
notification-channel-whatsapp
notification-channel-voice
```

without changing the event model.

---

# Next Class (Most Valuable Next Step)

We have finished the core enums.

Now I would jump to:

```java
Consent
```

before Orchestrator.

Why?

Because the first thing an orchestrator does is:

```text
Receive NotificationEvent
         ↓
Check Consent
         ↓
Check Rules
         ↓
Create ChannelDispatchCommand
```

So the next class I would like to see is something like:

```java
CustomerConsent.java
```

or

```java
NotificationConsent.java
```

or any entity/model inside the **notification-consent** module.

Paste the main consent class next.
