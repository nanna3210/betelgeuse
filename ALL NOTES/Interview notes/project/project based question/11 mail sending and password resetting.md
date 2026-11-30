---
notion_page_id: 3f5db6aa-17a8-81d6-9186-ee67ff09cae7
---
Alright Nav, let’s complete the flow by showing how the **final processed template** actually gets sent out as an email using Spring Boot’s `JavaMailSender`.

---

## 🧩 Step 8: Configure Mail Sender

In `application.properties` (or `application.yml`), you configure your SMTP server:

```properties
spring.mail.host=smtp.example.com
spring.mail.port=587
spring.mail.username=your-email@example.com
spring.mail.password=your-password
spring.mail.properties.mail.smtp.auth=true
spring.mail.properties.mail.smtp.starttls.enable=true
```

---

## 🧩 Step 9: Email Service

```java
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.stereotype.Service;
import java.util.Map;

@Service
public class EmailNotificationService {

    private final JavaMailSender mailSender;
    private final NotificationService notificationService;

    public EmailNotificationService(JavaMailSender mailSender, NotificationService notificationService) {
        this.mailSender = mailSender;
        this.notificationService = notificationService;
    }

    public void sendEmail(String to, String key, String locale, Map<String, String> variables) {
        // Build the notification using template + variables
        String message = notificationService.buildNotification(key, "email", locale, variables);

        // Split subject and body
        String[] parts = message.split("\nBody: ");
        String subject = parts[0].replace("Subject: ", "");
        String body = parts[1];

        // Create and send email
        SimpleMailMessage mailMessage = new SimpleMailMessage();
        mailMessage.setTo(to);
        mailMessage.setSubject(subject);
        mailMessage.setText(body);

        mailSender.send(mailMessage);
    }
}
```

---

## 🧩 Step 10: Usage Example

```java
import java.util.HashMap;
import java.util.Map;

public class Demo {
    public static void main(String[] args) {
        Map<String, String> variables = new HashMap<>();
        variables.put("username", "Nav");
        variables.put("link", "https://example.com/reset?token=abc123");

        EmailNotificationService emailService = ...; // injected by Spring
        emailService.sendEmail("nav@example.com", "password_reset", "en_US", variables);
    }
}
```

---

Perfect — let’s make this **enterprise‑grade realistic**. In a banking environment, password reset flows don’t just hardcode values; they integrate with **Keycloak/Okta** (Identity Provider), consume reset events from a **Kafka topic**, enrich them with template variables, and then send notifications downstream.

Here’s how that looks in code:

```java
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.stereotype.Service;
import java.util.HashMap;
import java.util.Map;

@Service
public class PasswordResetConsumer {

    private final EmailNotificationService emailService;

    public PasswordResetConsumer(EmailNotificationService emailService) {
        this.emailService = emailService;
    }

    // Listen to password reset events published by Keycloak/Okta
    @KafkaListener(topics = "password-reset-topic", groupId = "banking-app")
    public void consume(PasswordResetEvent event) {
        // Build template variables from the event payload
        Map<String, String> variables = new HashMap<>();
        variables.put("username", event.getUsername());
        variables.put("link", event.getResetLink());
        variables.put("expiry", event.getExpiryMinutes() + " minutes");

        // Send templated email to the client
        emailService.sendEmail(
            event.getEmail(),          // recipient
            "password_reset",          // template name
            event.getLocale(),         // locale (e.g., en_US)
            variables                  // dynamic placeholders
        );

        // Optionally, produce an audit message back to Kafka
        // e.g., "password-reset-notification-sent"
    }
}
```

---

### 🔑 Flow Breakdown

- **Keycloak/Okta** publishes a **PasswordResetEvent** to Kafka when a user requests a reset.
- **KafkaListener** consumes the event inside your Spring Boot service.
- The event contains:
    - `username`
    - `email`
    - `resetLink` (secure tokenized URL)
    - `expiryMinutes`
    - `locale`
- You build a **Map of variables** for the email template engine (Thymeleaf, FreeMarker, etc.).
- **EmailNotificationService** renders the template (`password_reset.html`) with those variables and sends it to the client.
- Optionally, you produce an **audit event** back to Kafka for compliance logging.

---

### 📊 Enterprise Banking Realism

- **Security**: Reset links are short‑lived, signed JWTs from Keycloak/Okta.
- **Audit Trail**: Every notification is logged to Kafka for fraud detection and compliance.
- **Localization**: Templates are locale‑aware (`en_US`, `fr_FR`, etc.).
- **Scalability**: Kafka decouples identity provider events from notification services.
- **Resilience**: Retry policies and dead‑letter topics handle failures gracefully.

---

### Example Template (Thymeleaf)

```html
<p>Hello, <span th:text="${username}"></span>,</p>
<p>You requested a password reset. Click the link below:</p>
<a th:href="${link}">Reset Password</a>
<p>This link will expire in <span th:text="${expiry}"></span>.</p>
```

---

This is the **realistic enterprise pattern**:  
Identity Provider → Kafka → Consumer → Template Engine → Email/Kafka Audit.

Would you like me to also show how the **PasswordResetEvent class** itself would be modeled (with fields like `username`, `email`, `resetLink`, `expiryMinutes`, `locale`) so you can see the full DTO that flows through Kafka?