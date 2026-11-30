---
notion_page_id: 3f5db6aa-17a8-814d-b499-f6042fbe3c31
---
Excellent question — let’s explore **different template key use cases** and **possible channels** for your `notification_template` table. This will help you see how flexible the design is.

---

## 🔑 Template Key Use Cases

The `template_key` is essentially the **logical identifier** for a type of notification. Examples:

- **User Account Events**
    
    - `welcome_email`
    - `password_reset`
    - `account_locked`
    - `two_factor_code`
- **Transactional Notifications**
    
    - `payment_success`
    - `payment_failed`
    - `invoice_generated`
    - `refund_processed`
- **System Alerts**
    
    - `low_balance_alert`
    - `fraud_detection_alert`
    - `service_outage_notice`
- **Marketing / Engagement**
    
    - `promo_offer`
    - `new_feature_announcement`
    - `subscription_renewal_reminder`

---

## 📡 Possible Channels

The `channel` column lets you define **how the notification is delivered**. Examples:

- **Email** → For detailed messages (subject + body).
- **SMS** → Short text alerts (e.g., OTP, payment confirmation).
- **Push Notification** → Mobile app alerts (e.g., “Your order is shipped”).
- **In-App Message** → Shown inside the application UI.
- **WhatsApp / Chatbot** → Conversational notifications.
- **Voice Call / IVR** → Automated phone calls for critical alerts.

---

## 🧩 Example Combination

- `template_key = "password_reset"`
    
- `channel = "email"`
    
- `locale = "en_US"`
    
- → Sends a password reset email in English.
    
- `template_key = "password_reset"`
    
- `channel = "sms"`
    
- `locale = "en_US"`
    
- → Sends a short SMS with a reset link.
    

---

Those template keys look good. Now let's see how the entire system would work with them.

# Template Keys Are Just Identifiers

Think of them as constants.

```text
welcome_email
password_reset
payment_success
promo_offer
```

The Notification Service doesn't know the email content.

It only knows:

```text
Find template with key = welcome_email
```

---

# Example Database Records

|template_key|channel|subject_template|
|---|---|---|
|welcome_email|EMAIL|Welcome to Our Platform|
|password_reset|EMAIL|Reset Your Password|
|payment_success|EMAIL|Payment Successful|
|low_balance_alert|SMS|NULL|

---

# User Signup Flow

## 1. User Service

```java
userRepository.save(user);
```

Publish event:

```java
kafkaTemplate.send(
    "user-created",
    new UserCreatedEvent(
        user.getName(),
        user.getEmail()
    )
);
```

---

## 2. Notification Service

Consumer:

```java
@KafkaListener(topics = "user-created")
public void consume(UserCreatedEvent event) {

    sendNotification(
        "welcome_email",
        event
    );
}
```

---

## 3. Template Lookup

```java
NotificationTemplate template =
      repository.findByTemplateKey(
           "welcome_email"
      );
```

DB returns:

```text
Subject:
Welcome to Our Platform

Body:
Hello {{firstName}},
Welcome to our platform.
```

---

## 4. Replace Variables

Event:

```json
{
  "firstName":"Nanna",
  "email":"abc@gmail.com"
}
```

After replacement:

```text
Hello Nanna,
Welcome to our platform.
```

---

## Password Reset Flow

Topic:

```text
password-reset-requested
```

Event:

```json
{
  "firstName":"Nanna",
  "resetLink":"https://app.com/reset/abc123"
}
```

Template:

```text
Hello {{firstName}}

Click here to reset password:

{{resetLink}}
```

Result:

```text
Hello Nanna

Click here to reset password:

https://app.com/reset/abc123
```

---

# Payment Success Example

Event:

```json
{
  "firstName":"Nanna",
  "amount":"500",
  "transactionId":"TXN123"
}
```

Template:

```text
Hello {{firstName}}

Your payment of ₹{{amount}}
has been processed successfully.

Transaction Id: {{transactionId}}
```

Result:

```text
Hello Nanna

Your payment of ₹500
has been processed successfully.

Transaction Id: TXN123
```

---

# The Real Design

Instead of:

```java
if(topic.equals("user-created")) {
   sendWelcomeEmail();
}

if(topic.equals("payment-success")) {
   sendPaymentEmail();
}
```

Create a generic event.

```java
public class NotificationEvent {

    private String templateKey;

    private String channel;

    private String recipient;

    private Map<String,Object> variables;
}
```

---

# Kafka Message

```json
{
  "templateKey":"payment_success",
  "channel":"EMAIL",
  "recipient":"nanna@gmail.com",
  "variables":{
      "firstName":"Nanna",
      "amount":"500",
      "transactionId":"TXN123"
  }
}
```

Now Notification Service becomes generic.

```java
@KafkaListener(topics="notifications")
public void consume(NotificationEvent event) {

    NotificationTemplate template =
        repository.findByTemplateKey(
            event.getTemplateKey()
        );

    // replace variables

    emailService.send(...);
}
```

No need to create:

```java
sendWelcomeEmail()
sendPasswordResetEmail()
sendPaymentSuccessEmail()
sendRefundEmail()
```

for every notification type.

---

# Enterprise-Level Approach

Most mature systems publish:

```json
{
  "templateKey":"welcome_email",
  "channel":"EMAIL",
  "locale":"en_US",
  "recipient":"abc@gmail.com",
  "variables":{
      "firstName":"Nanna"
  }
}
```

Then the Notification Service:

```text
Read templateKey
       ↓
Fetch template from DB
       ↓
Replace placeholders
       ↓
Send EMAIL/SMS/PUSH
```

This makes the service completely reusable for all 13 template keys you listed and even for future templates without changing code.