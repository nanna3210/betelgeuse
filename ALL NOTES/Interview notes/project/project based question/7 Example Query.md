---
notion_page_id: 3f5db6aa-17a8-817f-9c26-c072f9ee02cb
---
Here’s how a **real SQL query** would look when your Spring Boot service fetches the right template from the `notification_template` table before sending a message:

---

### 🧩 Example Query: Fetch Active Template

```sql
SELECT 
    subject_template, 
    body_template 
FROM 
    notification_template 
WHERE 
    template_key = 'password_reset'
    AND channel = 'email'
    AND locale = 'en_US'
    AND active = TRUE;
```

### 🔍 What Happens

In a **banking application**, the result would usually be a template containing placeholders rather than the final email.

### Database Row

|subject_template|body_template|
|---|---|
|Reset Your Online Banking Password|Dear {{customerName}},We received a request to reset your password for your online banking account.Please click the secure link below:{{resetLink}}This link expires in {{expiryMinutes}} minutes.If you did not request this change, contact customer support immediately.Regards,Security Team|

So the query result might look like:

```text
subject_template:
Reset Your Online Banking Password

body_template:
Dear {{customerName}},

We received a request to reset your password for your online banking account.

Please click the secure link below:
{{resetLink}}

This link expires in {{expiryMinutes}} minutes.

If you did not request this change, contact customer support immediately.

Regards,
Security Team
```

---

## Next Step in Notification Service

The template is not sent directly.

Suppose Kafka event contains:

```json
{
  "templateKey": "password_reset",
  "customerName": "Naba Kishore Dash",
  "resetLink": "https://bank.com/reset/abc123",
  "expiryMinutes": 15,
  "email": "customer@gmail.com"
}
```

The service replaces placeholders:

```java
String body = template.getBodyTemplate()
    .replace("{{customerName}}", event.getCustomerName())
    .replace("{{resetLink}}", event.getResetLink())
    .replace("{{expiryMinutes}}",
             String.valueOf(event.getExpiryMinutes()));
```

Final email becomes:

```text
Subject:
Reset Your Online Banking Password

Body:

Dear Naba Kishore Dash,

We received a request to reset your password for your online banking account.

Please click the secure link below:
https://bank.com/reset/abc123

This link expires in 15 minutes.

If you did not request this change, contact customer support immediately.

Regards,
Security Team
```

---

# What Actually Happens in Large Banks?

The templates are usually more sophisticated.

### subject_template

```text
Important: Password Reset Request for Your Account
```

### body_template

```html
<html>
<body>

<p>Dear {{customerName}},</p>

<p>
A password reset request was initiated for your account ending with
{{maskedAccountNumber}}.
</p>

<p>
Use the secure link below:
</p>

<a href="{{resetLink}}">
Reset Password
</a>

<p>
This link expires in {{expiryMinutes}} minutes.
</p>

<p>
Request Time: {{requestTime}}
</p>

<p>
IP Address: {{ipAddress}}
</p>

<p>
If you did not initiate this request, please contact our fraud prevention team immediately.
</p>

</body>
</html>
```

---

## Typical Variables in Enterprise Banking

```text
{{customerName}}
{{maskedAccountNumber}}
{{resetLink}}
{{expiryMinutes}}
{{requestTime}}
{{ipAddress}}
{{branchName}}
{{supportNumber}}
{{referenceId}}
```

---

## Why Templates Use Placeholders

Imagine 10 million customers.

The bank stores **one template**:

```text
Dear {{customerName}}
```

instead of:

```text
Dear John
Dear David
Dear Sarah
Dear Michael
...
```

The same template is reused for everyone by replacing variables dynamically.

### Interview Answer

For a banking application, that query would typically return a single active password-reset template containing placeholders such as `{{customerName}}`, `{{resetLink}}`, and `{{expiryMinutes}}`. The notification service then substitutes those placeholders with values from the Kafka event before sending the email.

1. The app sends this query to the database.
2. The **index** (`idx_notification_template_lookup`) makes it fast — it filters by `template_key`, `channel`, `locale`, and `active`.
3. The result might look like:
    
    ```
    subject_template: "Reset Your Password"
    body_template: "Click here to reset: {{link}}"
    ```
    
4. The service replaces `{{link}}` with the actual reset URL and sends the email.

---

### 🧠 Other Examples

- For SMS:
    
    ```sql
    SELECT body_template 
    FROM notification_template 
    WHERE template_key = 'payment_success'
      AND channel = 'sms'
      AND locale = 'en_US'
      AND active = TRUE;
    ```
    
    → Returns `"Your payment was successful!"`
    
- For Push Notification:
    
    ```sql
    SELECT body_template 
    FROM notification_template 
    WHERE template_key = 'fraud_alert'
      AND channel = 'push'
      AND locale = 'en_US'
      AND active = TRUE;
    ```
    
    → Returns `"Suspicious activity detected!"`
    

---

✅ **In short:**  
This query pattern lets your application dynamically pick the right template for any event, channel, and language — no hardcoding, no duplication, and instant updates when templates change.

Would you like me to show you how this lookup would be implemented in **Spring Boot JPA or JDBC code** (so you can see the Java side of the flow)?