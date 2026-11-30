---
notion_page_id: 3f5db6aa-17a8-813c-8a8c-f8895e1971a2
---
Here’s how you’d implement the **notification template lookup** in **Spring Boot using JPA** — clean, modular, and ready for production.

---

## 🧩 Step 1: Entity Class

```java
import jakarta.persistence.*;
import java.time.LocalDateTime;
import java.util.UUID;

@Entity
@Table(
    name = "notification_template",
    uniqueConstraints = {
        @UniqueConstraint(columnNames = {"template_key", "channel", "locale"})
    }
)
public class NotificationTemplate {

    @Id
    @Column(columnDefinition = "BINARY(16)")
    private UUID id;

    @Column(name = "template_key", nullable = false, length = 100)
    private String templateKey;

    @Column(nullable = false, length = 20)
    private String channel;

    @Column(nullable = false, length = 20)
    private String locale;

    @Column(name = "subject_template", length = 500)
    private String subjectTemplate;

    @Column(name = "body_template", columnDefinition = "TEXT", nullable = false)
    private String bodyTemplate;

    @Column(nullable = false)
    private boolean active;

    @Column(nullable = false)
    private int version;

    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;

    // Getters and setters omitted for brevity
}
```

---

## 🧩 Step 2: Repository Interface

```java
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface NotificationTemplateRepository extends JpaRepository<NotificationTemplate, UUID> {

    Optional<NotificationTemplate> findByTemplateKeyAndChannelAndLocaleAndActive(
        String templateKey,
        String channel,
        String locale,
        boolean active
    );
}
```

---

## 🧩 Step 3: Service Layer

```java
import org.springframework.stereotype.Service;
import java.util.Optional;

@Service
public class NotificationTemplateService {

    private final NotificationTemplateRepository repository;

    public NotificationTemplateService(NotificationTemplateRepository repository) {
        this.repository = repository;
    }

    public Optional<NotificationTemplate> getActiveTemplate(String key, String channel, String locale) {
        return repository.findByTemplateKeyAndChannelAndLocaleAndActive(key, channel, locale, true);
    }
}
```

---

## 🧩 Step 4: Usage Example

```java
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/notifications")
public class NotificationController {

    @Autowired
    private NotificationTemplateService templateService;

    @GetMapping("/template")
    public String getTemplate(@RequestParam String key,
                              @RequestParam String channel,
                              @RequestParam String locale) {
        return templateService.getActiveTemplate(key, channel, locale)
                .map(t -> "Subject: " + t.getSubjectTemplate() + "\nBody: " + t.getBodyTemplate())
                .orElse("Template not found");
    }
}
```

---

## ✅ How It Works

1. The controller receives a request (e.g., `/notifications/template?key=password_reset&channel=email&locale=en_US`).
2. The service queries the database using JPA.
3. The repository uses the indexed columns for fast lookup.
4. The template is returned and can be filled with dynamic variables before sending.

---

Would you like me to extend this example to show **how placeholders like `{{link}}` or `{{username}}` are replaced dynamically** before sending the notification?