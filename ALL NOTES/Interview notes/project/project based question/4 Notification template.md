---
notion_page_id: 3f5db6aa-17a8-811b-b182-d358dda8916b
---
The functionality behind that table definition is to **store and manage reusable notification templates** in a structured way, so your application can send consistent messages across different channels (like email, SMS, push) and languages without hardcoding them.

---

## 🎯 Purpose of the Table

- **Centralized storage**: Instead of scattering message text in code, templates live in the database.
- **Multi-channel support**: Same logical message (`template_key`) can exist for different channels (`email`, `sms`, etc.).
- **Localization**: Templates can be customized per `locale` (e.g., English, French).
- **Versioning**: The `version` column allows updates while keeping track of changes.
- **Activation control**: The `active` flag lets you enable/disable templates without deleting them.
- **Auditability**: `created_at` and `updated_at` track when templates were added or modified.

---

## 📊 Example Use Case

Imagine you need to send a **password reset email**:

1. Your app looks up the template by:
    
    - `template_key = "password_reset"`
    - `channel = "email"`
    - `locale = "en_US"`
    - `active = true`
2. The query uses the **index** (`idx_notification_template_lookup`) to quickly find the right template.
    
3. The app retrieves:
    
    - `subject_template = "Reset your password"`
    - `body_template = "Click here to reset: {{link}}"`
4. It fills in dynamic values (like `{{link}}`) and sends the notification.
    

---

## ✅ Why It Was Done

This schema was created to:

- **Avoid duplication** (unique constraint ensures no two templates for the same key/channel/locale).
- **Speed up lookups** (index optimizes queries for active templates).
- **Support scalability** (easy to add new channels/locales without changing code).
- **Enable business flexibility** (non-developers can update templates in DB without redeploying code).

---

In short: **It’s a notification management system** — a way to store, version, and quickly retrieve the right message template for the right channel and language, ensuring consistency and performance.

Would you like me to show you a **sample query + application flow diagram** of how a Spring Boot service would fetch and use this table when sending a notification?

Here’s the **table structure** you asked for, laid out clearly:

---

## 📊 Table: `notification_template`

| Column Name          | Data Type      | Constraints / Purpose                                   |
| -------------------- | -------------- | ------------------------------------------------------- |
| **id**               | `BINARY(16)`   | Primary key, unique identifier (often UUID).            |
| **template_key**     | `VARCHAR(100)` | Logical name of the template (e.g., `"welcome_email"`). |
| **channel**          | `VARCHAR(20)`  | Communication channel (`email`, `sms`, `push`).         |
| **locale**           | `VARCHAR(20)`  | Language/region code (`en_US`, `fr_FR`).                |
| **subject_template** | `VARCHAR(500)` | Subject line (optional, mainly for email).              |
| **body_template**    | `TEXT`         | Message body (HTML, plain text, etc.).                  |
| **active**           | `BOOLEAN`      | Flag to mark if template is in use.                     |
| **version**          | `INT`          | Version number for updates/rollback.                    |
| **created_at**       | `TIMESTAMP`    | When the template was created.                          |
| **updated_at**       | `TIMESTAMP`    | When it was last modified.                              |

---

### Constraints

- **Primary Key**: `id`
- **Unique Constraint**: `(template_key, channel, locale)`  
    → Prevents duplicates for the same template in the same channel and locale.

---

### Index

- **`idx_notification_template_lookup`** on `(template_key, channel, locale, active)`  
    → Optimizes queries when searching for active templates by key, channel, and locale.

---

Here are **10 realistic notification templates** you might see in a Spring Boot + Kafka notification microservice.

| template_key        | channel | locale | subject_template               | body_template                                                                                        |
| ------------------- | ------- | ------ | ------------------------------ | ---------------------------------------------------------------------------------------------------- |
| welcome_email       | EMAIL   | en_US  | Welcome to Our Platform        | Hello {{firstName}}, Welcome to our platform. We are excited to have you onboard.                    |
| welcome_email       | EMAIL   | fr_FR  | Bienvenue sur notre plateforme | Bonjour {{firstName}}, bienvenue sur notre plateforme.                                               |
| password_reset      | EMAIL   | en_US  | Reset Your Password            | Hello {{firstName}}, click {{resetLink}} to reset your password.                                     |
| otp_verification    | SMS     | en_US  | NULL                           | Your OTP is {{otp}}. Valid for 10 minutes.                                                           |
| account_locked      | EMAIL   | en_US  | Account Locked                 | Hello {{firstName}}, your account has been locked after {{attempts}} failed login attempts.          |
| order_created       | EMAIL   | en_US  | Order Confirmation             | Hello {{firstName}}, your order {{orderId}} has been successfully placed.                            |
| order_shipped       | EMAIL   | en_US  | Order Shipped                  | Good news! Your order {{orderId}} has been shipped. Tracking number: {{trackingId}}.                 |
| payment_success     | PUSH    | en_US  | NULL                           | Payment of ${{amount}} received successfully.                                                        |
| payment_failed      | PUSH    | en_US  | NULL                           | Payment of ${{amount}} failed. Please retry.                                                         |
| subscription_expiry | EMAIL   | en_US  | Subscription Expiring Soon     | Dear {{firstName}}, your subscription will expire on {{expiryDate}}. Renew now to continue services. |

---

## Sample SQL Inserts

```sql
INSERT INTO notification_template
(
    id,
    template_key,
    channel,
    locale,
    subject_template,
    body_template,
    active,
    version,
    created_at,
    updated_at
)
VALUES
(
    UUID_TO_BIN(UUID()),
    'welcome_email',
    'EMAIL',
    'en_US',
    'Welcome to Our Platform',
    'Hello {{firstName}}, Welcome to our platform. We are excited to have you onboard.',
    true,
    1,
    NOW(),
    NOW()
);
```

---

## Variables Used Inside Templates

Notice placeholders:

```text
{{firstName}}
{{orderId}}
{{trackingId}}
{{otp}}
{{amount}}
{{expiryDate}}
{{resetLink}}
```

These are replaced dynamically.

Example Kafka event:

```json
{
  "firstName": "Nanna",
  "email": "nanna@gmail.com",
  "orderId": "ORD12345"
}
```

Template:

```text
Hello {{firstName}},
Your order {{orderId}} has been shipped.
```

After replacement:

```text
Hello Nanna,
Your order ORD12345 has been shipped.
```

```java
  
String template =  
"Hello {{firstName}}, Welcome to our platform";  
  
String body =  
template.replace(  
"{{firstName}}",  
event.getFirstName()  
);
```

## Typical Kafka Events → Templates Mapping

|Kafka Topic|template_key|
|---|---|
|user-created|welcome_email|
|password-reset-requested|password_reset|
|otp-generated|otp_verification|
|account-locked|account_locked|
|order-created|order_created|
|order-shipped|order_shipped|
|payment-success|payment_success|
|payment-failed|payment_failed|
|subscription-expiring|subscription_expiry|

---

## What I Would Use in a Real Project

For most enterprise projects, these 10 templates cover the majority of notification use cases:

```text
welcome_email
password_reset
otp_verification
account_locked
order_created
order_shipped
payment_success
payment_failed
subscription_expiry
promotion_campaign
```

Then the Notification Service simply does:

```text
Kafka Event
    ↓
Find template by template_key
    ↓
Replace placeholders
    ↓
Send EMAIL/SMS/PUSH
```

This keeps the notification logic generic and avoids hardcoding message content in Java classes.