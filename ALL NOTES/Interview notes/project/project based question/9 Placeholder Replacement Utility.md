---
notion_page_id: 3f5db6aa-17a8-81ab-a5b7-ee16b9757283
---
Perfect — let’s extend the Spring Boot JPA example to show **how placeholders like `{{link}}` or `{{username}}` are replaced dynamically** before sending the notification.

---

## 🧩 Step 5: Placeholder Replacement Utility

We’ll use a simple method that replaces placeholders in the template body with actual values.

```java
import java.util.Map;

public class TemplateProcessor {

    public static String processTemplate(String template, Map<String, String> variables) {
        String result = template;
        for (Map.Entry<String, String> entry : variables.entrySet()) {
            String placeholder = "{{" + entry.getKey() + "}}";
            result = result.replace(placeholder, entry.getValue());
        }
        return result;
    }
}
```

---

## 🧩 Step 6: Service Layer with Replacement

```java
import org.springframework.stereotype.Service;
import java.util.Map;

@Service
public class NotificationService {

    private final NotificationTemplateService templateService;

    public NotificationService(NotificationTemplateService templateService) {
        this.templateService = templateService;
    }

    public String buildNotification(String key, String channel, String locale, Map<String, String> variables) {
        return templateService.getActiveTemplate(key, channel, locale)
                .map(t -> {
                    String subject = t.getSubjectTemplate() != null
                            ? TemplateProcessor.processTemplate(t.getSubjectTemplate(), variables)
                            : "";
                    String body = TemplateProcessor.processTemplate(t.getBodyTemplate(), variables);
                    return "Subject: " + subject + "\nBody: " + body;
                })
                .orElse("Template not found");
    }
}
```

---

## 🧩 Step 7: Example Usage

```java
import java.util.HashMap;
import java.util.Map;

public class Demo {
    public static void main(String[] args) {
        Map<String, String> variables = new HashMap<>();
        variables.put("username", "Nav");
        variables.put("link", "https://example.com/reset?token=abc123");

        // Example call
        NotificationService service = ...; // injected by Spring
        String message = service.buildNotification("password_reset", "email", "en_US", variables);

        System.out.println(message);
    }
}
```

---

## 🧩 Example Output

```
Subject: Reset Your Password
Body: Hello Nav, click here to reset: https://example.com/reset?token=abc123
```

---

✅ **In short:**

- The template is stored in the DB with placeholders (`{{username}}`, `{{link}}`).
- Spring Boot fetches the template via JPA.
- The `TemplateProcessor` replaces placeholders with actual values.
- The final message is ready to send through email, SMS, or push.

---

Would you like me to also show you how this integrates with **Spring Boot’s MailSender** (so the processed template actually gets sent as an email)?