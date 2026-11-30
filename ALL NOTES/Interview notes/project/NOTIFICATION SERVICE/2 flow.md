---
notion_page_id: 3f5db6aa-17a8-8187-a8f4-da62ae4400ff
---
Yes, I can go through the entire project with you module by module and explain it like a real enterprise banking notification system.

I already inspected the project structure. It is a **multi-module Maven Spring Boot application**.

# High-Level Architecture

```text
enterprise-notification-platform
│
├── notification-common
├── notification-domain
├── notification-consent
├── notification-template
├── notification-rules
├── notification-orchestrator
├── notification-dispatcher
│
├── notification-channel-email
├── notification-channel-sms
├── notification-channel-push
│
├── notification-audit
├── notification-api
└── notification-app
```

---

# What Each Module Does

## 1. notification-common

Shared code used by every module.

Contains:

```java
Enums
Constants
Events
Exceptions
Utilities
DTOs
```

Examples:

```java
Channel
NotificationPriority
NotificationCategory
NotificationEvent
ChannelDispatchCommand
```

Think of it as:

```text
common library
```

used by the entire platform.

---

## 2. notification-domain

Contains business entities.

Examples:

```java
NotificationTemplate
UserConsent
AuditRecord
DeliveryAttempt
```

Usually contains:

```java
@Entity
Repository
Aggregate Models
```

Think:

```text
Database Models
```

---

## 3. notification-consent

Responsible for:

```text
Can we contact the customer?
```

Checks:

```text
SMS enabled?
Email enabled?
Push enabled?
Marketing consent?
Transactional consent?
```

Example:

```java
user allows EMAIL
user blocks SMS
```

Result:

```java
EMAIL ✓
SMS ✗
```

---

## 4. notification-template

Responsible for rendering messages.

Input:

```json
{
  "name":"Naba",
  "amount":"5000"
}
```

Template:

```html
Hello {{name}}

Amount debited: {{amount}}
```

Output:

```html
Hello Naba

Amount debited: 5000
```

Think:

```text
Template Engine
```

---

## 5. notification-rules

Business rules engine.

Example:

```text
Critical alert
→ Email + SMS + Push

Marketing
→ Email only

Night time
→ Delay promotional notifications
```

Responsible for:

```text
priority
channel selection
quiet hours
fallback rules
```

---

## 6. notification-orchestrator

Brain of the system.

Receives:

```java
NotificationEvent
```

Example:

```text
Password Reset
```

Then:

```text
Check Consent
Check Rules
Select Channels
Create Dispatch Commands
```

Produces:

```java
ChannelDispatchCommand
```

One command per channel.

Example:

```text
Password Reset

↓
EMAIL command
SMS command
PUSH command
```

This is the event you recently asked about.

---

## 7. notification-dispatcher

Responsible for actual sending.

Receives:

```java
ChannelDispatchCommand
```

Then:

```text
Render Template
Call Channel Adapter
Store Audit
```

Example:

```text
EMAIL command
↓
Email Adapter
↓
SES / SendGrid
```

---

## 8. notification-channel-email

Email implementation.

Contains:

```java
EmailChannelAdapter
```

May integrate with:

```text
AWS SES
SendGrid
SMTP
```

---

## 9. notification-channel-sms

SMS implementation.

Contains:

```java
SmsChannelAdapter
```

Could call:

```text
Twilio
Vonage
MSG91
```

---

## 10. notification-channel-push

Push notification implementation.

Contains:

```java
PushChannelAdapter
```

Could integrate with:

```text
Firebase FCM
APNS
```

---

## 11. notification-audit

Stores immutable history.

Example:

```text
Notification Sent
Notification Failed
Retry Attempt
```

Table example:

```text
audit_id
event_id
channel
status
timestamp
```

Important for:

```text
Banking
Compliance
Investigations
```

---

## 12. notification-api

REST layer.

Contains controllers.

Examples already visible:

```java
AuditController
ConsentController
TemplateController
NotificationEventController
```

Provides endpoints like:

```http
POST /notifications

GET /audit

POST /consent

POST /templates
```

---

## 13. notification-app

Main Spring Boot starter module.

Contains:

```java
@SpringBootApplication
public class NotificationPlatformApplication
```

This is the application entry point.

Runs:

```bash
mvn spring-boot:run
```

or

```java
NotificationPlatformApplication.main()
```

---

# Overall Flow

```text
Core Banking System
        │
        ▼
NotificationEvent
        │
        ▼
Orchestrator
        │
        ├── Consent Check
        ├── Rules Engine
        └── Channel Selection
        │
        ▼
ChannelDispatchCommand
        │
        ▼
Dispatcher
        │
 ┌──────┼─────────┐
 ▼      ▼         ▼
Email   SMS      Push
 │       │         │
 ▼       ▼         ▼
SES    Twilio     FCM
 │       │         │
 └───────┴─────────┘
         │
         ▼
       Audit
```

---

### Recommended Order

To understand this project properly, let's go in this sequence:

1. **notification-common** ⭐ (most important)
    
2. **notification-domain**
    
3. **notification-consent**
    
4. **notification-rules**
    
5. **notification-template**
    
6. **notification-orchestrator**
    
7. **ChannelDispatchCommand**
    
8. **notification-dispatcher**
    
9. **Email/SMS/Push adapters**
    
10. **notification-audit**
    
11. **notification-api**
    
12. **notification-app**
    

Start by sending me the first file from **notification-common** (or I can inspect it directly), and I'll explain every class in the same interview-oriented style:

- Why it exists
    
- Who creates it
    
- Who consumes it
    
- Real banking example
    
- End-to-end flow through the system.