 I confirmed notification-service is still scaffold-only, so I’ll implement Task 1 end-to-end now: DB-backed template model, CRUD APIs, and a
  render-preview API (with {{variable}} replacement) so templates are editable at runtime without redeploy.

• Edited sri bank/services/notification-service/pom.xml (+84 -2)
     1 -<project xmlns="http://maven.apache.org/POM/4.0.0" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
     2 -         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd">
     1 +<project xmlns="http://maven.apache.org/POM/4.0.0"
     2 +         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
     3 +         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
     4      <modelVersion>4.0.0</modelVersion>
     5 +
     6 +    <parent>
     7 +        <groupId>org.springframework.boot</groupId>
     8 +        <artifactId>spring-boot-starter-parent</artifactId>
     9 +        <version>3.4.2</version>
    10 +        <relativePath/>
    11 +    </parent>
    12 +
    13      <groupId>com.sribank</groupId>
       ⋮
    17      <name>notification-service</name>
    18 +    <description>Sri Bank Notification Service</description>
    19 +
    20 +    <properties>
    21 +        <java.version>17</java.version>
    22 +        <spring-cloud.version>2024.0.0</spring-cloud.version>
    23 +    </properties>
    24 +
    25 +    <dependencyManagement>
    26 +        <dependencies>
    27 +            <dependency>
    28 +                <groupId>org.springframework.cloud</groupId>
    29 +                <artifactId>spring-cloud-dependencies</artifactId>
    30 +                <version>${spring-cloud.version}</version>
    31 +                <type>pom</type>
    32 +                <scope>import</scope>
    33 +            </dependency>
    34 +        </dependencies>
    35 +    </dependencyManagement>
    36 +
    37 +    <dependencies>
    38 +        <dependency>
    39 +            <groupId>org.springframework.boot</groupId>
    40 +            <artifactId>spring-boot-starter-web</artifactId>
    41 +        </dependency>
    42 +        <dependency>
    43 +            <groupId>org.springframework.boot</groupId>
    44 +            <artifactId>spring-boot-starter-validation</artifactId>
    45 +        </dependency>
    46 +        <dependency>
    47 +            <groupId>org.springframework.boot</groupId>
    48 +            <artifactId>spring-boot-starter-data-jpa</artifactId>
    49 +        </dependency>
    50 +        <dependency>
    51 +            <groupId>org.springframework.boot</groupId>
    52 +            <artifactId>spring-boot-starter-actuator</artifactId>
    53 +        </dependency>
    54 +        <dependency>
    55 +            <groupId>org.springframework.cloud</groupId>
    56 +            <artifactId>spring-cloud-starter-config</artifactId>
    57 +        </dependency>
    58 +        <dependency>
    59 +            <groupId>com.mysql</groupId>
    60 +            <artifactId>mysql-connector-j</artifactId>
    61 +            <scope>runtime</scope>
    62 +        </dependency>
    63 +        <dependency>
    64 +            <groupId>org.flywaydb</groupId>
    65 +            <artifactId>flyway-core</artifactId>
    66 +        </dependency>
    67 +        <dependency>
    68 +            <groupId>org.flywaydb</groupId>
    69 +            <artifactId>flyway-mysql</artifactId>
    70 +        </dependency>
    71 +        <dependency>
    72 +            <groupId>org.springframework.boot</groupId>
    73 +            <artifactId>spring-boot-starter-test</artifactId>
    74 +            <scope>test</scope>
    75 +        </dependency>
    76 +        <dependency>
    77 +            <groupId>com.h2database</groupId>
    78 +            <artifactId>h2</artifactId>
    79 +            <scope>test</scope>
    80 +        </dependency>
    81 +    </dependencies>
    82 +
    83 +    <build>
    84 +        <plugins>
    85 +            <plugin>
    86 +                <groupId>org.springframework.boot</groupId>
    87 +                <artifactId>spring-boot-maven-plugin</artifactId>
    88 +            </plugin>
    89 +        </plugins>
    90 +    </build>
    91  </project>

• Edited sri bank/services/notification-service/src/main/resources/application.yml (+28 -2)
     1  server:
     2 -  port: 0
     2 +  port: ${NOTIFICATION_PORT:8089}
     3
       ⋮
     5    application:
     6 -    name: notification-service
     6 +    name: notification-service
     7 +  profiles:
     8 +    active: ${SPRING_PROFILES_ACTIVE:dev}
     9 +  config:
    10 +    import: "optional:configserver:${CONFIG_SERVER_URL:http://localhost:8888}"
    11 +  datasource:
    12 +    url: ${NOTIFICATION_DB_URL:jdbc:mysql://localhost:3306/sribank_notification?createDatabaseIfNotExist=true&useSSL=false&allowPublicKe
        yRetrieval=true&serverTimezone=UTC}
    13 +    username: ${NOTIFICATION_DB_USERNAME:root}
    14 +    password: ${NOTIFICATION_DB_PASSWORD:nanna32100}
    15 +    driver-class-name: com.mysql.cj.jdbc.Driver
    16 +  jpa:
    17 +    hibernate:
    18 +      ddl-auto: validate
    19 +    properties:
    20 +      hibernate:
    21 +        dialect: org.hibernate.dialect.MySQL8Dialect
    22 +        format_sql: true
    23 +    open-in-view: false
    24 +  flyway:
    25 +    enabled: true
    26 +    locations: classpath:db/migration
    27 +
    28 +management:
    29 +  endpoints:
    30 +    web:
    31 +      exposure:
    32 +        include: health,info

• Edited sri bank/services/notification-service/src/main/resources/db/migration/V1__init.sql (+16 -1)
     1 --- Initial migration placeholder
     1 +CREATE TABLE notification_template (
     2 +    id BINARY(16) NOT NULL PRIMARY KEY,
     3 +    template_key VARCHAR(100) NOT NULL,
     4 +    channel VARCHAR(20) NOT NULL,
     5 +    locale VARCHAR(20) NOT NULL,
     6 +    subject_template VARCHAR(500) NULL,
     7 +    body_template TEXT NOT NULL,
     8 +    active BOOLEAN NOT NULL,
     9 +    version INT NOT NULL,
    10 +    created_at TIMESTAMP NOT NULL,
    11 +    updated_at TIMESTAMP NOT NULL,
    12 +    CONSTRAINT uk_notification_template_key_channel_locale UNIQUE (template_key, channel, locale)
    13 +);
    14 +
    15 +CREATE INDEX idx_notification_template_lookup
    16 +    ON notification_template (template_key, channel, locale, active);

─ Worked for 1m 23s ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

• Schema and base config are done. I’m now adding the full Java implementation for template CRUD + render preview endpoints.

• Edited 28 files (+938 -0)
  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/NotificationServiceApplication.java (+13 -0)
     1 +package com.sribank.notificationservice;
     2 +
     3 +import org.springframework.boot.SpringApplication;
     4 +import org.springframework.boot.autoconfigure.SpringBootApplication;
     5 +
     6 +@SpringBootApplication
     7 +public class NotificationServiceApplication {
     8 +
     9 +    public static void main(String[] args) {
    10 +        SpringApplication.run(NotificationServiceApplication.class, args);
    11 +    }
    12 +}
    13 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/application/command/CreateTemplateCommand.java (+12 -0)
     1 +package com.sribank.notificationservice.application.command;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +
     5 +public record CreateTemplateCommand(String templateKey,
     6 +                                    NotificationChannel channel,
     7 +                                    String locale,
     8 +                                    String subjectTemplate,
     9 +                                    String bodyTemplate,
    10 +                                    boolean active) {
    11 +}
    12 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/application/command/RenderTemplateCommand.java (+12 -0)
     1 +package com.sribank.notificationservice.application.command;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +
     5 +import java.util.Map;
     6 +
     7 +public record RenderTemplateCommand(String templateKey,
     8 +                                    NotificationChannel channel,
     9 +                                    String locale,
    10 +                                    Map<String, String> variables) {
    11 +}
    12 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/application/command/UpdateTemplateCommand.java (+10 -0)
     1 +package com.sribank.notificationservice.application.command;
     2 +
     3 +import java.util.UUID;
     4 +
     5 +public record UpdateTemplateCommand(UUID id,
     6 +                                    String subjectTemplate,
     7 +                                    String bodyTemplate,
     8 +                                    Boolean active) {
     9 +}
    10 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/application/dto/NotificationTemplateDetails.java (+19
-0)
     1 +package com.sribank.notificationservice.application.dto;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +
     5 +import java.time.Instant;
     6 +import java.util.UUID;
     7 +
     8 +public record NotificationTemplateDetails(UUID id,
     9 +                                          String templateKey,
    10 +                                          NotificationChannel channel,
    11 +                                          String locale,
    12 +                                          String subjectTemplate,
    13 +                                          String bodyTemplate,
    14 +                                          boolean active,
    15 +                                          int version,
    16 +                                          Instant createdAt,
    17 +                                          Instant updatedAt) {
    18 +}
    19 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/application/dto/RenderedNotification.java (+5 -0)
    1 +package com.sribank.notificationservice.application.dto;
    2 +
    3 +public record RenderedNotification(String subject, String body) {
    4 +}
    5 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/application/service/TemplateRenderer.java (+29 -0)
     1 +package com.sribank.notificationservice.application.service;
     2 +
     3 +import org.springframework.stereotype.Component;
     4 +
     5 +import java.util.Map;
     6 +import java.util.regex.Matcher;
     7 +import java.util.regex.Pattern;
     8 +
     9 +@Component
    10 +public class TemplateRenderer {
    11 +    private static final Pattern PLACEHOLDER = Pattern.compile("\\{\\{\\s*([a-zA-Z0-9_.-]+)\\s*}}");
    12 +
    13 +    public String render(String template, Map<String, String> variables) {
    14 +        if (template == null) {
    15 +            return null;
    16 +        }
    17 +
    18 +        Matcher matcher = PLACEHOLDER.matcher(template);
    19 +        StringBuilder rendered = new StringBuilder();
    20 +        while (matcher.find()) {
    21 +            String key = matcher.group(1);
    22 +            String value = variables.getOrDefault(key, matcher.group(0));
    23 +            matcher.appendReplacement(rendered, Matcher.quoteReplacement(value));
    24 +        }
    25 +        matcher.appendTail(rendered);
    26 +        return rendered.toString();
    27 +    }
    28 +}
    29 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/application/usecase/CreateTemplateUseCase.java (+66 -0)
     1 +package com.sribank.notificationservice.application.usecase;
     2 +
     3 +import com.sribank.notificationservice.application.command.CreateTemplateCommand;
     4 +import com.sribank.notificationservice.application.dto.NotificationTemplateDetails;
     5 +import com.sribank.notificationservice.domain.exception.TemplateAlreadyExistsException;
     6 +import com.sribank.notificationservice.domain.model.NotificationTemplate;
     7 +import com.sribank.notificationservice.domain.repository.NotificationTemplateRepository;
     8 +import org.springframework.stereotype.Service;
     9 +import org.springframework.transaction.annotation.Transactional;
    10 +
    11 +import java.time.Instant;
    12 +import java.util.Locale;
    13 +import java.util.UUID;
    14 +
    15 +@Service
    16 +public class CreateTemplateUseCase {
    17 +
    18 +    private final NotificationTemplateRepository templateRepository;
    19 +
    20 +    public CreateTemplateUseCase(NotificationTemplateRepository templateRepository) {
    21 +        this.templateRepository = templateRepository;
    22 +    }
    23 +
    24 +    @Transactional
    25 +    public NotificationTemplateDetails execute(CreateTemplateCommand command) {
    26 +        String normalizedLocale = command.locale().toLowerCase(Locale.ROOT);
    27 +        templateRepository.findByTemplateKeyAndChannelAndLocale(command.templateKey(), command.channel(),
    28 +                        normalizedLocale)
    29 +                .ifPresent(existing -> {
    30 +                    throw new TemplateAlreadyExistsException(command.templateKey(), command.channel().name(),
    31 +                            normalizedLocale);
    32 +                });
    33 +
    34 +        Instant now = Instant.now();
    35 +        NotificationTemplate template = new NotificationTemplate(
    36 +                UUID.randomUUID(),
    37 +                command.templateKey(),
    38 +                command.channel(),
    39 +                normalizedLocale,
    40 +                command.subjectTemplate(),
    41 +                command.bodyTemplate(),
    42 +                command.active(),
    43 +                1,
    44 +                now,
    45 +                now
    46 +        );
    47 +        NotificationTemplate created = templateRepository.save(template);
    48 +        return toDetails(created);
    49 +    }
    50 +
    51 +    private NotificationTemplateDetails toDetails(NotificationTemplate template) {
    52 +        return new NotificationTemplateDetails(
    53 +                template.getId(),
    54 +                template.getTemplateKey(),
    55 +                template.getChannel(),
    56 +                template.getLocale(),
    57 +                template.getSubjectTemplate(),
    58 +                template.getBodyTemplate(),
    59 +                template.isActive(),
    60 +                template.getVersion(),
    61 +                template.getCreatedAt(),
    62 +                template.getUpdatedAt()
    63 +        );
    64 +    }
    65 +}
    66 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/application/usecase/GetTemplateUseCase.java (+43 -0)
     1 +package com.sribank.notificationservice.application.usecase;
     2 +
     3 +import com.sribank.notificationservice.application.dto.NotificationTemplateDetails;
     4 +import com.sribank.notificationservice.domain.exception.TemplateNotFoundException;
     5 +import com.sribank.notificationservice.domain.model.NotificationTemplate;
     6 +import com.sribank.notificationservice.domain.repository.NotificationTemplateRepository;
     7 +import org.springframework.stereotype.Service;
     8 +import org.springframework.transaction.annotation.Transactional;
     9 +
    10 +import java.util.UUID;
    11 +
    12 +@Service
    13 +public class GetTemplateUseCase {
    14 +
    15 +    private final NotificationTemplateRepository templateRepository;
    16 +
    17 +    public GetTemplateUseCase(NotificationTemplateRepository templateRepository) {
    18 +        this.templateRepository = templateRepository;
    19 +    }
    20 +
    21 +    @Transactional(readOnly = true)
    22 +    public NotificationTemplateDetails execute(UUID templateId) {
    23 +        NotificationTemplate template = templateRepository.findById(templateId)
    24 +                .orElseThrow(() -> new TemplateNotFoundException(templateId));
    25 +        return toDetails(template);
    26 +    }
    27 +
    28 +    private NotificationTemplateDetails toDetails(NotificationTemplate template) {
    29 +        return new NotificationTemplateDetails(
    30 +                template.getId(),
    31 +                template.getTemplateKey(),
    32 +                template.getChannel(),
    33 +                template.getLocale(),
    34 +                template.getSubjectTemplate(),
    35 +                template.getBodyTemplate(),
    36 +                template.isActive(),
    37 +                template.getVersion(),
    38 +                template.getCreatedAt(),
    39 +                template.getUpdatedAt()
    40 +        );
    41 +    }
    42 +}
    43 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/application/usecase/ListTemplatesUseCase.java (+48 -0)
     1 +package com.sribank.notificationservice.application.usecase;
     2 +
     3 +import com.sribank.notificationservice.application.dto.NotificationTemplateDetails;
     4 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     5 +import com.sribank.notificationservice.domain.model.NotificationTemplate;
     6 +import com.sribank.notificationservice.domain.repository.NotificationTemplateRepository;
     7 +import org.springframework.stereotype.Service;
     8 +import org.springframework.transaction.annotation.Transactional;
     9 +
    10 +import java.util.List;
    11 +import java.util.Locale;
    12 +
    13 +@Service
    14 +public class ListTemplatesUseCase {
    15 +
    16 +    private final NotificationTemplateRepository templateRepository;
    17 +
    18 +    public ListTemplatesUseCase(NotificationTemplateRepository templateRepository) {
    19 +        this.templateRepository = templateRepository;
    20 +    }
    21 +
    22 +    @Transactional(readOnly = true)
    23 +    public List<NotificationTemplateDetails> execute(String templateKey, NotificationChannel channel, String locale) {
    24 +        String normalizedLocale = locale == null ? null : locale.toLowerCase(Locale.ROOT);
    25 +        return templateRepository.findAll().stream()
    26 +                .filter(template -> templateKey == null || template.getTemplateKey().equals(templateKey))
    27 +                .filter(template -> channel == null || template.getChannel() == channel)
    28 +                .filter(template -> normalizedLocale == null || template.getLocale().equals(normalizedLocale))
    29 +                .map(this::toDetails)
    30 +                .toList();
    31 +    }
    32 +
    33 +    private NotificationTemplateDetails toDetails(NotificationTemplate template) {
    34 +        return new NotificationTemplateDetails(
    35 +                template.getId(),
    36 +                template.getTemplateKey(),
    37 +                template.getChannel(),
    38 +                template.getLocale(),
    39 +                template.getSubjectTemplate(),
    40 +                template.getBodyTemplate(),
    41 +                template.isActive(),
    42 +                template.getVersion(),
    43 +                template.getCreatedAt(),
    44 +                template.getUpdatedAt()
    45 +        );
    46 +    }
    47 +}
    48 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/application/usecase/RenderTemplateUseCase.java (+38 -0)
     1 +package com.sribank.notificationservice.application.usecase;
     2 +
     3 +import com.sribank.notificationservice.application.command.RenderTemplateCommand;
     4 +import com.sribank.notificationservice.application.dto.RenderedNotification;
     5 +import com.sribank.notificationservice.application.service.TemplateRenderer;
     6 +import com.sribank.notificationservice.domain.exception.TemplateNotFoundException;
     7 +import com.sribank.notificationservice.domain.model.NotificationTemplate;
     8 +import com.sribank.notificationservice.domain.repository.NotificationTemplateRepository;
     9 +import org.springframework.stereotype.Service;
    10 +import org.springframework.transaction.annotation.Transactional;
    11 +
    12 +import java.util.Locale;
    13 +
    14 +@Service
    15 +public class RenderTemplateUseCase {
    16 +
    17 +    private final NotificationTemplateRepository templateRepository;
    18 +    private final TemplateRenderer templateRenderer;
    19 +
    20 +    public RenderTemplateUseCase(NotificationTemplateRepository templateRepository, TemplateRenderer templateRenderer) {
    21 +        this.templateRepository = templateRepository;
    22 +        this.templateRenderer = templateRenderer;
    23 +    }
    24 +
    25 +    @Transactional(readOnly = true)
    26 +    public RenderedNotification execute(RenderTemplateCommand command) {
    27 +        String normalizedLocale = command.locale().toLowerCase(Locale.ROOT);
    28 +        NotificationTemplate template = templateRepository
    29 +                .findByTemplateKeyAndChannelAndLocale(command.templateKey(), command.channel(), normalizedLocale)
    30 +                .filter(NotificationTemplate::isActive)
    31 +                .orElseThrow(() -> new TemplateNotFoundException(command.templateKey()));
    32 +
    33 +        String subject = templateRenderer.render(template.getSubjectTemplate(), command.variables());
    34 +        String body = templateRenderer.render(template.getBodyTemplate(), command.variables());
    35 +        return new RenderedNotification(subject, body);
    36 +    }
    37 +}
    38 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/application/usecase/UpdateTemplateUseCase.java (+59 -0)
     1 +package com.sribank.notificationservice.application.usecase;
     2 +
     3 +import com.sribank.notificationservice.application.command.UpdateTemplateCommand;
     4 +import com.sribank.notificationservice.application.dto.NotificationTemplateDetails;
     5 +import com.sribank.notificationservice.domain.exception.TemplateNotFoundException;
     6 +import com.sribank.notificationservice.domain.model.NotificationTemplate;
     7 +import com.sribank.notificationservice.domain.repository.NotificationTemplateRepository;
     8 +import org.springframework.stereotype.Service;
     9 +import org.springframework.transaction.annotation.Transactional;
    10 +
    11 +import java.time.Instant;
    12 +
    13 +@Service
    14 +public class UpdateTemplateUseCase {
    15 +
    16 +    private final NotificationTemplateRepository templateRepository;
    17 +
    18 +    public UpdateTemplateUseCase(NotificationTemplateRepository templateRepository) {
    19 +        this.templateRepository = templateRepository;
    20 +    }
    21 +
    22 +    @Transactional
    23 +    public NotificationTemplateDetails execute(UpdateTemplateCommand command) {
    24 +        NotificationTemplate existing = templateRepository.findById(command.id())
    25 +                .orElseThrow(() -> new TemplateNotFoundException(command.id()));
    26 +
    27 +        NotificationTemplate updated = new NotificationTemplate(
    28 +                existing.getId(),
    29 +                existing.getTemplateKey(),
    30 +                existing.getChannel(),
    31 +                existing.getLocale(),
    32 +                command.subjectTemplate() != null ? command.subjectTemplate() : existing.getSubjectTemplate(),
    33 +                command.bodyTemplate() != null ? command.bodyTemplate() : existing.getBodyTemplate(),
    34 +                command.active() != null ? command.active() : existing.isActive(),
    35 +                existing.getVersion() + 1,
    36 +                existing.getCreatedAt(),
    37 +                Instant.now()
    38 +        );
    39 +
    40 +        NotificationTemplate saved = templateRepository.save(updated);
    41 +        return toDetails(saved);
    42 +    }
    43 +
    44 +    private NotificationTemplateDetails toDetails(NotificationTemplate template) {
    45 +        return new NotificationTemplateDetails(
    46 +                template.getId(),
    47 +                template.getTemplateKey(),
    48 +                template.getChannel(),
    49 +                template.getLocale(),
    50 +                template.getSubjectTemplate(),
    51 +                template.getBodyTemplate(),
    52 +                template.isActive(),
    53 +                template.getVersion(),
    54 +                template.getCreatedAt(),
    55 +                template.getUpdatedAt()
    56 +        );
    57 +    }
    58 +}
    59 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/domain/exception/TemplateAlreadyExistsException.java
(+8 -0)
    1 +package com.sribank.notificationservice.domain.exception;
    2 +
    3 +public class TemplateAlreadyExistsException extends RuntimeException {
    4 +    public TemplateAlreadyExistsException(String templateKey, String channel, String locale) {
    5 +        super("Template already exists for key=" + templateKey + ", channel=" + channel + ", locale=" + locale);
    6 +    }
    7 +}
    8 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/domain/exception/TemplateNotFoundException.java (+14
-0)
     1 +package com.sribank.notificationservice.domain.exception;
     2 +
     3 +import java.util.UUID;
     4 +
     5 +public class TemplateNotFoundException extends RuntimeException {
     6 +    public TemplateNotFoundException(UUID templateId) {
     7 +        super("Template not found: " + templateId);
     8 +    }
     9 +
    10 +    public TemplateNotFoundException(String templateKey) {
    11 +        super("Template not found for key: " + templateKey);
    12 +    }
    13 +}
    14 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/domain/model/NotificationChannel.java (+8 -0)
    1 +package com.sribank.notificationservice.domain.model;
    2 +
    3 +public enum NotificationChannel {
    4 +    EMAIL,
    5 +    SMS,
    6 +    PUSH
    7 +}
    8 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/domain/model/NotificationTemplate.java (+73 -0)
     1 +package com.sribank.notificationservice.domain.model;
     2 +
     3 +import java.time.Instant;
     4 +import java.util.UUID;
     5 +
     6 +public class NotificationTemplate {
     7 +    private final UUID id;
     8 +    private final String templateKey;
     9 +    private final NotificationChannel channel;
    10 +    private final String locale;
    11 +    private final String subjectTemplate;
    12 +    private final String bodyTemplate;
    13 +    private final boolean active;
    14 +    private final int version;
    15 +    private final Instant createdAt;
    16 +    private final Instant updatedAt;
    17 +
    18 +    public NotificationTemplate(UUID id, String templateKey, NotificationChannel channel, String locale,
    19 +                                String subjectTemplate, String bodyTemplate, boolean active, int version,
    20 +                                Instant createdAt, Instant updatedAt) {
    21 +        this.id = id;
    22 +        this.templateKey = templateKey;
    23 +        this.channel = channel;
    24 +        this.locale = locale;
    25 +        this.subjectTemplate = subjectTemplate;
    26 +        this.bodyTemplate = bodyTemplate;
    27 +        this.active = active;
    28 +        this.version = version;
    29 +        this.createdAt = createdAt;
    30 +        this.updatedAt = updatedAt;
    31 +    }
    32 +
    33 +    public UUID getId() {
    34 +        return id;
    35 +    }
    36 +
    37 +    public String getTemplateKey() {
    38 +        return templateKey;
    39 +    }
    40 +
    41 +    public NotificationChannel getChannel() {
    42 +        return channel;
    43 +    }
    44 +
    45 +    public String getLocale() {
    46 +        return locale;
    47 +    }
    48 +
    49 +    public String getSubjectTemplate() {
    50 +        return subjectTemplate;
    51 +    }
    52 +
    53 +    public String getBodyTemplate() {
    54 +        return bodyTemplate;
    55 +    }
    56 +
    57 +    public boolean isActive() {
    58 +        return active;
    59 +    }
    60 +
    61 +    public int getVersion() {
    62 +        return version;
    63 +    }
    64 +
    65 +    public Instant getCreatedAt() {
    66 +        return createdAt;
    67 +    }
    68 +
    69 +    public Instant getUpdatedAt() {
    70 +        return updatedAt;
    71 +    }
    72 +}
    73 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/domain/repository/NotificationTemplateRepository.java
(+20 -0)
     1 +package com.sribank.notificationservice.domain.repository;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +import com.sribank.notificationservice.domain.model.NotificationTemplate;
     5 +
     6 +import java.util.List;
     7 +import java.util.Optional;
     8 +import java.util.UUID;
     9 +
    10 +public interface NotificationTemplateRepository {
    11 +    NotificationTemplate save(NotificationTemplate template);
    12 +
    13 +    Optional<NotificationTemplate> findById(UUID id);
    14 +
    15 +    Optional<NotificationTemplate> findByTemplateKeyAndChannelAndLocale(String templateKey, NotificationChannel channel,
    16 +                                                                         String locale);
    17 +
    18 +    List<NotificationTemplate> findAll();
    19 +}
    20 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/infrastructure/persistence/entity/
NotificationTemplateEntity.java (+136 -0)
      1 +package com.sribank.notificationservice.infrastructure.persistence.entity;
      2 +
      3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
      4 +import jakarta.persistence.Column;
      5 +import jakarta.persistence.Entity;
      6 +import jakarta.persistence.EnumType;
      7 +import jakarta.persistence.Enumerated;
      8 +import jakarta.persistence.Id;
      9 +import jakarta.persistence.Lob;
     10 +import jakarta.persistence.Table;
     11 +import jakarta.persistence.UniqueConstraint;
     12 +
     13 +import java.time.Instant;
     14 +import java.util.UUID;
     15 +
     16 +@Entity
     17 +@Table(name = "notification_template", uniqueConstraints = {
     18 +        @UniqueConstraint(name = "uk_notification_template_key_channel_locale", columnNames = {
     19 +                "template_key", "channel", "locale"
     20 +        })
     21 +})
     22 +public class NotificationTemplateEntity {
     23 +    @Id
     24 +    @Column(nullable = false)
     25 +    private UUID id;
     26 +
     27 +    @Column(name = "template_key", nullable = false, length = 100)
     28 +    private String templateKey;
     29 +
     30 +    @Enumerated(EnumType.STRING)
     31 +    @Column(nullable = false, length = 20)
     32 +    private NotificationChannel channel;
     33 +
     34 +    @Column(nullable = false, length = 20)
     35 +    private String locale;
     36 +
     37 +    @Column(name = "subject_template", length = 500)
     38 +    private String subjectTemplate;
     39 +
     40 +    @Lob
     41 +    @Column(name = "body_template", nullable = false)
     42 +    private String bodyTemplate;
     43 +
     44 +    @Column(nullable = false)
     45 +    private boolean active;
     46 +
     47 +    @Column(nullable = false)
     48 +    private int version;
     49 +
     50 +    @Column(name = "created_at", nullable = false)
     51 +    private Instant createdAt;
     52 +
     53 +    @Column(name = "updated_at", nullable = false)
     54 +    private Instant updatedAt;
     55 +
     56 +    public UUID getId() {
     57 +        return id;
     58 +    }
     59 +
     60 +    public void setId(UUID id) {
     61 +        this.id = id;
     62 +    }
     63 +
     64 +    public String getTemplateKey() {
     65 +        return templateKey;
     66 +    }
     67 +
     68 +    public void setTemplateKey(String templateKey) {
     69 +        this.templateKey = templateKey;
     70 +    }
     71 +
     72 +    public NotificationChannel getChannel() {
     73 +        return channel;
     74 +    }
     75 +
     76 +    public void setChannel(NotificationChannel channel) {
     77 +        this.channel = channel;
     78 +    }
     79 +
     80 +    public String getLocale() {
     81 +        return locale;
     82 +    }
     83 +
     84 +    public void setLocale(String locale) {
     85 +        this.locale = locale;
     86 +    }
     87 +
     88 +    public String getSubjectTemplate() {
     89 +        return subjectTemplate;
     90 +    }
     91 +
     92 +    public void setSubjectTemplate(String subjectTemplate) {
     93 +        this.subjectTemplate = subjectTemplate;
     94 +    }
     95 +
     96 +    public String getBodyTemplate() {
     97 +        return bodyTemplate;
     98 +    }
     99 +
    100 +    public void setBodyTemplate(String bodyTemplate) {
    101 +        this.bodyTemplate = bodyTemplate;
    102 +    }
    103 +
    104 +    public boolean isActive() {
    105 +        return active;
    106 +    }
    107 +
    108 +    public void setActive(boolean active) {
    109 +        this.active = active;
    110 +    }
    111 +
    112 +    public int getVersion() {
    113 +        return version;
    114 +    }
    115 +
    116 +    public void setVersion(int version) {
    117 +        this.version = version;
    118 +    }
    119 +
    120 +    public Instant getCreatedAt() {
    121 +        return createdAt;
    122 +    }
    123 +
    124 +    public void setCreatedAt(Instant createdAt) {
    125 +        this.createdAt = createdAt;
    126 +    }
    127 +
    128 +    public Instant getUpdatedAt() {
    129 +        return updatedAt;
    130 +    }
    131 +
    132 +    public void setUpdatedAt(Instant updatedAt) {
    133 +        this.updatedAt = updatedAt;
    134 +    }
    135 +}
    136 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/infrastructure/persistence/repository/
JpaNotificationTemplateRepositoryAdapter.java (+72 -0)
     1 +package com.sribank.notificationservice.infrastructure.persistence.repository;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationTemplate;
     4 +import com.sribank.notificationservice.domain.repository.NotificationTemplateRepository;
     5 +import com.sribank.notificationservice.infrastructure.persistence.entity.NotificationTemplateEntity;
     6 +import org.springframework.stereotype.Repository;
     7 +
     8 +import java.util.List;
     9 +import java.util.Optional;
    10 +import java.util.UUID;
    11 +
    12 +@Repository
    13 +public class JpaNotificationTemplateRepositoryAdapter implements NotificationTemplateRepository {
    14 +
    15 +    private final SpringDataNotificationTemplateRepository springDataRepository;
    16 +
    17 +    public JpaNotificationTemplateRepositoryAdapter(SpringDataNotificationTemplateRepository springDataRepository) {
    18 +        this.springDataRepository = springDataRepository;
    19 +    }
    20 +
    21 +    @Override
    22 +    public NotificationTemplate save(NotificationTemplate template) {
    23 +        NotificationTemplateEntity saved = springDataRepository.save(toEntity(template));
    24 +        return toDomain(saved);
    25 +    }
    26 +
    27 +    @Override
    28 +    public Optional<NotificationTemplate> findById(UUID id) {
    29 +        return springDataRepository.findById(id).map(this::toDomain);
    30 +    }
    31 +
    32 +    @Override
    33 +    public Optional<NotificationTemplate> findByTemplateKeyAndChannelAndLocale(String templateKey, com.sribank.notificationservice.domai
        n.model.NotificationChannel channel, String locale) {
    34 +        return springDataRepository.findByTemplateKeyAndChannelAndLocale(templateKey, channel, locale).map(this::toDomain);
    35 +    }
    36 +
    37 +    @Override
    38 +    public List<NotificationTemplate> findAll() {
    39 +        return springDataRepository.findAll().stream().map(this::toDomain).toList();
    40 +    }
    41 +
    42 +    private NotificationTemplateEntity toEntity(NotificationTemplate template) {
    43 +        NotificationTemplateEntity entity = new NotificationTemplateEntity();
    44 +        entity.setId(template.getId());
    45 +        entity.setTemplateKey(template.getTemplateKey());
    46 +        entity.setChannel(template.getChannel());
    47 +        entity.setLocale(template.getLocale());
    48 +        entity.setSubjectTemplate(template.getSubjectTemplate());
    49 +        entity.setBodyTemplate(template.getBodyTemplate());
    50 +        entity.setActive(template.isActive());
    51 +        entity.setVersion(template.getVersion());
    52 +        entity.setCreatedAt(template.getCreatedAt());
    53 +        entity.setUpdatedAt(template.getUpdatedAt());
    54 +        return entity;
    55 +    }
    56 +
    57 +    private NotificationTemplate toDomain(NotificationTemplateEntity entity) {
    58 +        return new NotificationTemplate(
    59 +                entity.getId(),
    60 +                entity.getTemplateKey(),
    61 +                entity.getChannel(),
    62 +                entity.getLocale(),
    63 +                entity.getSubjectTemplate(),
    64 +                entity.getBodyTemplate(),
    65 +                entity.isActive(),
    66 +                entity.getVersion(),
    67 +                entity.getCreatedAt(),
    68 +                entity.getUpdatedAt()
    69 +        );
    70 +    }
    71 +}
    72 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/infrastructure/persistence/repository/
SpringDataNotificationTemplateRepository.java (+15 -0)
     1 +package com.sribank.notificationservice.infrastructure.persistence.repository;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +import com.sribank.notificationservice.infrastructure.persistence.entity.NotificationTemplateEntity;
     5 +import org.springframework.data.jpa.repository.JpaRepository;
     6 +
     7 +import java.util.Optional;
     8 +import java.util.UUID;
     9 +
    10 +public interface SpringDataNotificationTemplateRepository extends JpaRepository<NotificationTemplateEntity, UUID> {
    11 +    Optional<NotificationTemplateEntity> findByTemplateKeyAndChannelAndLocale(String templateKey,
    12 +                                                                               NotificationChannel channel,
    13 +                                                                               String locale);
    14 +}
    15 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/GlobalExceptionHandler.java (+38 -0)
     1 +package com.sribank.notificationservice.interfaces.rest;
     2 +
     3 +import com.sribank.notificationservice.domain.exception.TemplateAlreadyExistsException;
     4 +import com.sribank.notificationservice.domain.exception.TemplateNotFoundException;
     5 +import com.sribank.notificationservice.interfaces.rest.response.ApiErrorResponse;
     6 +import jakarta.validation.ConstraintViolationException;
     7 +import org.springframework.http.HttpStatus;
     8 +import org.springframework.http.ResponseEntity;
     9 +import org.springframework.web.bind.MethodArgumentNotValidException;
    10 +import org.springframework.web.bind.annotation.ExceptionHandler;
    11 +import org.springframework.web.bind.annotation.RestControllerAdvice;
    12 +
    13 +import java.time.Instant;
    14 +
    15 +@RestControllerAdvice
    16 +public class GlobalExceptionHandler {
    17 +
    18 +    @ExceptionHandler(TemplateNotFoundException.class)
    19 +    public ResponseEntity<ApiErrorResponse> handleTemplateNotFound(TemplateNotFoundException exception) {
    20 +        return build(HttpStatus.NOT_FOUND, "NOTIFICATION_TEMPLATE_NOT_FOUND", exception.getMessage());
    21 +    }
    22 +
    23 +    @ExceptionHandler(TemplateAlreadyExistsException.class)
    24 +    public ResponseEntity<ApiErrorResponse> handleTemplateAlreadyExists(TemplateAlreadyExistsException exception) {
    25 +        return build(HttpStatus.CONFLICT, "NOTIFICATION_TEMPLATE_ALREADY_EXISTS", exception.getMessage());
    26 +    }
    27 +
    28 +    @ExceptionHandler({MethodArgumentNotValidException.class, ConstraintViolationException.class,
    29 +            IllegalArgumentException.class})
    30 +    public ResponseEntity<ApiErrorResponse> handleValidation(Exception exception) {
    31 +        return build(HttpStatus.BAD_REQUEST, "NOTIFICATION_VALIDATION_ERROR", exception.getMessage());
    32 +    }
    33 +
    34 +    private ResponseEntity<ApiErrorResponse> build(HttpStatus status, String code, String message) {
    35 +        return ResponseEntity.status(status).body(new ApiErrorResponse(code, message, Instant.now()));
    36 +    }
    37 +}
    38 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/controller/
NotificationTemplateController.java (+125 -0)
      1 +package com.sribank.notificationservice.interfaces.rest.controller;
      2 +
      3 +import com.sribank.notificationservice.application.command.CreateTemplateCommand;
      4 +import com.sribank.notificationservice.application.command.RenderTemplateCommand;
      5 +import com.sribank.notificationservice.application.command.UpdateTemplateCommand;
      6 +import com.sribank.notificationservice.application.dto.NotificationTemplateDetails;
      7 +import com.sribank.notificationservice.application.dto.RenderedNotification;
      8 +import com.sribank.notificationservice.application.usecase.CreateTemplateUseCase;
      9 +import com.sribank.notificationservice.application.usecase.GetTemplateUseCase;
     10 +import com.sribank.notificationservice.application.usecase.ListTemplatesUseCase;
     11 +import com.sribank.notificationservice.application.usecase.RenderTemplateUseCase;
     12 +import com.sribank.notificationservice.application.usecase.UpdateTemplateUseCase;
     13 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     14 +import com.sribank.notificationservice.interfaces.rest.request.CreateTemplateRequest;
     15 +import com.sribank.notificationservice.interfaces.rest.request.RenderTemplateRequest;
     16 +import com.sribank.notificationservice.interfaces.rest.request.UpdateTemplateRequest;
     17 +import com.sribank.notificationservice.interfaces.rest.response.NotificationTemplateResponse;
     18 +import com.sribank.notificationservice.interfaces.rest.response.RenderedNotificationResponse;
     19 +import jakarta.validation.Valid;
     20 +import org.springframework.http.HttpStatus;
     21 +import org.springframework.web.bind.annotation.GetMapping;
     22 +import org.springframework.web.bind.annotation.PathVariable;
     23 +import org.springframework.web.bind.annotation.PostMapping;
     24 +import org.springframework.web.bind.annotation.PutMapping;
     25 +import org.springframework.web.bind.annotation.RequestBody;
     26 +import org.springframework.web.bind.annotation.RequestMapping;
     27 +import org.springframework.web.bind.annotation.RequestParam;
     28 +import org.springframework.web.bind.annotation.ResponseStatus;
     29 +import org.springframework.web.bind.annotation.RestController;
     30 +
     31 +import java.util.List;
     32 +import java.util.Map;
     33 +import java.util.UUID;
     34 +
     35 +@RestController
     36 +@RequestMapping("/api/v1/notification-templates")
     37 +public class NotificationTemplateController {
     38 +
     39 +    private final CreateTemplateUseCase createTemplateUseCase;
     40 +    private final UpdateTemplateUseCase updateTemplateUseCase;
     41 +    private final GetTemplateUseCase getTemplateUseCase;
     42 +    private final ListTemplatesUseCase listTemplatesUseCase;
     43 +    private final RenderTemplateUseCase renderTemplateUseCase;
     44 +
     45 +    public NotificationTemplateController(CreateTemplateUseCase createTemplateUseCase,
     46 +                                          UpdateTemplateUseCase updateTemplateUseCase,
     47 +                                          GetTemplateUseCase getTemplateUseCase,
     48 +                                          ListTemplatesUseCase listTemplatesUseCase,
     49 +                                          RenderTemplateUseCase renderTemplateUseCase) {
     50 +        this.createTemplateUseCase = createTemplateUseCase;
     51 +        this.updateTemplateUseCase = updateTemplateUseCase;
     52 +        this.getTemplateUseCase = getTemplateUseCase;
     53 +        this.listTemplatesUseCase = listTemplatesUseCase;
     54 +        this.renderTemplateUseCase = renderTemplateUseCase;
     55 +    }
     56 +
     57 +    @PostMapping
     58 +    @ResponseStatus(HttpStatus.CREATED)
     59 +    public NotificationTemplateResponse createTemplate(@Valid @RequestBody CreateTemplateRequest request) {
     60 +        NotificationTemplateDetails details = createTemplateUseCase.execute(new CreateTemplateCommand(
     61 +                request.templateKey(),
     62 +                request.channel(),
     63 +                request.locale(),
     64 +                request.subjectTemplate(),
     65 +                request.bodyTemplate(),
     66 +                request.active() == null || request.active()
     67 +        ));
     68 +        return toResponse(details);
     69 +    }
     70 +
     71 +    @PutMapping("/{templateId}")
     72 +    public NotificationTemplateResponse updateTemplate(@PathVariable UUID templateId,
     73 +                                                       @Valid @RequestBody UpdateTemplateRequest request) {
     74 +        NotificationTemplateDetails details = updateTemplateUseCase.execute(new UpdateTemplateCommand(
     75 +                templateId,
     76 +                request.subjectTemplate(),
     77 +                request.bodyTemplate(),
     78 +                request.active()
     79 +        ));
     80 +        return toResponse(details);
     81 +    }
     82 +
     83 +    @GetMapping("/{templateId}")
     84 +    public NotificationTemplateResponse getTemplate(@PathVariable UUID templateId) {
     85 +        NotificationTemplateDetails details = getTemplateUseCase.execute(templateId);
     86 +        return toResponse(details);
     87 +    }
     88 +
     89 +    @GetMapping
     90 +    public List<NotificationTemplateResponse> listTemplates(@RequestParam(required = false) String templateKey,
     91 +                                                            @RequestParam(required = false) NotificationChannel channel,
     92 +                                                            @RequestParam(required = false) String locale) {
     93 +        return listTemplatesUseCase.execute(templateKey, channel, locale).stream()
     94 +                .map(this::toResponse)
     95 +                .toList();
     96 +    }
     97 +
     98 +    @PostMapping("/render")
     99 +    public RenderedNotificationResponse renderTemplate(@Valid @RequestBody RenderTemplateRequest request) {
    100 +        Map<String, String> variables = request.variables() == null ? Map.of() : request.variables();
    101 +        RenderedNotification rendered = renderTemplateUseCase.execute(new RenderTemplateCommand(
    102 +                request.templateKey(),
    103 +                request.channel(),
    104 +                request.locale(),
    105 +                variables
    106 +        ));
    107 +        return new RenderedNotificationResponse(rendered.subject(), rendered.body());
    108 +    }
    109 +
    110 +    private NotificationTemplateResponse toResponse(NotificationTemplateDetails details) {
    111 +        return new NotificationTemplateResponse(
    112 +                details.id(),
    113 +                details.templateKey(),
    114 +                details.channel(),
    115 +                details.locale(),
    116 +                details.subjectTemplate(),
    117 +                details.bodyTemplate(),
    118 +                details.active(),
    119 +                details.version(),
    120 +                details.createdAt(),
    121 +                details.updatedAt()
    122 +        );
    123 +    }
    124 +}
    125 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/request/CreateTemplateRequest.java (+17
-0)
     1 +package com.sribank.notificationservice.interfaces.rest.request;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +import jakarta.validation.constraints.NotBlank;
     5 +import jakarta.validation.constraints.NotNull;
     6 +import jakarta.validation.constraints.Size;
     7 +
     8 +public record CreateTemplateRequest(
     9 +        @NotBlank @Size(max = 100) String templateKey,
    10 +        @NotNull NotificationChannel channel,
    11 +        @NotBlank @Size(max = 20) String locale,
    12 +        @Size(max = 500) String subjectTemplate,
    13 +        @NotBlank String bodyTemplate,
    14 +        Boolean active
    15 +) {
    16 +}
    17 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/request/RenderTemplateRequest.java (+16
-0)
     1 +package com.sribank.notificationservice.interfaces.rest.request;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +import jakarta.validation.constraints.NotBlank;
     5 +import jakarta.validation.constraints.NotNull;
     6 +
     7 +import java.util.Map;
     8 +
     9 +public record RenderTemplateRequest(
    10 +        @NotBlank String templateKey,
    11 +        @NotNull NotificationChannel channel,
    12 +        @NotBlank String locale,
    13 +        Map<String, String> variables
    14 +) {
    15 +}
    16 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/request/UpdateTemplateRequest.java (+11
-0)
     1 +package com.sribank.notificationservice.interfaces.rest.request;
     2 +
     3 +import jakarta.validation.constraints.Size;
     4 +
     5 +public record UpdateTemplateRequest(
     6 +        @Size(max = 500) String subjectTemplate,
     7 +        String bodyTemplate,
     8 +        Boolean active
     9 +) {
    10 +}
    11 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/response/ApiErrorResponse.java (+7 -0)
    1 +package com.sribank.notificationservice.interfaces.rest.response;
    2 +
    3 +import java.time.Instant;
    4 +
    5 +public record ApiErrorResponse(String code, String message, Instant timestamp) {
    6 +}
    7 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/response/
NotificationTemplateResponse.java (+19 -0)
     1 +package com.sribank.notificationservice.interfaces.rest.response;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +
     5 +import java.time.Instant;
     6 +import java.util.UUID;
     7 +
    10 +                                           NotificationChannel channel,
    11 +                                           String locale,
    12 +                                           String subjectTemplate,
    13 +                                           String bodyTemplate,
    14 +                                           boolean active,
    15 +                                           int version,
    16 +                                           Instant createdAt,
    17 +                                           Instant updatedAt) {
    18 +}
    19 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/response/
RenderedNotificationResponse.java (+5 -0)
    1 +package com.sribank.notificationservice.interfaces.rest.response;
    2 +
    3 +public record RenderedNotificationResponse(String subject, String body) {
    4 +}
    5 +

✘ Failed to apply patch

─ Worked for 6m 07s ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

• I hit a large-patch tool failure while adding many Java files at once. I’ll apply the implementation in smaller chunks now to ensure every
  file is created cleanly.

• Ran rg --files services/notification-service/src/main/java
  └ Set-PSReadLineOption: C:\Users\Sai\Documents\PowerShell\Microsoft.PowerShell_profile.ps1:10
    Line |
    … +12 lines
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\devblackops_icon.xml' is denied.
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\prefs.xml' is denied.

• Edited 3 files (+94 -0)
  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/NotificationServiceApplication.java (+13 -0)
     1 +package com.sribank.notificationservice;
     2 +
     3 +import org.springframework.boot.SpringApplication;
     4 +import org.springframework.boot.autoconfigure.SpringBootApplication;
     5 +
     6 +@SpringBootApplication
     7 +public class NotificationServiceApplication {
     8 +
     9 +    public static void main(String[] args) {
    10 +        SpringApplication.run(NotificationServiceApplication.class, args);
    11 +    }
    12 +}
    13 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/domain/model/NotificationChannel.java (+8 -0)
    1 +package com.sribank.notificationservice.domain.model;
    2 +
    3 +public enum NotificationChannel {
    4 +    EMAIL,
    5 +    SMS,
    6 +    PUSH
    7 +}
    8 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/domain/model/NotificationTemplate.java (+73 -0)
     1 +package com.sribank.notificationservice.domain.model;
     2 +
     3 +import java.time.Instant;
     4 +import java.util.UUID;
     5 +
     6 +public class NotificationTemplate {
     7 +    private final UUID id;
     8 +    private final String templateKey;
     9 +    private final NotificationChannel channel;
    10 +    private final String locale;
    11 +    private final String subjectTemplate;
    12 +    private final String bodyTemplate;
    13 +    private final boolean active;
    14 +    private final int version;
    15 +    private final Instant createdAt;
    16 +    private final Instant updatedAt;
    17 +
    18 +    public NotificationTemplate(UUID id, String templateKey, NotificationChannel channel, String locale,
    19 +                                String subjectTemplate, String bodyTemplate, boolean active, int version,
    20 +                                Instant createdAt, Instant updatedAt) {
    21 +        this.id = id;
    22 +        this.templateKey = templateKey;
    23 +        this.channel = channel;
    24 +        this.locale = locale;
    25 +        this.subjectTemplate = subjectTemplate;
    26 +        this.bodyTemplate = bodyTemplate;
    27 +        this.active = active;
    28 +        this.version = version;
    29 +        this.createdAt = createdAt;
    30 +        this.updatedAt = updatedAt;
    31 +    }
    32 +
    33 +    public UUID getId() {
    34 +        return id;
    35 +    }
    36 +
    37 +    public String getTemplateKey() {
    38 +        return templateKey;
    39 +    }
    40 +
    41 +    public NotificationChannel getChannel() {
    42 +        return channel;
    43 +    }
    44 +
    45 +    public String getLocale() {
    46 +        return locale;
    47 +    }
    48 +
    49 +    public String getSubjectTemplate() {
    50 +        return subjectTemplate;
    51 +    }
    52 +
    53 +    public String getBodyTemplate() {
    54 +        return bodyTemplate;
    55 +    }
    56 +
    57 +    public boolean isActive() {
    58 +        return active;
    59 +    }
    60 +
    61 +    public int getVersion() {
    62 +        return version;
    63 +    }
    64 +
    65 +    public Instant getCreatedAt() {
    66 +        return createdAt;
    67 +    }
    68 +
    69 +    public Instant getUpdatedAt() {
    70 +        return updatedAt;
    71 +    }
    72 +}
    73 +

• Edited 6 files (+76 -0)
  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/application/command/CreateTemplateCommand.java (+12 -0)
     1 +package com.sribank.notificationservice.application.command;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +
     5 +public record CreateTemplateCommand(String templateKey,
     6 +                                    NotificationChannel channel,
     7 +                                    String locale,
     8 +                                    String subjectTemplate,
     9 +                                    String bodyTemplate,
    10 +                                    boolean active) {
    11 +}
    12 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/application/command/RenderTemplateCommand.java (+12 -0)
     1 +package com.sribank.notificationservice.application.command;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +
     5 +import java.util.Map;
     6 +
     7 +public record RenderTemplateCommand(String templateKey,
     8 +                                    NotificationChannel channel,
     9 +                                    String locale,
    10 +                                    Map<String, String> variables) {
    11 +}
    12 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/application/command/UpdateTemplateCommand.java (+10 -0)
     1 +package com.sribank.notificationservice.application.command;
     2 +
     3 +import java.util.UUID;
     4 +
     5 +public record UpdateTemplateCommand(UUID id,
     6 +                                    String subjectTemplate,
     7 +                                    String bodyTemplate,
     8 +                                    Boolean active) {
     9 +}
    10 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/domain/exception/TemplateAlreadyExistsException.java
(+8 -0)
    1 +package com.sribank.notificationservice.domain.exception;
    2 +
    3 +public class TemplateAlreadyExistsException extends RuntimeException {
    4 +    public TemplateAlreadyExistsException(String templateKey, String channel, String locale) {
    5 +        super("Template already exists for key=" + templateKey + ", channel=" + channel + ", locale=" + locale);
    6 +    }
    7 +}
    8 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/domain/exception/TemplateNotFoundException.java (+14
-0)
     1 +package com.sribank.notificationservice.domain.exception;
     2 +
     3 +import java.util.UUID;
     4 +
     5 +public class TemplateNotFoundException extends RuntimeException {
     6 +    public TemplateNotFoundException(UUID templateId) {
     7 +        super("Template not found: " + templateId);
     8 +    }
     9 +
    10 +    public TemplateNotFoundException(String templateKey) {
    11 +        super("Template not found for key: " + templateKey);
    12 +    }
    13 +}
    14 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/domain/repository/NotificationTemplateRepository.java
(+20 -0)
     1 +package com.sribank.notificationservice.domain.repository;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +import com.sribank.notificationservice.domain.model.NotificationTemplate;
     5 +
     6 +import java.util.List;
     7 +import java.util.Optional;
     8 +import java.util.UUID;
     9 +
    10 +public interface NotificationTemplateRepository {
    11 +    NotificationTemplate save(NotificationTemplate template);
    12 +
    13 +    Optional<NotificationTemplate> findById(UUID id);
    14 +
    15 +    Optional<NotificationTemplate> findByTemplateKeyAndChannelAndLocale(String templateKey, NotificationChannel channel,
    16 +                                                                         String locale);
    17 +
    18 +    List<NotificationTemplate> findAll();
    19 +}
    20 +

• Edited 3 files (+53 -0)
  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/application/dto/NotificationTemplateDetails.java (+19
-0)
     1 +package com.sribank.notificationservice.application.dto;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +
     5 +import java.time.Instant;
     6 +import java.util.UUID;
     7 +
     8 +public record NotificationTemplateDetails(UUID id,
     9 +                                          String templateKey,
    10 +                                          NotificationChannel channel,
    11 +                                          String locale,
    12 +                                          String subjectTemplate,
    13 +                                          String bodyTemplate,
    14 +                                          boolean active,
    15 +                                          int version,
    16 +                                          Instant createdAt,
    17 +                                          Instant updatedAt) {
    18 +}
    19 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/application/dto/RenderedNotification.java (+5 -0)
    1 +package com.sribank.notificationservice.application.dto;
    2 +
    3 +public record RenderedNotification(String subject, String body) {
    4 +}
    5 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/application/service/TemplateRenderer.java (+29 -0)
     1 +package com.sribank.notificationservice.application.service;
     2 +
     3 +import org.springframework.stereotype.Component;
     4 +
     5 +import java.util.Map;
     6 +import java.util.regex.Matcher;
     7 +import java.util.regex.Pattern;
     8 +
     9 +@Component
    10 +public class TemplateRenderer {
    11 +    private static final Pattern PLACEHOLDER = Pattern.compile("\\{\\{\\s*([a-zA-Z0-9_.-]+)\\s*}}");
    12 +
    13 +    public String render(String template, Map<String, String> variables) {
    14 +        if (template == null) {
    15 +            return null;
    16 +        }
    17 +
    18 +        Matcher matcher = PLACEHOLDER.matcher(template);
    19 +        StringBuilder rendered = new StringBuilder();
    20 +        while (matcher.find()) {
    21 +            String key = matcher.group(1);
    22 +            String value = variables.getOrDefault(key, matcher.group(0));
    23 +            matcher.appendReplacement(rendered, Matcher.quoteReplacement(value));
    24 +        }
    25 +        matcher.appendTail(rendered);
    26 +        return rendered.toString();
    27 +    }
    28 +}
    29 +

─ Worked for 1m 46s ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

• I’m now adding the five use-case classes (create/update/get/list/render). After that I’ll wire persistence and REST layer.

• Edited 2 files (+125 -0)
  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/application/usecase/CreateTemplateUseCase.java (+66 -0)
     1 +package com.sribank.notificationservice.application.usecase;
     2 +
     3 +import com.sribank.notificationservice.application.command.CreateTemplateCommand;
     4 +import com.sribank.notificationservice.application.dto.NotificationTemplateDetails;
     5 +import com.sribank.notificationservice.domain.exception.TemplateAlreadyExistsException;
     6 +import com.sribank.notificationservice.domain.model.NotificationTemplate;
     7 +import com.sribank.notificationservice.domain.repository.NotificationTemplateRepository;
     8 +import org.springframework.stereotype.Service;
     9 +import org.springframework.transaction.annotation.Transactional;
    10 +
    11 +import java.time.Instant;
    12 +import java.util.Locale;
    13 +import java.util.UUID;
    14 +
    15 +@Service
    16 +public class CreateTemplateUseCase {
    17 +
    18 +    private final NotificationTemplateRepository templateRepository;
    19 +
    20 +    public CreateTemplateUseCase(NotificationTemplateRepository templateRepository) {
    21 +        this.templateRepository = templateRepository;
    22 +    }
    23 +
    24 +    @Transactional
    25 +    public NotificationTemplateDetails execute(CreateTemplateCommand command) {
    26 +        String normalizedLocale = command.locale().toLowerCase(Locale.ROOT);
    27 +        templateRepository.findByTemplateKeyAndChannelAndLocale(command.templateKey(), command.channel(),
    28 +                        normalizedLocale)
    29 +                .ifPresent(existing -> {
    30 +                    throw new TemplateAlreadyExistsException(command.templateKey(), command.channel().name(),
    31 +                            normalizedLocale);
    32 +                });
    33 +
    34 +        Instant now = Instant.now();
    35 +        NotificationTemplate template = new NotificationTemplate(
    36 +                UUID.randomUUID(),
    37 +                command.templateKey(),
    38 +                command.channel(),
    39 +                normalizedLocale,
    40 +                command.subjectTemplate(),
    41 +                command.bodyTemplate(),
    42 +                command.active(),
    43 +                1,
    44 +                now,
    45 +                now
    46 +        );
    47 +        NotificationTemplate created = templateRepository.save(template);
    48 +        return toDetails(created);
    49 +    }
    50 +
    51 +    private NotificationTemplateDetails toDetails(NotificationTemplate template) {
    52 +        return new NotificationTemplateDetails(
    53 +                template.getId(),
    54 +                template.getTemplateKey(),
    55 +                template.getChannel(),
    56 +                template.getLocale(),
    57 +                template.getSubjectTemplate(),
    58 +                template.getBodyTemplate(),
    59 +                template.isActive(),
    60 +                template.getVersion(),
    61 +                template.getCreatedAt(),
    62 +                template.getUpdatedAt()
    63 +        );
    64 +    }
    65 +}
    66 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/application/usecase/UpdateTemplateUseCase.java (+59 -0)
     1 +package com.sribank.notificationservice.application.usecase;
     2 +
     3 +import com.sribank.notificationservice.application.command.UpdateTemplateCommand;
     4 +import com.sribank.notificationservice.application.dto.NotificationTemplateDetails;
     5 +import com.sribank.notificationservice.domain.exception.TemplateNotFoundException;
     6 +import com.sribank.notificationservice.domain.model.NotificationTemplate;
     7 +import com.sribank.notificationservice.domain.repository.NotificationTemplateRepository;
     8 +import org.springframework.stereotype.Service;
     9 +import org.springframework.transaction.annotation.Transactional;
    10 +
    11 +import java.time.Instant;
    12 +
    13 +@Service
    14 +public class UpdateTemplateUseCase {
    15 +
    16 +    private final NotificationTemplateRepository templateRepository;
    17 +
    18 +    public UpdateTemplateUseCase(NotificationTemplateRepository templateRepository) {
    19 +        this.templateRepository = templateRepository;
    20 +    }
    21 +
    22 +    @Transactional
    23 +    public NotificationTemplateDetails execute(UpdateTemplateCommand command) {
    24 +        NotificationTemplate existing = templateRepository.findById(command.id())
    25 +                .orElseThrow(() -> new TemplateNotFoundException(command.id()));
    26 +
    27 +        NotificationTemplate updated = new NotificationTemplate(
    28 +                existing.getId(),
    29 +                existing.getTemplateKey(),
    30 +                existing.getChannel(),
    31 +                existing.getLocale(),
    32 +                command.subjectTemplate() != null ? command.subjectTemplate() : existing.getSubjectTemplate(),
    33 +                command.bodyTemplate() != null ? command.bodyTemplate() : existing.getBodyTemplate(),
    34 +                command.active() != null ? command.active() : existing.isActive(),
    35 +                existing.getVersion() + 1,
    36 +                existing.getCreatedAt(),
    37 +                Instant.now()
    38 +        );
    39 +
    40 +        NotificationTemplate saved = templateRepository.save(updated);
    41 +        return toDetails(saved);
    42 +    }
    43 +
    44 +    private NotificationTemplateDetails toDetails(NotificationTemplate template) {
    45 +        return new NotificationTemplateDetails(
    46 +                template.getId(),
    47 +                template.getTemplateKey(),
    48 +                template.getChannel(),
    49 +                template.getLocale(),
    50 +                template.getSubjectTemplate(),
    51 +                template.getBodyTemplate(),
    52 +                template.isActive(),
    53 +                template.getVersion(),
    54 +                template.getCreatedAt(),
    55 +                template.getUpdatedAt()
    56 +        );
    57 +    }
    58 +}
    59 +

• Edited 3 files (+129 -0)
  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/application/usecase/GetTemplateUseCase.java (+43 -0)
     1 +package com.sribank.notificationservice.application.usecase;
     2 +
     3 +import com.sribank.notificationservice.application.dto.NotificationTemplateDetails;
     4 +import com.sribank.notificationservice.domain.exception.TemplateNotFoundException;
     5 +import com.sribank.notificationservice.domain.model.NotificationTemplate;
     6 +import com.sribank.notificationservice.domain.repository.NotificationTemplateRepository;
     7 +import org.springframework.stereotype.Service;
     8 +import org.springframework.transaction.annotation.Transactional;
     9 +
    10 +import java.util.UUID;
    11 +
    12 +@Service
    13 +public class GetTemplateUseCase {
    14 +
    15 +    private final NotificationTemplateRepository templateRepository;
    16 +
    17 +    public GetTemplateUseCase(NotificationTemplateRepository templateRepository) {
    18 +        this.templateRepository = templateRepository;
    19 +    }
    20 +
    21 +    @Transactional(readOnly = true)
    22 +    public NotificationTemplateDetails execute(UUID templateId) {
    23 +        NotificationTemplate template = templateRepository.findById(templateId)
    24 +                .orElseThrow(() -> new TemplateNotFoundException(templateId));
    25 +        return toDetails(template);
    26 +    }
    27 +
    28 +    private NotificationTemplateDetails toDetails(NotificationTemplate template) {
    29 +        return new NotificationTemplateDetails(
    30 +                template.getId(),
    31 +                template.getTemplateKey(),
    32 +                template.getChannel(),
    33 +                template.getLocale(),
    34 +                template.getSubjectTemplate(),
    35 +                template.getBodyTemplate(),
    36 +                template.isActive(),
    37 +                template.getVersion(),
    38 +                template.getCreatedAt(),
    39 +                template.getUpdatedAt()
    40 +        );
    41 +    }
    42 +}
    43 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/application/usecase/ListTemplatesUseCase.java (+48 -0)
     1 +package com.sribank.notificationservice.application.usecase;
     2 +
     3 +import com.sribank.notificationservice.application.dto.NotificationTemplateDetails;
     4 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     5 +import com.sribank.notificationservice.domain.model.NotificationTemplate;
     6 +import com.sribank.notificationservice.domain.repository.NotificationTemplateRepository;
     7 +import org.springframework.stereotype.Service;
     8 +import org.springframework.transaction.annotation.Transactional;
     9 +
    10 +import java.util.List;
    11 +import java.util.Locale;
    12 +
    13 +@Service
    14 +public class ListTemplatesUseCase {
    15 +
    16 +    private final NotificationTemplateRepository templateRepository;
    17 +
    18 +    public ListTemplatesUseCase(NotificationTemplateRepository templateRepository) {
    19 +        this.templateRepository = templateRepository;
    20 +    }
    21 +
    22 +    @Transactional(readOnly = true)
    23 +    public List<NotificationTemplateDetails> execute(String templateKey, NotificationChannel channel, String locale) {
    24 +        String normalizedLocale = locale == null ? null : locale.toLowerCase(Locale.ROOT);
    25 +        return templateRepository.findAll().stream()
    26 +                .filter(template -> templateKey == null || template.getTemplateKey().equals(templateKey))
    27 +                .filter(template -> channel == null || template.getChannel() == channel)
    28 +                .filter(template -> normalizedLocale == null || template.getLocale().equals(normalizedLocale))
    29 +                .map(this::toDetails)
    30 +                .toList();
    31 +    }
    32 +
    33 +    private NotificationTemplateDetails toDetails(NotificationTemplate template) {
    34 +        return new NotificationTemplateDetails(
    35 +                template.getId(),
    36 +                template.getTemplateKey(),
    37 +                template.getChannel(),
    38 +                template.getLocale(),
    39 +                template.getSubjectTemplate(),
    40 +                template.getBodyTemplate(),
    41 +                template.isActive(),
    42 +                template.getVersion(),
    43 +                template.getCreatedAt(),
    44 +                template.getUpdatedAt()
    45 +        );
    46 +    }
    47 +}
    48 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/application/usecase/RenderTemplateUseCase.java (+38 -0)
     1 +package com.sribank.notificationservice.application.usecase;
     2 +
     3 +import com.sribank.notificationservice.application.command.RenderTemplateCommand;
     4 +import com.sribank.notificationservice.application.dto.RenderedNotification;
     5 +import com.sribank.notificationservice.application.service.TemplateRenderer;
     6 +import com.sribank.notificationservice.domain.exception.TemplateNotFoundException;
     7 +import com.sribank.notificationservice.domain.model.NotificationTemplate;
     8 +import com.sribank.notificationservice.domain.repository.NotificationTemplateRepository;
     9 +import org.springframework.stereotype.Service;
    10 +import org.springframework.transaction.annotation.Transactional;
    11 +
    12 +import java.util.Locale;
    13 +
    14 +@Service
    15 +public class RenderTemplateUseCase {
    16 +
    17 +    private final NotificationTemplateRepository templateRepository;
    18 +    private final TemplateRenderer templateRenderer;
    19 +
    20 +    public RenderTemplateUseCase(NotificationTemplateRepository templateRepository, TemplateRenderer templateRenderer) {
    21 +        this.templateRepository = templateRepository;
    22 +        this.templateRenderer = templateRenderer;
    23 +    }
    24 +
    25 +    @Transactional(readOnly = true)
    26 +    public RenderedNotification execute(RenderTemplateCommand command) {
    27 +        String normalizedLocale = command.locale().toLowerCase(Locale.ROOT);
    28 +        NotificationTemplate template = templateRepository
    29 +                .findByTemplateKeyAndChannelAndLocale(command.templateKey(), command.channel(), normalizedLocale)
    30 +                .filter(NotificationTemplate::isActive)
    31 +                .orElseThrow(() -> new TemplateNotFoundException(command.templateKey()));
    32 +
    33 +        String subject = templateRenderer.render(template.getSubjectTemplate(), command.variables());
    34 +        String body = templateRenderer.render(template.getBodyTemplate(), command.variables());
    35 +        return new RenderedNotification(subject, body);
    36 +    }
    37 +}
    38 +

• Edited 3 files (+227 -0)
  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/infrastructure/persistence/entity/
NotificationTemplateEntity.java (+136 -0)
      1 +package com.sribank.notificationservice.infrastructure.persistence.entity;
      2 +
      3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
      4 +import jakarta.persistence.Column;
      5 +import jakarta.persistence.Entity;
      6 +import jakarta.persistence.EnumType;
      7 +import jakarta.persistence.Enumerated;
      8 +import jakarta.persistence.Id;
      9 +import jakarta.persistence.Lob;
     10 +import jakarta.persistence.Table;
     11 +import jakarta.persistence.UniqueConstraint;
     12 +
     13 +import java.time.Instant;
     14 +import java.util.UUID;
     15 +
     16 +@Entity
     17 +@Table(name = "notification_template", uniqueConstraints = {
     18 +        @UniqueConstraint(name = "uk_notification_template_key_channel_locale", columnNames = {
     19 +                "template_key", "channel", "locale"
     20 +        })
     21 +})
     22 +public class NotificationTemplateEntity {
     23 +    @Id
     24 +    @Column(nullable = false)
     25 +    private UUID id;
     26 +
     27 +    @Column(name = "template_key", nullable = false, length = 100)
     28 +    private String templateKey;
     29 +
     30 +    @Enumerated(EnumType.STRING)
     31 +    @Column(nullable = false, length = 20)
     32 +    private NotificationChannel channel;
     33 +
     34 +    @Column(nullable = false, length = 20)
     35 +    private String locale;
     36 +
     37 +    @Column(name = "subject_template", length = 500)
     38 +    private String subjectTemplate;
     39 +
     40 +    @Lob
     41 +    @Column(name = "body_template", nullable = false)
     42 +    private String bodyTemplate;
     43 +
     44 +    @Column(nullable = false)
     45 +    private boolean active;
     46 +
     47 +    @Column(nullable = false)
     48 +    private int version;
     49 +
     50 +    @Column(name = "created_at", nullable = false)
     51 +    private Instant createdAt;
     52 +
     53 +    @Column(name = "updated_at", nullable = false)
     54 +    private Instant updatedAt;
     55 +
     56 +    public UUID getId() {
     57 +        return id;
     58 +    }
     59 +
     60 +    public void setId(UUID id) {
     61 +        this.id = id;
     62 +    }
     63 +
     64 +    public String getTemplateKey() {
     65 +        return templateKey;
     66 +    }
     67 +
     68 +    public void setTemplateKey(String templateKey) {
     69 +        this.templateKey = templateKey;
     70 +    }
     71 +
     72 +    public NotificationChannel getChannel() {
     73 +        return channel;
     74 +    }
     75 +
     76 +    public void setChannel(NotificationChannel channel) {
     77 +        this.channel = channel;
     78 +    }
     79 +
     80 +    public String getLocale() {
     81 +        return locale;
     82 +    }
     83 +
     84 +    public void setLocale(String locale) {
     85 +        this.locale = locale;
     86 +    }
     87 +
     88 +    public String getSubjectTemplate() {
     89 +        return subjectTemplate;
     90 +    }
     91 +
     92 +    public void setSubjectTemplate(String subjectTemplate) {
     93 +        this.subjectTemplate = subjectTemplate;
     94 +    }
     95 +
     96 +    public String getBodyTemplate() {
     97 +        return bodyTemplate;
     98 +    }
     99 +
    100 +    public void setBodyTemplate(String bodyTemplate) {
    101 +        this.bodyTemplate = bodyTemplate;
    102 +    }
    103 +
    104 +    public boolean isActive() {
    105 +        return active;
    106 +    }
    107 +
    108 +    public void setActive(boolean active) {
    109 +        this.active = active;
    110 +    }
    111 +
    112 +    public int getVersion() {
    113 +        return version;
    114 +    }
    115 +
    116 +    public void setVersion(int version) {
    117 +        this.version = version;
    118 +    }
    119 +
    120 +    public Instant getCreatedAt() {
    121 +        return createdAt;
    122 +    }
    123 +
    124 +    public void setCreatedAt(Instant createdAt) {
    125 +        this.createdAt = createdAt;
    126 +    }
    127 +
    128 +    public Instant getUpdatedAt() {
    129 +        return updatedAt;
    130 +    }
    131 +
    132 +    public void setUpdatedAt(Instant updatedAt) {
    133 +        this.updatedAt = updatedAt;
    134 +    }
    135 +}
    136 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/infrastructure/persistence/repository/
JpaNotificationTemplateRepositoryAdapter.java (+76 -0)
     1 +package com.sribank.notificationservice.infrastructure.persistence.repository;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +import com.sribank.notificationservice.domain.model.NotificationTemplate;
     5 +import com.sribank.notificationservice.domain.repository.NotificationTemplateRepository;
     6 +import com.sribank.notificationservice.infrastructure.persistence.entity.NotificationTemplateEntity;
     7 +import org.springframework.stereotype.Repository;
     8 +
     9 +import java.util.List;
    10 +import java.util.Optional;
    11 +import java.util.UUID;
    12 +
    13 +@Repository
    14 +public class JpaNotificationTemplateRepositoryAdapter implements NotificationTemplateRepository {
    15 +
    16 +    private final SpringDataNotificationTemplateRepository springDataRepository;
    17 +
    18 +    public JpaNotificationTemplateRepositoryAdapter(SpringDataNotificationTemplateRepository springDataRepository) {
    19 +        this.springDataRepository = springDataRepository;
    20 +    }
    21 +
    22 +    @Override
    23 +    public NotificationTemplate save(NotificationTemplate template) {
    24 +        NotificationTemplateEntity saved = springDataRepository.save(toEntity(template));
    25 +        return toDomain(saved);
    26 +    }
    27 +
    28 +    @Override
    29 +    public Optional<NotificationTemplate> findById(UUID id) {
    30 +        return springDataRepository.findById(id).map(this::toDomain);
    31 +    }
    32 +
    33 +    @Override
    34 +    public Optional<NotificationTemplate> findByTemplateKeyAndChannelAndLocale(String templateKey,
    35 +                                                                                NotificationChannel channel,
    36 +                                                                                String locale) {
    37 +        return springDataRepository.findByTemplateKeyAndChannelAndLocale(templateKey, channel, locale)
    38 +                .map(this::toDomain);
    39 +    }
    40 +
    41 +    @Override
    42 +    public List<NotificationTemplate> findAll() {
    43 +        return springDataRepository.findAll().stream().map(this::toDomain).toList();
    44 +    }
    45 +
    46 +    private NotificationTemplateEntity toEntity(NotificationTemplate template) {
    47 +        NotificationTemplateEntity entity = new NotificationTemplateEntity();
    48 +        entity.setId(template.getId());
    49 +        entity.setTemplateKey(template.getTemplateKey());
    50 +        entity.setChannel(template.getChannel());
    51 +        entity.setLocale(template.getLocale());
    52 +        entity.setSubjectTemplate(template.getSubjectTemplate());
    53 +        entity.setBodyTemplate(template.getBodyTemplate());
    54 +        entity.setActive(template.isActive());
    55 +        entity.setVersion(template.getVersion());
    56 +        entity.setCreatedAt(template.getCreatedAt());
    57 +        entity.setUpdatedAt(template.getUpdatedAt());
    58 +        return entity;
    59 +    }
    60 +
    61 +    private NotificationTemplate toDomain(NotificationTemplateEntity entity) {
    62 +        return new NotificationTemplate(
    63 +                entity.getId(),
    64 +                entity.getTemplateKey(),
    65 +                entity.getChannel(),
    66 +                entity.getLocale(),
    67 +                entity.getSubjectTemplate(),
    68 +                entity.getBodyTemplate(),
    69 +                entity.isActive(),
    70 +                entity.getVersion(),
    71 +                entity.getCreatedAt(),
    72 +                entity.getUpdatedAt()
    73 +        );
    74 +    }
    75 +}
    76 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/infrastructure/persistence/repository/
SpringDataNotificationTemplateRepository.java (+15 -0)
     1 +package com.sribank.notificationservice.infrastructure.persistence.repository;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +import com.sribank.notificationservice.infrastructure.persistence.entity.NotificationTemplateEntity;
     5 +import org.springframework.data.jpa.repository.JpaRepository;
     6 +
     7 +import java.util.Optional;
     8 +import java.util.UUID;
     9 +
    10 +public interface SpringDataNotificationTemplateRepository extends JpaRepository<NotificationTemplateEntity, UUID> {
    11 +    Optional<NotificationTemplateEntity> findByTemplateKeyAndChannelAndLocale(String templateKey,
    12 +                                                                               NotificationChannel channel,
    13 +                                                                               String locale);
    14 +}
    15 +

─ Worked for 3m 11s ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

• I’m finishing the REST layer now: requests/responses, exception handler, and controller endpoints for create/update/get/list/render.

• Edited 6 files (+75 -0)
  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/request/CreateTemplateRequest.java (+17
-0)
     1 +package com.sribank.notificationservice.interfaces.rest.request;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +import jakarta.validation.constraints.NotBlank;
     5 +import jakarta.validation.constraints.NotNull;
     6 +import jakarta.validation.constraints.Size;
     7 +
     8 +public record CreateTemplateRequest(
     9 +        @NotBlank @Size(max = 100) String templateKey,
    10 +        @NotNull NotificationChannel channel,
    11 +        @NotBlank @Size(max = 20) String locale,
    12 +        @Size(max = 500) String subjectTemplate,
    13 +        @NotBlank String bodyTemplate,
    14 +        Boolean active
    15 +) {
    16 +}
    17 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/request/RenderTemplateRequest.java (+16
-0)
     1 +package com.sribank.notificationservice.interfaces.rest.request;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +import jakarta.validation.constraints.NotBlank;
     5 +import jakarta.validation.constraints.NotNull;
     6 +
     7 +import java.util.Map;
     8 +
     9 +public record RenderTemplateRequest(
    10 +        @NotBlank String templateKey,
    11 +        @NotNull NotificationChannel channel,
    12 +        @NotBlank String locale,
    13 +        Map<String, String> variables
    14 +) {
    15 +}
    16 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/request/UpdateTemplateRequest.java (+11
-0)
     1 +package com.sribank.notificationservice.interfaces.rest.request;
     2 +
     3 +import jakarta.validation.constraints.Size;
     4 +
     5 +public record UpdateTemplateRequest(
     6 +        @Size(max = 500) String subjectTemplate,
     7 +        String bodyTemplate,
     8 +        Boolean active
     9 +) {
    10 +}
    11 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/response/ApiErrorResponse.java (+7 -0)
    1 +package com.sribank.notificationservice.interfaces.rest.response;
    2 +
    3 +import java.time.Instant;
    4 +
    5 +public record ApiErrorResponse(String code, String message, Instant timestamp) {
    6 +}
    7 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/response/
NotificationTemplateResponse.java (+19 -0)
     1 +package com.sribank.notificationservice.interfaces.rest.response;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +
     5 +import java.time.Instant;
     6 +import java.util.UUID;
     7 +
     8 +public record NotificationTemplateResponse(UUID id,
     9 +                                           String templateKey,
    10 +                                           NotificationChannel channel,
    11 +                                           String locale,
    12 +                                           String subjectTemplate,
    13 +                                           String bodyTemplate,
    14 +                                           boolean active,
    15 +                                           int version,
    16 +                                           Instant createdAt,
    17 +                                           Instant updatedAt) {
    18 +}
    19 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/response/
RenderedNotificationResponse.java (+5 -0)
    1 +package com.sribank.notificationservice.interfaces.rest.response;
    2 +
    3 +public record RenderedNotificationResponse(String subject, String body) {
    4 +}
    5 +

• Edited 2 files (+163 -0)
  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/GlobalExceptionHandler.java (+38 -0)
     1 +package com.sribank.notificationservice.interfaces.rest;
     2 +
     3 +import com.sribank.notificationservice.domain.exception.TemplateAlreadyExistsException;
     4 +import com.sribank.notificationservice.domain.exception.TemplateNotFoundException;
     5 +import com.sribank.notificationservice.interfaces.rest.response.ApiErrorResponse;
     6 +import jakarta.validation.ConstraintViolationException;
     7 +import org.springframework.http.HttpStatus;
     8 +import org.springframework.http.ResponseEntity;
     9 +import org.springframework.web.bind.MethodArgumentNotValidException;
    10 +import org.springframework.web.bind.annotation.ExceptionHandler;
    11 +import org.springframework.web.bind.annotation.RestControllerAdvice;
    12 +
    13 +import java.time.Instant;
    14 +
    15 +@RestControllerAdvice
    16 +public class GlobalExceptionHandler {
    17 +
    18 +    @ExceptionHandler(TemplateNotFoundException.class)
    19 +    public ResponseEntity<ApiErrorResponse> handleTemplateNotFound(TemplateNotFoundException exception) {
    20 +        return build(HttpStatus.NOT_FOUND, "NOTIFICATION_TEMPLATE_NOT_FOUND", exception.getMessage());
    21 +    }
    22 +
    23 +    @ExceptionHandler(TemplateAlreadyExistsException.class)
    24 +    public ResponseEntity<ApiErrorResponse> handleTemplateAlreadyExists(TemplateAlreadyExistsException exception) {
    25 +        return build(HttpStatus.CONFLICT, "NOTIFICATION_TEMPLATE_ALREADY_EXISTS", exception.getMessage());
    26 +    }
    27 +
    28 +    @ExceptionHandler({MethodArgumentNotValidException.class, ConstraintViolationException.class,
    29 +            IllegalArgumentException.class})
    30 +    public ResponseEntity<ApiErrorResponse> handleValidation(Exception exception) {
    31 +        return build(HttpStatus.BAD_REQUEST, "NOTIFICATION_VALIDATION_ERROR", exception.getMessage());
    32 +    }
    33 +
    34 +    private ResponseEntity<ApiErrorResponse> build(HttpStatus status, String code, String message) {
    35 +        return ResponseEntity.status(status).body(new ApiErrorResponse(code, message, Instant.now()));
    36 +    }
    37 +}
    38 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/controller/
NotificationTemplateController.java (+125 -0)
      1 +package com.sribank.notificationservice.interfaces.rest.controller;
      2 +
      3 +import com.sribank.notificationservice.application.command.CreateTemplateCommand;
      4 +import com.sribank.notificationservice.application.command.RenderTemplateCommand;
      5 +import com.sribank.notificationservice.application.command.UpdateTemplateCommand;
      6 +import com.sribank.notificationservice.application.dto.NotificationTemplateDetails;
      7 +import com.sribank.notificationservice.application.dto.RenderedNotification;
      8 +import com.sribank.notificationservice.application.usecase.CreateTemplateUseCase;
      9 +import com.sribank.notificationservice.application.usecase.GetTemplateUseCase;
     10 +import com.sribank.notificationservice.application.usecase.ListTemplatesUseCase;
     11 +import com.sribank.notificationservice.application.usecase.RenderTemplateUseCase;
     12 +import com.sribank.notificationservice.application.usecase.UpdateTemplateUseCase;
     13 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     14 +import com.sribank.notificationservice.interfaces.rest.request.CreateTemplateRequest;
     15 +import com.sribank.notificationservice.interfaces.rest.request.RenderTemplateRequest;
     16 +import com.sribank.notificationservice.interfaces.rest.request.UpdateTemplateRequest;
     17 +import com.sribank.notificationservice.interfaces.rest.response.NotificationTemplateResponse;
     18 +import com.sribank.notificationservice.interfaces.rest.response.RenderedNotificationResponse;
     19 +import jakarta.validation.Valid;
     20 +import org.springframework.http.HttpStatus;
     21 +import org.springframework.web.bind.annotation.GetMapping;
     22 +import org.springframework.web.bind.annotation.PathVariable;
     23 +import org.springframework.web.bind.annotation.PostMapping;
     24 +import org.springframework.web.bind.annotation.PutMapping;
     25 +import org.springframework.web.bind.annotation.RequestBody;
     26 +import org.springframework.web.bind.annotation.RequestMapping;
     27 +import org.springframework.web.bind.annotation.RequestParam;
     28 +import org.springframework.web.bind.annotation.ResponseStatus;
     29 +import org.springframework.web.bind.annotation.RestController;
     30 +
     31 +import java.util.List;
     32 +import java.util.Map;
     33 +import java.util.UUID;
     34 +
     35 +@RestController
     36 +@RequestMapping("/api/v1/notification-templates")
     37 +public class NotificationTemplateController {
     38 +
     39 +    private final CreateTemplateUseCase createTemplateUseCase;
     40 +    private final UpdateTemplateUseCase updateTemplateUseCase;
     41 +    private final GetTemplateUseCase getTemplateUseCase;
     42 +    private final ListTemplatesUseCase listTemplatesUseCase;
     43 +    private final RenderTemplateUseCase renderTemplateUseCase;
     44 +
     45 +    public NotificationTemplateController(CreateTemplateUseCase createTemplateUseCase,
     46 +                                          UpdateTemplateUseCase updateTemplateUseCase,
     47 +                                          GetTemplateUseCase getTemplateUseCase,
     48 +                                          ListTemplatesUseCase listTemplatesUseCase,
     49 +                                          RenderTemplateUseCase renderTemplateUseCase) {
     50 +        this.createTemplateUseCase = createTemplateUseCase;
     51 +        this.updateTemplateUseCase = updateTemplateUseCase;
     52 +        this.getTemplateUseCase = getTemplateUseCase;
     53 +        this.listTemplatesUseCase = listTemplatesUseCase;
     54 +        this.renderTemplateUseCase = renderTemplateUseCase;
     55 +    }
     56 +
     57 +    @PostMapping
     58 +    @ResponseStatus(HttpStatus.CREATED)
     59 +    public NotificationTemplateResponse createTemplate(@Valid @RequestBody CreateTemplateRequest request) {
     60 +        NotificationTemplateDetails details = createTemplateUseCase.execute(new CreateTemplateCommand(
     61 +                request.templateKey(),
     62 +                request.channel(),
     63 +                request.locale(),
     64 +                request.subjectTemplate(),
     65 +                request.bodyTemplate(),
     66 +                request.active() == null || request.active()
     67 +        ));
     68 +        return toResponse(details);
     69 +    }
     70 +
     71 +    @PutMapping("/{templateId}")
     72 +    public NotificationTemplateResponse updateTemplate(@PathVariable UUID templateId,
     73 +                                                       @Valid @RequestBody UpdateTemplateRequest request) {
     74 +        NotificationTemplateDetails details = updateTemplateUseCase.execute(new UpdateTemplateCommand(
     75 +                templateId,
     76 +                request.subjectTemplate(),
     77 +                request.bodyTemplate(),
     78 +                request.active()
     79 +        ));
     80 +        return toResponse(details);
     81 +    }
     82 +
     83 +    @GetMapping("/{templateId}")
     84 +    public NotificationTemplateResponse getTemplate(@PathVariable UUID templateId) {
     85 +        NotificationTemplateDetails details = getTemplateUseCase.execute(templateId);
     86 +        return toResponse(details);
     87 +    }
     88 +
     89 +    @GetMapping
     90 +    public List<NotificationTemplateResponse> listTemplates(@RequestParam(required = false) String templateKey,
     91 +                                                            @RequestParam(required = false) NotificationChannel channel,
     92 +                                                            @RequestParam(required = false) String locale) {
     93 +        return listTemplatesUseCase.execute(templateKey, channel, locale).stream()
     94 +                .map(this::toResponse)
     95 +                .toList();
     96 +    }
     97 +
     98 +    @PostMapping("/render")
     99 +    public RenderedNotificationResponse renderTemplate(@Valid @RequestBody RenderTemplateRequest request) {
    100 +        Map<String, String> variables = request.variables() == null ? Map.of() : request.variables();
    101 +        RenderedNotification rendered = renderTemplateUseCase.execute(new RenderTemplateCommand(
    102 +                request.templateKey(),
    103 +                request.channel(),
    104 +                request.locale(),
    105 +                variables
    106 +        ));
    107 +        return new RenderedNotificationResponse(rendered.subject(), rendered.body());
    108 +    }
    109 +
    110 +    private NotificationTemplateResponse toResponse(NotificationTemplateDetails details) {
    111 +        return new NotificationTemplateResponse(
    112 +                details.id(),
    113 +                details.templateKey(),
    114 +                details.channel(),
    115 +                details.locale(),
    116 +                details.subjectTemplate(),
    117 +                details.bodyTemplate(),
    118 +                details.active(),
    119 +                details.version(),
    120 +                details.createdAt(),
    121 +                details.updatedAt()
    122 +        );
    123 +    }
    124 +}
    125 +

• Edited 3 files (+84 -0)
  └ sri bank/services/config-server-service/src/main/resources/config-repo/notification-service-dev.yml (+28 -0)
     1 +server:
     2 +  port: ${NOTIFICATION_PORT:8089}
     3 +
     4 +spring:
     5 +  application:
     6 +    name: notification-service
     7 +  datasource:
     8 +    url: ${NOTIFICATION_DB_URL:jdbc:mysql://localhost:3306/sribank_notification?createDatabaseIfNotExist=true&useSSL=false&allowPublicKe
        yRetrieval=true&serverTimezone=UTC}
     9 +    username: ${NOTIFICATION_DB_USERNAME:root}
    10 +    password: ${NOTIFICATION_DB_PASSWORD:nanna32100}
    11 +  jpa:
    12 +    hibernate:
    13 +      ddl-auto: validate
    14 +    properties:
    15 +      hibernate:
    16 +        dialect: org.hibernate.dialect.MySQL8Dialect
    17 +        format_sql: true
    18 +    open-in-view: false
    19 +  flyway:
    20 +    enabled: true
    21 +    locations: classpath:db/migration
    22 +
    23 +management:
    24 +  endpoints:
    25 +    web:
    26 +      exposure:
    27 +        include: health,info
    28 +

  └ sri bank/services/config-server-service/src/main/resources/config-repo/notification-service-prod.yml (+28 -0)
     1 +server:
     2 +  port: ${NOTIFICATION_PORT:8089}
     3 +
     4 +spring:
     5 +  application:
     6 +    name: notification-service
     7 +  datasource:
     8 +    url: ${NOTIFICATION_DB_URL:jdbc:mysql://localhost:3306/sribank_notification_prod?createDatabaseIfNotExist=true&useSSL=false&allowPub
        licKeyRetrieval=true&serverTimezone=UTC}
     9 +    username: ${NOTIFICATION_DB_USERNAME:root}
    10 +    password: ${NOTIFICATION_DB_PASSWORD:nanna32100}
    11 +  jpa:
    12 +    hibernate:
    13 +      ddl-auto: validate
    14 +    properties:
    15 +      hibernate:
    16 +        dialect: org.hibernate.dialect.MySQL8Dialect
    17 +        format_sql: true
    18 +    open-in-view: false
    19 +  flyway:
    20 +    enabled: true
    21 +    locations: classpath:db/migration
    22 +
    23 +management:
    24 +  endpoints:
    25 +    web:
    26 +      exposure:
    27 +        include: health,info
    28 +

  └ sri bank/services/config-server-service/src/main/resources/config-repo/notification-service-qa.yml (+28 -0)
     1 +server:
     2 +  port: ${NOTIFICATION_PORT:8089}
     3 +
     4 +spring:
     5 +  application:
     6 +    name: notification-service
     7 +  datasource:
     8 +    url: ${NOTIFICATION_DB_URL:jdbc:mysql://localhost:3306/sribank_notification_qa?createDatabaseIfNotExist=true&useSSL=false&allowPubli
        cKeyRetrieval=true&serverTimezone=UTC}
     9 +    username: ${NOTIFICATION_DB_USERNAME:root}
    10 +    password: ${NOTIFICATION_DB_PASSWORD:nanna32100}
    11 +  jpa:
    12 +    hibernate:
    13 +      ddl-auto: validate
    14 +    properties:
    15 +      hibernate:
    16 +        dialect: org.hibernate.dialect.MySQL8Dialect
    17 +        format_sql: true
    18 +    open-in-view: false
    19 +  flyway:
    20 +    enabled: true
    21 +    locations: classpath:db/migration
    22 +
    23 +management:
    24 +  endpoints:
    25 +    web:
    26 +      exposure:
    27 +        include: health,info
    28 +

• Edited sri bank/services/notification-service/.env.example (+6 -1)
    1 -SPRING_PROFILES_ACTIVE=local
    1 +NOTIFICATION_PORT=8089
    2 +NOTIFICATION_DB_URL=jdbc:mysql://localhost:3306/sribank_notification?createDatabaseIfNotExist=true&useSSL=false&allowPublicKeyRetrieval=t
       rue&serverTimezone=UTC
    3 +NOTIFICATION_DB_USERNAME=root
    4 +NOTIFICATION_DB_PASSWORD=nanna32100
• Edited sri bank/services/notification-service/README.md (+16 -1)
     2
     3 -Service scaffold created. Implementation starts in Day 1+.
     3 +Dynamic notification template system is implemented.
     4 +
     5 +## Endpoints
     6 +
     7 +- `POST /api/v1/notification-templates`
     8 +- `PUT /api/v1/notification-templates/{templateId}`
     9 +- `GET /api/v1/notification-templates/{templateId}`
    10 +- `GET /api/v1/notification-templates?templateKey=&channel=&locale=`
    11 +- `POST /api/v1/notification-templates/render`
    12 +
    13 +## Template placeholders
    14 +
    15 +Use `{{variableName}}` syntax in subject/body.
    16 +
    17 +Example body:
    18 +`Hi {{firstName}}, your transaction of {{amount}} is successful.`

─ Worked for 3m 12s ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

• I’ve finished the feature implementation and config wiring. I’m doing a quick code sanity scan (rg + targeted file checks) to catch any
  obvious syntax/structure issues before you run it locally.

• Running rg --files services/notification-service/src/main/java | sort

• Running cat services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/controller/
  │ NotificationTemplateController.java

• Running cat services/notification-service/src/main/resources/db/migration/V1__init.sql

• Running cat services/notification-service/src/main/resources/application.yml

• Ran cat services/notification-service/src/main/resources/application.yml
  └ server:
      port: ${NOTIFICATION_PORT:8089}
    … +44 lines
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\devblackops_icon.xml' is denied.
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\prefs.xml' is denied.

• Ran cat services/notification-service/src/main/resources/db/migration/V1__init.sql
  └ CREATE TABLE notification_template (
        id BINARY(16) NOT NULL PRIMARY KEY,
    … +28 lines
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\devblackops_icon.xml' is denied.
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\prefs.xml' is denied.

• Ran cat services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/controller/
  │ NotificationTemplateController.java
  └ package com.sribank.notificationservice.interfaces.rest.controller;

    … +137 lines
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\devblackops_icon.xml' is denied.
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\prefs.xml' is denied.

• Ran rg --files services/notification-service/src/main/java | sort
  └ services/notification-service/src/main/java\com\sribank\notificationservice\application\command\CreateTemplateCommand.java
    services/notification-service/src/main/java\com\sribank\notificationservice\application\command\RenderTemplateCommand.java
    … +40 lines
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\devblackops_icon.xml' is denied.
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\prefs.xml' is denied.

• Ran cat services/notification-service/src/main/java/com/sribank/notificationservice/infrastructure/persistence/repository/
  │ JpaNotificationTemplateRepositoryAdapter.java
  └ package com.sribank.notificationservice.infrastructure.persistence.repository;

    … +88 lines
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\devblackops_icon.xml' is denied.
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\prefs.xml' is denied.

────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

• I’m recording this as a new daily log entry (2026-04-14-02) so your history stays chronological after switching from wallet to notification
  service.

• Added Interview notes/project/02-daily-log/2026-04-14-02.md (+29 -0)
     1 +# 2026-04-14-02
     2 +## Notification Service - Dynamic Template System (Task 1)
     6 +* Implemented DB-driven dynamic template management:
     7 +  - Templates are stored in database (`notification_template` table).
     8 +  - Templates can be created/updated at runtime without redeploying service.
     9 +  - Version is incremented on every update.
    10 +
    11 +* Added Notification Template APIs:
    12 +  - `POST /api/v1/notification-templates`
    13 +  - `PUT /api/v1/notification-templates/{templateId}`
    14 +  - `GET /api/v1/notification-templates/{templateId}`
    15 +  - `GET /api/v1/notification-templates?templateKey=&channel=&locale=`
    16 +  - `POST /api/v1/notification-templates/render`
    17 +
    18 +* Added render-preview capability:
    19 +  - Supports placeholder interpolation using `{{variableName}}`.
    20 +  - Missing variables are left unchanged in output.
    21 +
    22 +* Added config + infra foundation:
    23 +  - Spring Boot app setup for notification-service (`web`, `validation`, `jpa`, `flyway`, `mysql`, `config-client`, `actuator`).
    24 +  - Flyway migration `V1__init.sql` created table and indexes.
    25 +  - Config server profile files added:
    26 +    - `notification-service-dev.yml`
    27 +    - `notification-service-qa.yml`
    28 +    - `notification-service-prod.yml`
    29 +

• Ran $env:MAVEN_OPTS='-Duser.home=C:\Users\CodexSandboxOffline\.codex\.sandbox\cwd\795483cf20740eb6'; mvn -pl services/notification-service
  │ -DskipTests -Dmaven.repo.local=C:\Users\CodexSandboxOffline\.codex\.sandbox\cwd\795483cf20740eb6\.m2\repository compile
  └ [INFO] Scanning for projects...
    Downloading from central:
    … +61 lines
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\devblackops_icon.xml' is denied.
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\prefs.xml' is denied.

────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

• Implemented. I stopped wallet work and switched to Notification & Alert Service Task 1: dynamic templates from DB, editable without redeploy.

  What I built

  1. Bootstrapped notification-service as real Spring Boot service (not scaffold)

  - [pom.xml](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-service\pom.xml)
  - [NotificationServiceApplication.java](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-
    service\src\main\java\com\sribank\notificationservice\NotificationServiceApplication.java)
  - [application.yml](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-service\src\main\resources\application.yml)

  2. Added DB schema for dynamic templates

  - [V1__init.sql](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-service\src\main\resources\db\migration\V1__init.sql)
  - Table: notification_template with unique key (template_key, channel, locale), active, version, timestamps.

  3. Implemented template domain + persistence + use cases

  - Domain model/repository:
      - [NotificationTemplate.java](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-
        service\src\main\java\com\sribank\notificationservice\domain\model\NotificationTemplate.java)
      - [NotificationChannel.java](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-
        service\src\main\java\com\sribank\notificationservice\domain\model\NotificationChannel.java)
  - JPA adapter:
      - [NotificationTemplateEntity.java](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-
        service\src\main\java\com\sribank\notificationservice\infrastructure\persistence\entity\NotificationTemplateEntity.java)
      - [JpaNotificationTemplateRepositoryAdapter.java](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-
        service\src\main\java\com\sribank\notificationservice\infrastructure\persistence\repository\JpaNotificationTemplateRepositoryAdapter.jav
        a)
  - Use cases:
      - create, update, get, list, render

  4. Implemented runtime rendering ({{variable}})

  - [TemplateRenderer.java](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-
    service\src\main\java\com\sribank\notificationservice\application\service\TemplateRenderer.java)
  - [RenderTemplateUseCase.java](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-
    service\src\main\java\com\sribank\notificationservice\application\usecase\RenderTemplateUseCase.java)

  5. Added REST APIs

  - [NotificationTemplateController.java](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-
    service\src\main\java\com\sribank\notificationservice\interfaces\rest\controller\NotificationTemplateController.java)
  - Endpoints:
      - POST /api/v1/notification-templates
      - PUT /api/v1/notification-templates/{templateId}
      - GET /api/v1/notification-templates/{templateId}
      - GET /api/v1/notification-templates?templateKey=&channel=&locale=
      - POST /api/v1/notification-templates/render
  - Error handling:
      - [GlobalExceptionHandler.java](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-
        service\src\main\java\com\sribank\notificationservice\interfaces\rest\GlobalExceptionHandler.java)

  6. Config-server profiles for notification-service

  - [notification-service-dev.yml](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\config-server-service\src\main\resources\config-
    repo\notification-service-dev.yml)
  - [notification-service-qa.yml](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\config-server-service\src\main\resources\config-
    repo\notification-service-qa.yml)
  - [notification-service-prod.yml](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\config-server-service\src\main\resources\config-
    repo\notification-service-prod.yml)

  7. Updated module docs/env and daily log

  - [.env.example](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-service.env.example)
  - [README.md](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-service\README.md)
  - [2026-04-14-02.md](C:\Users\Sai\Desktop\WORK\interview prep\Interview notes\project\02-daily-log\2026-04-14-02.md)

  Verification status

  - I could not compile in this sandbox due blocked Maven network access to repo.maven.apache.org.
  - Please run locally.

  Run locally (your machine)

  cd "C:\Users\Sai\Desktop\WORK\interview prep\sri bank"
  $env:SPRING_PROFILES_ACTIVE="dev"
  $env:CONFIG_SERVER_URL="http://localhost:8888"
  mvn -pl services/notification-service -Dmaven.repo.local=C:\Users\Sai\.m2\repository spring-boot:run
  Quick API test payloads

  1. Create template

    "channel": "EMAIL",
    "locale": "en-IN",
    "subjectTemplate": "Transaction alert for {{firstName}}",
  }

  2. Render template

  {
    "templateKey": "TXN_SUCCESS",
    "channel": "EMAIL",
    "locale": "en-IN",
    "variables": {
      "firstName": "Sai",
      "amount": "1500.00",
      "walletId": "WAL-12345"
    }
  }

  Next step if you want: I’ll add event-driven trigger flow (consume event -> pick template by key/channel/locale -> render -> dispatch via
  email/sms/push adapter).


› implement a user preference module where customers can choose which notifications they want to receive and through which channels like SMS or
  email.


• I’ll implement this inside notification-service now with a DB-backed user preference module: schema + domain/usecases + REST APIs so users can
  set notification type/channel preferences (SMS/EMAIL/PUSH) and fetch them later.

• Running ls services/notification-service/src/main/resources/db/migration

• Ran rg --files services/notification-service/src/main/java | sort
  └ services/notification-service/src/main/java\com\sribank\notificationservice\application\command\CreateTemplateCommand.java
    services/notification-service/src/main/java\com\sribank\notificationservice\application\command\RenderTemplateCommand.java
    … +40 lines
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\devblackops_icon.xml' is denied.
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\prefs.xml' is denied.

• Ran ls services/notification-service/src/main/resources/db/migration
  └
            Directory: C:\Users\CodexSandboxOffline\.codex\.sandbox\cwd\c49acc8189643c19\sri
    … +21 lines
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\devblackops_icon.xml' is denied.
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\prefs.xml' is denied.

────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

• I’m adding a V2 migration and a dedicated preference model now (notification_type + channel + enabled) with endpoints under /api/v1/users/
  {userId}/notification-preferences. This gives users channel-level control (SMS/EMAIL/PUSH) per notification type.

• Added sri bank/services/notification-service/src/main/resources/db/migration/V2__user_notification_preferences.sql (+13 -0)
     1 +CREATE TABLE user_notification_preference (
     2 +    id BINARY(16) NOT NULL PRIMARY KEY,
     3 +    user_id BINARY(16) NOT NULL,
     4 +    notification_type VARCHAR(100) NOT NULL,
     5 +    channel VARCHAR(20) NOT NULL,
     6 +    enabled BOOLEAN NOT NULL,
     7 +    created_at TIMESTAMP NOT NULL,
     8 +    updated_at TIMESTAMP NOT NULL,
     9 +    CONSTRAINT uk_user_notification_preference UNIQUE (user_id, notification_type, channel)
    10 +);
    11 +
    12 +CREATE INDEX idx_user_notification_preference_user
    13 +    ON user_notification_preference (user_id);

────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

• Migration is in. Next I’m adding domain, repository adapter, and use cases for get/update/decision checks.

• Edited 7 files (+259 -0)
  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/application/command/
UpsertUserNotificationPreferencesCommand.java (+12 -0)
     1 +package com.sribank.notificationservice.application.command;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +
     5 +import java.util.List;
     6 +import java.util.UUID;
     7 +
     8 +public record UpsertUserNotificationPreferencesCommand(UUID userId, List<PreferenceItem> preferences) {
     9 +    public record PreferenceItem(String notificationType, NotificationChannel channel, boolean enabled) {
    10 +    }
    11 +}
    12 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/application/dto/UserNotificationPreferenceDetails.java
(+16 -0)
     1 +package com.sribank.notificationservice.application.dto;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +
     5 +import java.time.Instant;
     6 +import java.util.UUID;
     7 +
     8 +public record UserNotificationPreferenceDetails(UUID id,
     9 +                                                UUID userId,
    10 +                                                String notificationType,
    11 +                                                NotificationChannel channel,
    12 +                                                boolean enabled,
    13 +                                                Instant createdAt,
    14 +                                                Instant updatedAt) {
    15 +}
    16 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/application/usecase/
GetUserNotificationPreferencesUseCase.java (+40 -0)
     1 +package com.sribank.notificationservice.application.usecase;
     2 +
     3 +import com.sribank.notificationservice.application.dto.UserNotificationPreferenceDetails;
     4 +import com.sribank.notificationservice.domain.model.UserNotificationPreference;
     5 +import com.sribank.notificationservice.domain.repository.UserNotificationPreferenceRepository;
     6 +import org.springframework.stereotype.Service;
     7 +import org.springframework.transaction.annotation.Transactional;
     8 +
     9 +import java.util.List;
    10 +import java.util.UUID;
    11 +
    12 +@Service
    13 +public class GetUserNotificationPreferencesUseCase {
    14 +
    15 +    private final UserNotificationPreferenceRepository preferenceRepository;
    16 +
    17 +    public GetUserNotificationPreferencesUseCase(UserNotificationPreferenceRepository preferenceRepository) {
    18 +        this.preferenceRepository = preferenceRepository;
    19 +    }
    20 +
    21 +    @Transactional(readOnly = true)
    22 +    public List<UserNotificationPreferenceDetails> execute(UUID userId) {
    23 +        return preferenceRepository.findByUserId(userId).stream()
    24 +                .map(this::toDetails)
    25 +                .toList();
    26 +    }
    27 +
    28 +    private UserNotificationPreferenceDetails toDetails(UserNotificationPreference preference) {
    29 +        return new UserNotificationPreferenceDetails(
    30 +                preference.getId(),
    31 +                preference.getUserId(),
    32 +                preference.getNotificationType(),
    33 +                preference.getChannel(),
    34 +                preference.isEnabled(),
    35 +                preference.getCreatedAt(),
    36 +                preference.getUpdatedAt()
    37 +        );
    38 +    }
    39 +}
    40 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/application/usecase/IsNotificationEnabledUseCase.java
(+31 -0)
     1 +package com.sribank.notificationservice.application.usecase;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +import com.sribank.notificationservice.domain.repository.UserNotificationPreferenceRepository;
     5 +import org.springframework.stereotype.Service;
     6 +import org.springframework.transaction.annotation.Transactional;
     7 +
     8 +import java.util.Locale;
     9 +import java.util.UUID;
    10 +
    11 +@Service
    12 +public class IsNotificationEnabledUseCase {
    13 +
    14 +    private final UserNotificationPreferenceRepository preferenceRepository;
    15 +
    16 +    public IsNotificationEnabledUseCase(UserNotificationPreferenceRepository preferenceRepository) {
    17 +        this.preferenceRepository = preferenceRepository;
    18 +    }
    19 +
    20 +    @Transactional(readOnly = true)
    21 +    public boolean execute(UUID userId, String notificationType, NotificationChannel channel) {
    22 +        return preferenceRepository.findByUserIdAndNotificationTypeAndChannel(
    23 +                        userId,
    24 +                        notificationType.toUpperCase(Locale.ROOT),
    25 +                        channel
    26 +                )
    27 +                .map(preference -> preference.isEnabled())
    28 +                .orElse(true);
    29 +    }
    30 +}
    31 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/application/usecase/
UpsertUserNotificationPreferencesUseCase.java (+88 -0)
     1 +package com.sribank.notificationservice.application.usecase;
     2 +
     3 +import com.sribank.notificationservice.application.command.UpsertUserNotificationPreferencesCommand;
     4 +import com.sribank.notificationservice.application.dto.UserNotificationPreferenceDetails;
     5 +import com.sribank.notificationservice.domain.model.UserNotificationPreference;
     6 +import com.sribank.notificationservice.domain.repository.UserNotificationPreferenceRepository;
     7 +import org.springframework.stereotype.Service;
     8 +import org.springframework.transaction.annotation.Transactional;
     9 +
    10 +import java.time.Instant;
    11 +import java.util.ArrayList;
    12 +import java.util.List;
    13 +import java.util.Locale;
    14 +import java.util.Map;
    15 +import java.util.UUID;
    16 +import java.util.function.Function;
    17 +import java.util.stream.Collectors;
    18 +
    19 +@Service
    20 +public class UpsertUserNotificationPreferencesUseCase {
    21 +
    22 +    private final UserNotificationPreferenceRepository preferenceRepository;
    23 +
    24 +    public UpsertUserNotificationPreferencesUseCase(UserNotificationPreferenceRepository preferenceRepository) {
    25 +        this.preferenceRepository = preferenceRepository;
    26 +    }
    27 +
    28 +    @Transactional
    29 +    public List<UserNotificationPreferenceDetails> execute(UpsertUserNotificationPreferencesCommand command) {
    30 +        List<UserNotificationPreference> existing = preferenceRepository.findByUserId(command.userId());
    31 +        Map<String, UserNotificationPreference> existingMap = existing.stream()
    32 +                .collect(Collectors.toMap(this::key, Function.identity()));
    33 +
    34 +        Instant now = Instant.now();
    35 +        List<UserNotificationPreference> upserts = new ArrayList<>();
    36 +        for (UpsertUserNotificationPreferencesCommand.PreferenceItem item : command.preferences()) {
    37 +            String normalizedType = item.notificationType().toUpperCase(Locale.ROOT);
    38 +            String key = key(normalizedType, item.channel().name());
    39 +            UserNotificationPreference found = existingMap.get(key);
    40 +            if (found == null) {
    41 +                upserts.add(new UserNotificationPreference(
    42 +                        UUID.randomUUID(),
    43 +                        command.userId(),
    44 +                        normalizedType,
    45 +                        item.channel(),
    46 +                        item.enabled(),
    47 +                        now,
    48 +                        now
    49 +                ));
    50 +            } else {
    51 +                upserts.add(new UserNotificationPreference(
    52 +                        found.getId(),
    53 +                        found.getUserId(),
    54 +                        normalizedType,
    55 +                        found.getChannel(),
    56 +                        item.enabled(),
    57 +                        found.getCreatedAt(),
    58 +                        now
    59 +                ));
    60 +            }
    61 +        }
    62 +
    63 +        return preferenceRepository.saveAll(upserts).stream()
    64 +                .map(this::toDetails)
    65 +                .toList();
    66 +    }
    67 +
    68 +    private String key(UserNotificationPreference preference) {
    69 +        return key(preference.getNotificationType(), preference.getChannel().name());
    70 +    }
    71 +
    72 +    private String key(String notificationType, String channel) {
    73 +        return notificationType + "|" + channel;
    74 +    }
    75 +
    76 +    private UserNotificationPreferenceDetails toDetails(UserNotificationPreference preference) {
    77 +        return new UserNotificationPreferenceDetails(
    78 +                preference.getId(),
    79 +                preference.getUserId(),
    80 +                preference.getNotificationType(),
    81 +                preference.getChannel(),
    82 +                preference.isEnabled(),
    83 +                preference.getCreatedAt(),
    84 +                preference.getUpdatedAt()
    85 +        );
    86 +    }
    87 +}
    88 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/domain/model/UserNotificationPreference.java (+54 -0)
     1 +package com.sribank.notificationservice.domain.model;
     2 +
     3 +import java.time.Instant;
     4 +import java.util.UUID;
     5 +
     6 +public class UserNotificationPreference {
     7 +    private final UUID id;
     8 +    private final UUID userId;
     9 +    private final String notificationType;
    10 +    private final NotificationChannel channel;
    11 +    private final boolean enabled;
    12 +    private final Instant createdAt;
    13 +    private final Instant updatedAt;
    14 +
    15 +    public UserNotificationPreference(UUID id, UUID userId, String notificationType, NotificationChannel channel,
    16 +                                      boolean enabled, Instant createdAt, Instant updatedAt) {
    17 +        this.id = id;
    18 +        this.userId = userId;
    19 +        this.notificationType = notificationType;
    20 +        this.channel = channel;
    21 +        this.enabled = enabled;
    22 +        this.createdAt = createdAt;
    23 +        this.updatedAt = updatedAt;
    24 +    }
    25 +
    26 +    public UUID getId() {
    27 +        return id;
    28 +    }
    29 +
    30 +    public UUID getUserId() {
    31 +        return userId;
    32 +    }
    33 +
    34 +    public String getNotificationType() {
    35 +        return notificationType;
    36 +    }
    37 +
    38 +    public NotificationChannel getChannel() {
    39 +        return channel;
    40 +    }
    41 +
    42 +    public boolean isEnabled() {
    43 +        return enabled;
    44 +    }
    45 +
    46 +    public Instant getCreatedAt() {
    47 +        return createdAt;
    48 +    }
    49 +
    50 +    public Instant getUpdatedAt() {
    51 +        return updatedAt;
    52 +    }
    53 +}
    54 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/domain/repository/
UserNotificationPreferenceRepository.java (+18 -0)
     1 +package com.sribank.notificationservice.domain.repository;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +import com.sribank.notificationservice.domain.model.UserNotificationPreference;
     5 +
     6 +import java.util.List;
     7 +import java.util.Optional;
     8 +import java.util.UUID;
     9 +
    10 +public interface UserNotificationPreferenceRepository {
    11 +    List<UserNotificationPreference> saveAll(List<UserNotificationPreference> preferences);
    12 +
    13 +    List<UserNotificationPreference> findByUserId(UUID userId);
    14 +
    15 +    Optional<UserNotificationPreference> findByUserIdAndNotificationTypeAndChannel(UUID userId, String notificationType,
    16 +                                                                                    NotificationChannel channel);
    17 +}
    18 +

─ Worked for 1m 39s ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

• Use cases are in place. I’m now wiring persistence entity/repository adapter and REST endpoints (get/update/decision).

• Edited 3 files (+185 -0)
  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/infrastructure/persistence/entity/
UserNotificationPreferenceEntity.java (+101 -0)
      1 +package com.sribank.notificationservice.infrastructure.persistence.entity;
      2 +
      3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
      4 +import jakarta.persistence.Column;
      5 +import jakarta.persistence.Entity;
      6 +import jakarta.persistence.EnumType;
      7 +import jakarta.persistence.Enumerated;
      8 +import jakarta.persistence.Id;
      9 +import jakarta.persistence.Table;
     10 +import jakarta.persistence.UniqueConstraint;
     11 +
     12 +import java.time.Instant;
     13 +import java.util.UUID;
     14 +
     15 +@Entity
     16 +@Table(name = "user_notification_preference", uniqueConstraints = {
     17 +        @UniqueConstraint(name = "uk_user_notification_preference", columnNames = {
     18 +                "user_id", "notification_type", "channel"
     19 +        })
     20 +})
     21 +public class UserNotificationPreferenceEntity {
     22 +    @Id
     23 +    @Column(nullable = false)
     24 +    private UUID id;
     25 +
     26 +    @Column(name = "user_id", nullable = false)
     27 +    private UUID userId;
     28 +
     29 +    @Column(name = "notification_type", nullable = false, length = 100)
     30 +    private String notificationType;
     31 +
     32 +    @Enumerated(EnumType.STRING)
     33 +    @Column(nullable = false, length = 20)
     34 +    private NotificationChannel channel;
     35 +
     36 +    @Column(nullable = false)
     37 +    private boolean enabled;
     38 +
     39 +    @Column(name = "created_at", nullable = false)
     40 +    private Instant createdAt;
     41 +
     42 +    @Column(name = "updated_at", nullable = false)
     43 +    private Instant updatedAt;
     44 +
     45 +    public UUID getId() {
     46 +        return id;
     47 +    }
     48 +
     49 +    public void setId(UUID id) {
     50 +        this.id = id;
     51 +    }
     52 +
     53 +    public UUID getUserId() {
     54 +        return userId;
     55 +    }
     56 +
     57 +    public void setUserId(UUID userId) {
     58 +        this.userId = userId;
     59 +    }
     60 +
     61 +    public String getNotificationType() {
     62 +        return notificationType;
     63 +    }
     64 +
     65 +    public void setNotificationType(String notificationType) {
     66 +        this.notificationType = notificationType;
     67 +    }
     68 +
     69 +    public NotificationChannel getChannel() {
     70 +        return channel;
     71 +    }
     72 +
     73 +    public void setChannel(NotificationChannel channel) {
     74 +        this.channel = channel;
     75 +    }
     76 +
     77 +    public boolean isEnabled() {
     78 +        return enabled;
     79 +    }
     80 +
     81 +    public void setEnabled(boolean enabled) {
     82 +        this.enabled = enabled;
     83 +    }
     84 +
     85 +    public Instant getCreatedAt() {
     86 +        return createdAt;
     87 +    }
     88 +
     89 +    public void setCreatedAt(Instant createdAt) {
     90 +        this.createdAt = createdAt;
     91 +    }
     92 +
     93 +    public Instant getUpdatedAt() {
     94 +        return updatedAt;
     95 +    }
     96 +
     97 +    public void setUpdatedAt(Instant updatedAt) {
     98 +        this.updatedAt = updatedAt;
     99 +    }
    100 +}
    101 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/infrastructure/persistence/repository/
JpaUserNotificationPreferenceRepositoryAdapter.java (+66 -0)
     1 +package com.sribank.notificationservice.infrastructure.persistence.repository;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +import com.sribank.notificationservice.domain.model.UserNotificationPreference;
     5 +import com.sribank.notificationservice.domain.repository.UserNotificationPreferenceRepository;
     6 +import com.sribank.notificationservice.infrastructure.persistence.entity.UserNotificationPreferenceEntity;
     7 +import org.springframework.stereotype.Repository;
     8 +
     9 +import java.util.List;
    10 +import java.util.Optional;
    11 +import java.util.UUID;
    12 +
    13 +@Repository
    14 +public class JpaUserNotificationPreferenceRepositoryAdapter implements UserNotificationPreferenceRepository {
    15 +
    16 +    private final SpringDataUserNotificationPreferenceRepository springDataRepository;
    17 +
    18 +    public JpaUserNotificationPreferenceRepositoryAdapter(
    19 +            SpringDataUserNotificationPreferenceRepository springDataRepository) {
    20 +        this.springDataRepository = springDataRepository;
    21 +    }
    22 +
    23 +    @Override
    24 +    public List<UserNotificationPreference> saveAll(List<UserNotificationPreference> preferences) {
    25 +        List<UserNotificationPreferenceEntity> entities = preferences.stream().map(this::toEntity).toList();
    26 +        return springDataRepository.saveAll(entities).stream().map(this::toDomain).toList();
    27 +    }
    28 +
    29 +    @Override
    30 +    public List<UserNotificationPreference> findByUserId(UUID userId) {
    31 +        return springDataRepository.findByUserId(userId).stream().map(this::toDomain).toList();
    32 +    }
    33 +
    34 +    @Override
    35 +    public Optional<UserNotificationPreference> findByUserIdAndNotificationTypeAndChannel(UUID userId,
    36 +                                                                                           String notificationType,
    37 +                                                                                           NotificationChannel channel) {
    38 +        return springDataRepository.findByUserIdAndNotificationTypeAndChannel(userId, notificationType, channel)
    39 +                .map(this::toDomain);
    40 +    }
    41 +
    42 +    private UserNotificationPreferenceEntity toEntity(UserNotificationPreference preference) {
    43 +        UserNotificationPreferenceEntity entity = new UserNotificationPreferenceEntity();
    44 +        entity.setId(preference.getId());
    45 +        entity.setUserId(preference.getUserId());
    46 +        entity.setNotificationType(preference.getNotificationType());
    47 +        entity.setChannel(preference.getChannel());
    48 +        entity.setEnabled(preference.isEnabled());
    49 +        entity.setCreatedAt(preference.getCreatedAt());
    50 +        entity.setUpdatedAt(preference.getUpdatedAt());
    51 +        return entity;
    52 +    }
    53 +
    54 +    private UserNotificationPreference toDomain(UserNotificationPreferenceEntity entity) {
    55 +        return new UserNotificationPreference(
    56 +                entity.getId(),
    57 +                entity.getUserId(),
    58 +                entity.getNotificationType(),
    59 +                entity.getChannel(),
    60 +                entity.isEnabled(),
    61 +                entity.getCreatedAt(),
    62 +                entity.getUpdatedAt()
    63 +        );
    64 +    }
    65 +}
    66 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/infrastructure/persistence/repository/
SpringDataUserNotificationPreferenceRepository.java (+18 -0)
     1 +package com.sribank.notificationservice.infrastructure.persistence.repository;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +import com.sribank.notificationservice.infrastructure.persistence.entity.UserNotificationPreferenceEntity;
     5 +import org.springframework.data.jpa.repository.JpaRepository;
     6 +
     7 +import java.util.List;
     8 +import java.util.Optional;
     9 +import java.util.UUID;
    10 +
    11 +public interface SpringDataUserNotificationPreferenceRepository extends JpaRepository<UserNotificationPreferenceEntity, UUID> {
    12 +    List<UserNotificationPreferenceEntity> findByUserId(UUID userId);
    13 +
    14 +    Optional<UserNotificationPreferenceEntity> findByUserIdAndNotificationTypeAndChannel(UUID userId,
    15 +                                                                                          String notificationType,
    16 +                                                                                          NotificationChannel channel);
    17 +}
    18 +

• Edited 6 files (+146 -0)
  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/controller/
UserNotificationPreferenceController.java (+88 -0)
     1 +package com.sribank.notificationservice.interfaces.rest.controller;
     2 +
     3 +import com.sribank.notificationservice.application.command.UpsertUserNotificationPreferencesCommand;
     4 +import com.sribank.notificationservice.application.dto.UserNotificationPreferenceDetails;
     5 +import com.sribank.notificationservice.application.usecase.GetUserNotificationPreferencesUseCase;
     6 +import com.sribank.notificationservice.application.usecase.IsNotificationEnabledUseCase;
     7 +import com.sribank.notificationservice.application.usecase.UpsertUserNotificationPreferencesUseCase;
     8 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     9 +import com.sribank.notificationservice.interfaces.rest.request.UpsertUserNotificationPreferencesRequest;
    10 +import com.sribank.notificationservice.interfaces.rest.response.NotificationDecisionResponse;
    11 +import com.sribank.notificationservice.interfaces.rest.response.UserNotificationPreferenceItemResponse;
    12 +import com.sribank.notificationservice.interfaces.rest.response.UserNotificationPreferencesResponse;
    13 +import jakarta.validation.Valid;
    14 +import org.springframework.web.bind.annotation.GetMapping;
    15 +import org.springframework.web.bind.annotation.PathVariable;
    16 +import org.springframework.web.bind.annotation.PutMapping;
    17 +import org.springframework.web.bind.annotation.RequestBody;
    18 +import org.springframework.web.bind.annotation.RequestMapping;
    19 +import org.springframework.web.bind.annotation.RequestParam;
    20 +import org.springframework.web.bind.annotation.RestController;
    21 +
    22 +import java.util.List;
    23 +import java.util.UUID;
    24 +
    25 +@RestController
    26 +@RequestMapping("/api/v1/users/{userId}/notification-preferences")
    27 +public class UserNotificationPreferenceController {
    28 +
    29 +    private final UpsertUserNotificationPreferencesUseCase upsertUseCase;
    30 +    private final GetUserNotificationPreferencesUseCase getUseCase;
    31 +    private final IsNotificationEnabledUseCase isNotificationEnabledUseCase;
    32 +
    33 +    public UserNotificationPreferenceController(UpsertUserNotificationPreferencesUseCase upsertUseCase,
    34 +                                                GetUserNotificationPreferencesUseCase getUseCase,
    35 +                                                IsNotificationEnabledUseCase isNotificationEnabledUseCase) {
    36 +        this.upsertUseCase = upsertUseCase;
    37 +        this.getUseCase = getUseCase;
    38 +        this.isNotificationEnabledUseCase = isNotificationEnabledUseCase;
    39 +    }
    40 +
    41 +    @PutMapping
    42 +    public UserNotificationPreferencesResponse upsertPreferences(@PathVariable UUID userId,
    43 +                                                                 @Valid @RequestBody UpsertUserNotificationPreferencesRequest request) {
    44 +        List<UpsertUserNotificationPreferencesCommand.PreferenceItem> items = request.preferences().stream()
    45 +                .map(item -> new UpsertUserNotificationPreferencesCommand.PreferenceItem(
    46 +                        item.notificationType(),
    47 +                        item.channel(),
    48 +                        item.enabled()
    49 +                ))
    50 +                .toList();
    51 +        List<UserNotificationPreferenceDetails> updated = upsertUseCase.execute(
    52 +                new UpsertUserNotificationPreferencesCommand(userId, items)
    53 +        );
    54 +        return new UserNotificationPreferencesResponse(
    55 +                userId,
    56 +                updated.stream().map(this::toItemResponse).toList()
    57 +        );
    58 +    }
    59 +
    60 +    @GetMapping
    61 +    public UserNotificationPreferencesResponse getPreferences(@PathVariable UUID userId) {
    62 +        List<UserNotificationPreferenceDetails> preferences = getUseCase.execute(userId);
    63 +        return new UserNotificationPreferencesResponse(
    64 +                userId,
    65 +                preferences.stream().map(this::toItemResponse).toList()
    66 +        );
    67 +    }
    68 +
    69 +    @GetMapping("/decision")
    70 +    public NotificationDecisionResponse isEnabled(@PathVariable UUID userId,
    71 +                                                  @RequestParam String notificationType,
    72 +                                                  @RequestParam NotificationChannel channel) {
    73 +        boolean enabled = isNotificationEnabledUseCase.execute(userId, notificationType, channel);
    74 +        return new NotificationDecisionResponse(userId, notificationType, channel, enabled);
    75 +    }
    76 +
    77 +    private UserNotificationPreferenceItemResponse toItemResponse(UserNotificationPreferenceDetails details) {
    78 +        return new UserNotificationPreferenceItemResponse(
    79 +                details.id(),
    80 +                details.notificationType(),
    81 +                details.channel(),
    82 +                details.enabled(),
    83 +                details.createdAt(),
    84 +                details.updatedAt()
    85 +        );
    86 +    }
    87 +}
    88 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/request/
UpsertUserNotificationPreferencesRequest.java (+10 -0)
     1 +package com.sribank.notificationservice.interfaces.rest.request;
     2 +
     3 +import jakarta.validation.Valid;
     4 +import jakarta.validation.constraints.NotEmpty;
     5 +
     6 +import java.util.List;
     7 +
     8 +public record UpsertUserNotificationPreferencesRequest(@NotEmpty List<@Valid UserNotificationPreferenceItemRequest> preferences) {
     9 +}
    10 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/request/
UserNotificationPreferenceItemRequest.java (+13 -0)
     1 +package com.sribank.notificationservice.interfaces.rest.request;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +import jakarta.validation.constraints.NotBlank;
     5 +import jakarta.validation.constraints.NotNull;
     6 +
     7 +public record UserNotificationPreferenceItemRequest(
     8 +        @NotBlank String notificationType,
     9 +        @NotNull NotificationChannel channel,
    10 +        @NotNull Boolean enabled
    11 +) {
    12 +}
    13 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/response/
NotificationDecisionResponse.java (+12 -0)
     1 +package com.sribank.notificationservice.interfaces.rest.response;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +
     5 +import java.util.UUID;
     6 +
     7 +public record NotificationDecisionResponse(UUID userId,
     8 +                                           String notificationType,
     9 +                                           NotificationChannel channel,
    10 +                                           boolean enabled) {
    11 +}
    12 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/response/
UserNotificationPreferenceItemResponse.java (+15 -0)
     1 +package com.sribank.notificationservice.interfaces.rest.response;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +
     5 +import java.time.Instant;
     6 +import java.util.UUID;
     7 +
     8 +public record UserNotificationPreferenceItemResponse(UUID id,
     9 +                                                     String notificationType,
    10 +                                                     NotificationChannel channel,
    11 +                                                     boolean enabled,
    12 +                                                     Instant createdAt,
    13 +                                                     Instant updatedAt) {
    14 +}
    15 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/response/
UserNotificationPreferencesResponse.java (+8 -0)
    1 +package com.sribank.notificationservice.interfaces.rest.response;
    2 +
    3 +import java.util.List;
    4 +import java.util.UUID;
    5 +
    6 +public record UserNotificationPreferencesResponse(UUID userId, List<UserNotificationPreferenceItemResponse> preferences) {
    7 +}
    8 +

─ Worked for 2m 28s ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

• Preference APIs are wired. I’m updating notification-service README and adding today’s next log entry so you can track this module separately
  in your notes.

• Edited sri bank/services/notification-service/README.md (+16 -0)
    11  - `POST /api/v1/notification-templates/render`
    12 +- `PUT /api/v1/users/{userId}/notification-preferences`
    13 +- `GET /api/v1/users/{userId}/notification-preferences`
    14 +- `GET /api/v1/users/{userId}/notification-preferences/decision?notificationType=&channel=`
    15
       ⋮
    21  `Hi {{firstName}}, your transaction of {{amount}} is successful.`
    22 +
    23 +## User preference model
    24 +
    25 +Users can choose which notification type they want and via which channel.
    26 +
    27 +Example preference item:
    28 +```json
    29 +{
    30 +  "notificationType": "TXN_SUCCESS",
    34 +```

• Added Interview notes/project/02-daily-log/2026-04-14-03.md (+21 -0)
     1 +# 2026-04-14-03
     2 +## Notification Service - User Preference Module
     3 +
     4 +* Implemented user notification preferences so customers can choose:
     5 +  - which notification type they want
     6 +  - through which channel (`EMAIL`, `SMS`, `PUSH`)
     7 +  - whether each combination is enabled/disabled
     8 +
     9 +* Added Flyway migration:
    10 +  - `V2__user_notification_preferences.sql`
    11 +  - New table: `user_notification_preference`
    12 +  - Unique key: `(user_id, notification_type, channel)`
    13 +
    14 +* Added preference APIs:
    15 +  - `PUT /api/v1/users/{userId}/notification-preferences`
    16 +  - `GET /api/v1/users/{userId}/notification-preferences`
    17 +  - `GET /api/v1/users/{userId}/notification-preferences/decision?notificationType=&channel=`
    18 +
    19 +* Behavior:
    20 +  - Upsert API creates or updates preference rows.
    21 +  - Decision API returns `true` by default when no preference exists (opt-in default delivery).

• Running cat services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/controller/
  │ UserNotificationPreferenceController.java

• Running cat services/notification-service/src/main/java/com/sribank/notificationservice/infrastructure/persistence/repository/
  │ SpringDataUserNotificationPreferenceRepository.java

• Running ls services/notification-service/src/main/resources/db/migration

• Ran cat services/notification-service/src/main/java/com/sribank/notificationservice/infrastructure/persistence/repository/
  │ SpringDataUserNotificationPreferenceRepository.java
  └ package com.sribank.notificationservice.infrastructure.persistence.repository;

    … +30 lines
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\devblackops_icon.xml' is denied.
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\prefs.xml' is denied.

• Ran ls services/notification-service/src/main/resources/db/migration
  └
            Directory: C:\Users\CodexSandboxOffline\.codex\.sandbox\cwd\c49acc8189643c19\sri
    … +22 lines
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\devblackops_icon.xml' is denied.
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\prefs.xml' is denied.

• Ran cat services/notification-service/src/main/java/com/sribank/notificationservice/application/usecase/
  │ UpsertUserNotificationPreferencesUseCase.java
  └ package com.sribank.notificationservice.application.usecase;

    … +100 lines
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\devblackops_icon.xml' is denied.
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\prefs.xml' is denied.

• Ran cat services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/controller/
  │ UserNotificationPreferenceController.java
  └ package com.sribank.notificationservice.interfaces.rest.controller;

    … +100 lines
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\devblackops_icon.xml' is denied.
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\prefs.xml' is denied.

─ Worked for 1m 04s ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

• I’m adding one more daily-log entry specifically for this user preference feature so your module timeline remains clear and searchable later.

• Added Interview notes/project/02-daily-log/2026-04-14-04.md (+22 -0)
     1 +# 2026-04-14-04
     2 +## Notification Service - User Preference Controls
     3 +
     4 +* Implemented a user preference module for notification delivery channels.
     5 +
     6 +* New database migration:
     7 +  - `V2__user_notification_preferences.sql`
     8 +  - Table: `user_notification_preference`
     9 +  - Unique per user + notification type + channel.
    10 +
    11 +* Customers can now choose channel preferences for each notification type:
    12 +  - `EMAIL`
    13 +  - `SMS`
    14 +  - `PUSH`
    15 +
    16 +* New APIs:
    17 +  - `PUT /api/v1/users/{userId}/notification-preferences`
    18 +  - `GET /api/v1/users/{userId}/notification-preferences`
    19 +  - `GET /api/v1/users/{userId}/notification-preferences/decision?notificationType=&channel=`
    20 +
    21 +* Decision behavior:
    22 +  - If no preference row exists for `(userId, type, channel)`, default is `enabled=true`.

────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

• Implemented. notification-service now has a User Preference module so customers can choose notification channels per notification type.

  What was added

  1. DB schema

  - [V2__user_notification_preferences.sql](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-
    service\src\main\resources\db\migration\V2__user_notification_preferences.sql)
  - Table: user_notification_preference
  - Unique key: (user_id, notification_type, channel)

  2. Domain + application

  - [UserNotificationPreference.java](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-
    service\src\main\java\com\sribank\notificationservice\domain\model\UserNotificationPreference.java)
  - [UserNotificationPreferenceRepository.java](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-
    service\src\main\java\com\sribank\notificationservice\domain\repository\UserNotificationPreferenceRepository.java)
  - [UpsertUserNotificationPreferencesUseCase.java](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-
    service\src\main\java\com\sribank\notificationservice\application\usecase\UpsertUserNotificationPreferencesUseCase.java)
  - [GetUserNotificationPreferencesUseCase.java](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-
    service\src\main\java\com\sribank\notificationservice\application\usecase\GetUserNotificationPreferencesUseCase.java)
  - [IsNotificationEnabledUseCase.java](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-
    service\src\main\java\com\sribank\notificationservice\application\usecase\IsNotificationEnabledUseCase.java)

  3. Persistence adapter

  - [UserNotificationPreferenceEntity.java](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-
    service\src\main\java\com\sribank\notificationservice\infrastructure\persistence\entity\UserNotificationPreferenceEntity.java)
  - [SpringDataUserNotificationPreferenceRepository.java](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-
    service\src\main\java\com\sribank\notificationservice\infrastructure\persistence\repository\SpringDataUserNotificationPreferenceRepository.j
    ava)
  - [JpaUserNotificationPreferenceRepositoryAdapter.java](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-
    service\src\main\java\com\sribank\notificationservice\infrastructure\persistence\repository\JpaUserNotificationPreferenceRepositoryAdapter.j
    ava)

  4. REST APIs

  - [UserNotificationPreferenceController.java](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-
    service\src\main\java\com\sribank\notificationservice\interfaces\rest\controller\UserNotificationPreferenceController.java)


  - PUT /api/v1/users/{userId}/notification-preferences
  - GET /api/v1/users/{userId}/notification-preferences
  - GET /api/v1/users/{userId}/notification-preferences/decision?notificationType=&channel=

  - [README.md](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-service\README.md)
  - [2026-04-14-04.md](C:\Users\Sai\Desktop\WORK\interview prep\Interview notes\project\02-daily-log\2026-04-14-04.md)

  - Preferences are stored by (userId, notificationType, channel).
  - Upsert API creates/updates user choices.
  - Decision API defaults to enabled=true if no preference exists.

  Example request (PUT)

  {
    "preferences": [
      { "notificationType": "TXN_SUCCESS", "channel": "EMAIL", "enabled": true },
      { "notificationType": "TXN_SUCCESS", "channel": "SMS", "enabled": false },
      { "notificationType": "LOW_BALANCE", "channel": "PUSH", "enabled": true }
    ]
  }

  I couldn’t run Maven compile in this sandbox due blocked dependency download access, so please run on your machine and I’ll fix anything
  immediately if errors appear.


› implement a retry mechanism for failed notifications using Kafka retry topics to ensure message delivery reliabilityimplemented a retry
  mechanism for failed notifications using Kafka retry topics to ensure message delivery reliability


• I’ll implement Kafka retry reliability directly in notification-service using Spring Kafka retry topics (@RetryableTopic) plus DLT handling.
  I’m first checking current notification classes so I can integrate with your existing template + preference modules cleanly.

• Running rg --files services/notification-service/src/main/java | sort

• Running cat services/notification-service/src/main/resources/application.yml

• Running cat services/config-server-service/src/main/resources/config-repo/notification-service-dev.yml

• Ran cat services/notification-service/src/main/resources/application.yml
  └ server:
      port: ${NOTIFICATION_PORT:8089}
    … +44 lines
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\devblackops_icon.xml' is denied.
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\prefs.xml' is denied.

• Ran cat services/notification-service/pom.xml
  └ <project xmlns="http://maven.apache.org/POM/4.0.0"
             xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
    … +103 lines
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\devblackops_icon.xml' is denied.
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\prefs.xml' is denied.

• Ran cat services/config-server-service/src/main/resources/config-repo/notification-service-dev.yml
  └ server:
      port: ${NOTIFICATION_PORT:8089}
    … +40 lines
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\devblackops_icon.xml' is denied.
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\prefs.xml' is denied.

• Ran rg --files services/notification-service/src/main/java | sort
  └ services/notification-service/src/main/java\com\sribank\notificationservice\application\command\CreateTemplateCommand.java
    services/notification-service/src/main/java\com\sribank\notificationservice\application\command\RenderTemplateCommand.java
    … +57 lines
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\devblackops_icon.xml' is denied.
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\prefs.xml' is denied.

─ Worked for 1m 18s ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

• I’m implementing the Kafka retry flow in three parts: dependencies/config, event consumer+retry/DLT pipeline, and a test publish endpoint so
  you can verify retries quickly from Postman.

• Edited sri bank/services/notification-service/pom.xml (+4 -0)
    58          <dependency>
    59 +            <groupId>org.springframework.kafka</groupId>
    60 +            <artifactId>spring-kafka</artifactId>
    61 +        </dependency>
    62 +        <dependency>
    63              <groupId>com.mysql</groupId>

────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

• I’ve added Kafka dependency; next I’m adding Kafka properties to local and config-server notification profiles so retry topics can be
  controlled per environment.

• Edited sri bank/services/notification-service/src/main/resources/application.yml (+23 -0)
    26      locations: classpath:db/migration
    27 +  kafka:
    28 +    bootstrap-servers: ${SPRING_KAFKA_BOOTSTRAP_SERVERS:localhost:9092}
    29 +    consumer:
    30 +      group-id: ${NOTIFICATION_KAFKA_GROUP_ID:notification-service}
    31 +      auto-offset-reset: earliest
    32 +      key-deserializer: org.apache.kafka.common.serialization.StringDeserializer
    33 +      value-deserializer: org.springframework.kafka.support.serializer.JsonDeserializer
    34 +      properties:
    35 +        spring.json.trusted.packages: "com.sribank.notificationservice.messaging"
    36 +    producer:
    37 +      key-serializer: org.apache.kafka.common.serialization.StringSerializer
    38 +      value-serializer: org.springframework.kafka.support.serializer.JsonSerializer
    39 +      properties:
    40 +        spring.json.add.type.headers: false
    41
       ⋮
    46          include: health,info
    47 +
    48 +notification:
    49 +  kafka:
    50 +    topics:
    51 +      delivery: ${NOTIFICATION_KAFKA_TOPIC_DELIVERY:sribank.notification.delivery.v1}
    52 +    retry:
    53 +      attempts: ${NOTIFICATION_KAFKA_RETRY_ATTEMPTS:4}
    54 +      delay-ms: ${NOTIFICATION_KAFKA_RETRY_DELAY_MS:2000}
    55 +      multiplier: ${NOTIFICATION_KAFKA_RETRY_MULTIPLIER:2.0}

• Edited sri bank/services/config-server-service/src/main/resources/config-repo/notification-service-dev.yml (+22 -0)
    21      locations: classpath:db/migration
    22 +  kafka:
    23 +    bootstrap-servers: ${SPRING_KAFKA_BOOTSTRAP_SERVERS:localhost:9092}
    24 +    consumer:
    25 +      group-id: ${NOTIFICATION_KAFKA_GROUP_ID:notification-service}
    26 +      auto-offset-reset: earliest
    27 +      key-deserializer: org.apache.kafka.common.serialization.StringDeserializer
    28 +      value-deserializer: org.springframework.kafka.support.serializer.JsonDeserializer
    29 +      properties:
    30 +        spring.json.trusted.packages: "com.sribank.notificationservice.messaging"
    31 +    producer:
    32 +      key-serializer: org.apache.kafka.common.serialization.StringSerializer
    33 +      value-serializer: org.springframework.kafka.support.serializer.JsonSerializer
    34 +      properties:
    35 +        spring.json.add.type.headers: false
    36
       ⋮
    42
    43 +notification:
    44 +  kafka:
    45 +    topics:
    46 +      delivery: ${NOTIFICATION_KAFKA_TOPIC_DELIVERY:sribank.notification.delivery.v1}
    47 +    retry:
    48 +      attempts: ${NOTIFICATION_KAFKA_RETRY_ATTEMPTS:4}
    49 +      delay-ms: ${NOTIFICATION_KAFKA_RETRY_DELAY_MS:2000}
    50 +      multiplier: ${NOTIFICATION_KAFKA_RETRY_MULTIPLIER:2.0}

• Edited sri bank/services/config-server-service/src/main/resources/config-repo/notification-service-qa.yml (+22 -0)
    21      locations: classpath:db/migration
    22 +  kafka:
    23 +    bootstrap-servers: ${SPRING_KAFKA_BOOTSTRAP_SERVERS:localhost:9092}
    24 +    consumer:
    25 +      group-id: ${NOTIFICATION_KAFKA_GROUP_ID:notification-service}
    26 +      auto-offset-reset: earliest
    27 +      key-deserializer: org.apache.kafka.common.serialization.StringDeserializer
    28 +      value-deserializer: org.springframework.kafka.support.serializer.JsonDeserializer
    29 +      properties:
    30 +        spring.json.trusted.packages: "com.sribank.notificationservice.messaging"
    31 +    producer:
    32 +      key-serializer: org.apache.kafka.common.serialization.StringSerializer
    33 +      value-serializer: org.springframework.kafka.support.serializer.JsonSerializer
    34 +      properties:
    35 +        spring.json.add.type.headers: false
    36
       ⋮
    42
    43 +notification:
    44 +  kafka:
    45 +    topics:
    46 +      delivery: ${NOTIFICATION_KAFKA_TOPIC_DELIVERY:sribank.notification.delivery.v1}
    47 +    retry:
    48 +      attempts: ${NOTIFICATION_KAFKA_RETRY_ATTEMPTS:4}
    49 +      delay-ms: ${NOTIFICATION_KAFKA_RETRY_DELAY_MS:2000}
    50 +      multiplier: ${NOTIFICATION_KAFKA_RETRY_MULTIPLIER:2.0}

• Edited sri bank/services/config-server-service/src/main/resources/config-repo/notification-service-prod.yml (+22 -0)
    21      locations: classpath:db/migration
    22 +  kafka:
    23 +    bootstrap-servers: ${SPRING_KAFKA_BOOTSTRAP_SERVERS:localhost:9092}
    24 +    consumer:
    25 +      group-id: ${NOTIFICATION_KAFKA_GROUP_ID:notification-service}
    26 +      auto-offset-reset: earliest
    27 +      key-deserializer: org.apache.kafka.common.serialization.StringDeserializer
    28 +      value-deserializer: org.springframework.kafka.support.serializer.JsonDeserializer
    29 +      properties:
    30 +        spring.json.trusted.packages: "com.sribank.notificationservice.messaging"
    31 +    producer:
    32 +      key-serializer: org.apache.kafka.common.serialization.StringSerializer
    33 +      value-serializer: org.springframework.kafka.support.serializer.JsonSerializer
    34 +      properties:
    35 +        spring.json.add.type.headers: false
    36
       ⋮
    42
    43 +notification:
    44 +  kafka:
    45 +    topics:
    46 +      delivery: ${NOTIFICATION_KAFKA_TOPIC_DELIVERY:sribank.notification.delivery.v1}
    47 +    retry:
    48 +      attempts: ${NOTIFICATION_KAFKA_RETRY_ATTEMPTS:4}
    49 +      delay-ms: ${NOTIFICATION_KAFKA_RETRY_DELAY_MS:2000}
    50 +      multiplier: ${NOTIFICATION_KAFKA_RETRY_MULTIPLIER:2.0}

─ Worked for 1m 14s ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

• Now I’m adding the Kafka messaging classes: event model, retryable consumer with DLT handler, dispatcher/orchestrator, and a publish endpoint
  for verification.

• Edited 6 files (+129 -0)
  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/messaging/EmailNotificationDispatcher.java (+31 -0)
     1 +package com.sribank.notificationservice.messaging;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +import org.slf4j.Logger;
     5 +import org.slf4j.LoggerFactory;
     6 +import org.springframework.stereotype.Component;
     7 +
     8 +@Component
     9 +public class EmailNotificationDispatcher implements NotificationChannelDispatcher {
    10 +    private static final Logger log = LoggerFactory.getLogger(EmailNotificationDispatcher.class);
    11 +
    12 +    @Override
    13 +    public boolean supports(NotificationChannel channel) {
    14 +        return channel == NotificationChannel.EMAIL;
    15 +    }
    16 +
    17 +    @Override
    18 +    public void dispatch(NotificationDeliveryEvent event, String subject, String body) {
    19 +        maybeFail(event);
    20 +        log.info("EMAIL sent. eventId={}, to={}, subject={}, body={}",
    21 +                event.eventId(), event.destination(), subject, body);
    22 +    }
    23 +
    24 +    private void maybeFail(NotificationDeliveryEvent event) {
    25 +        if (event.destination() != null && event.destination().contains("fail")) {
    26 +            throw new NotificationDispatchException("Simulated EMAIL dispatch failure for destination: "
    27 +                    + event.destination());
    28 +        }
    29 +    }
    30 +}
    31 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/messaging/NotificationChannelDispatcher.java (+10 -0)
     1 +package com.sribank.notificationservice.messaging;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +
     5 +public interface NotificationChannelDispatcher {
     6 +    boolean supports(NotificationChannel channel);
     7 +
     8 +    void dispatch(NotificationDeliveryEvent event, String subject, String body);
     9 +}
    10 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/messaging/NotificationDeliveryEvent.java (+19 -0)
     1 +package com.sribank.notificationservice.messaging;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +
     5 +import java.time.Instant;
     6 +import java.util.Map;
     7 +import java.util.UUID;
     8 +
     9 +public record NotificationDeliveryEvent(UUID eventId,
    10 +                                        UUID userId,
    11 +                                        String notificationType,
    12 +                                        NotificationChannel channel,
    13 +                                        String templateKey,
    14 +                                        String locale,
    15 +                                        String destination,
    16 +                                        Map<String, String> variables,
    17 +                                        Instant occurredAt) {
    18 +}
    19 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/messaging/NotificationDispatchException.java (+8 -0)
    1 +package com.sribank.notificationservice.messaging;
    2 +
    3 +public class NotificationDispatchException extends RuntimeException {
    4 +    public NotificationDispatchException(String message) {
    5 +        super(message);
    6 +    }
    7 +}
    8 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/messaging/PushNotificationDispatcher.java (+31 -0)
     1 +package com.sribank.notificationservice.messaging;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +import org.slf4j.Logger;
     5 +import org.slf4j.LoggerFactory;
     6 +import org.springframework.stereotype.Component;
     7 +
     8 +@Component
     9 +public class PushNotificationDispatcher implements NotificationChannelDispatcher {
    10 +    private static final Logger log = LoggerFactory.getLogger(PushNotificationDispatcher.class);
    11 +
    12 +    @Override
    13 +    public boolean supports(NotificationChannel channel) {
    14 +        return channel == NotificationChannel.PUSH;
    15 +    }
    16 +
    17 +    @Override
    18 +    public void dispatch(NotificationDeliveryEvent event, String subject, String body) {
    19 +        maybeFail(event);
    20 +        log.info("PUSH sent. eventId={}, to={}, title={}, body={}",
    21 +                event.eventId(), event.destination(), subject, body);
    22 +    }
    23 +
    24 +    private void maybeFail(NotificationDeliveryEvent event) {
    25 +        if (event.destination() != null && event.destination().contains("fail")) {
    26 +            throw new NotificationDispatchException("Simulated PUSH dispatch failure for destination: "
    27 +                    + event.destination());
    28 +        }
    29 +    }
    30 +}
    31 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/messaging/SmsNotificationDispatcher.java (+30 -0)
     1 +package com.sribank.notificationservice.messaging;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +import org.slf4j.Logger;
     5 +import org.slf4j.LoggerFactory;
     6 +import org.springframework.stereotype.Component;
     7 +
     8 +@Component
     9 +public class SmsNotificationDispatcher implements NotificationChannelDispatcher {
    10 +    private static final Logger log = LoggerFactory.getLogger(SmsNotificationDispatcher.class);
    11 +
    12 +    @Override
    13 +    public boolean supports(NotificationChannel channel) {
    14 +        return channel == NotificationChannel.SMS;
    15 +    }
    16 +
    17 +    @Override
    18 +    public void dispatch(NotificationDeliveryEvent event, String subject, String body) {
    19 +        maybeFail(event);
    20 +        log.info("SMS sent. eventId={}, to={}, body={}", event.eventId(), event.destination(), body);
    21 +    }
    22 +
    23 +    private void maybeFail(NotificationDeliveryEvent event) {
    24 +        if (event.destination() != null && event.destination().contains("fail")) {
    25 +            throw new NotificationDispatchException("Simulated SMS dispatch failure for destination: "
    26 +                    + event.destination());
    27 +        }
    28 +    }
    29 +}
    30 +

• Edited 3 files (+128 -0)
  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/messaging/NotificationDeliveryOrchestrator.java (+55
-0)
     1 +package com.sribank.notificationservice.messaging;
     2 +
     3 +import com.sribank.notificationservice.application.command.RenderTemplateCommand;
     4 +import com.sribank.notificationservice.application.dto.RenderedNotification;
     5 +import com.sribank.notificationservice.application.usecase.IsNotificationEnabledUseCase;
     6 +import com.sribank.notificationservice.application.usecase.RenderTemplateUseCase;
     7 +import org.slf4j.Logger;
     8 +import org.slf4j.LoggerFactory;
     9 +import org.springframework.stereotype.Service;
    10 +
    11 +import java.util.List;
    12 +import java.util.Map;
    13 +
    14 +@Service
    15 +public class NotificationDeliveryOrchestrator {
    16 +    private static final Logger log = LoggerFactory.getLogger(NotificationDeliveryOrchestrator.class);
    17 +
    18 +    private final IsNotificationEnabledUseCase isNotificationEnabledUseCase;
    19 +    private final RenderTemplateUseCase renderTemplateUseCase;
    20 +    private final List<NotificationChannelDispatcher> dispatchers;
    21 +
    22 +    public NotificationDeliveryOrchestrator(IsNotificationEnabledUseCase isNotificationEnabledUseCase,
    23 +                                            RenderTemplateUseCase renderTemplateUseCase,
    24 +                                            List<NotificationChannelDispatcher> dispatchers) {
    25 +        this.isNotificationEnabledUseCase = isNotificationEnabledUseCase;
    26 +        this.renderTemplateUseCase = renderTemplateUseCase;
    27 +        this.dispatchers = dispatchers;
    28 +    }
    29 +
    30 +    public void process(NotificationDeliveryEvent event) {
    31 +        boolean enabled = isNotificationEnabledUseCase.execute(
    32 +                event.userId(), event.notificationType(), event.channel());
    33 +        if (!enabled) {
    34 +            log.info("Notification skipped by user preference. eventId={}, userId={}, type={}, channel={}",
    35 +                    event.eventId(), event.userId(), event.notificationType(), event.channel());
    36 +            return;
    37 +        }
    38 +
    39 +        RenderedNotification rendered = renderTemplateUseCase.execute(new RenderTemplateCommand(
    40 +                event.templateKey(),
    41 +                event.channel(),
    42 +                event.locale(),
    43 +                event.variables() == null ? Map.of() : event.variables()
    44 +        ));
    45 +
    46 +        NotificationChannelDispatcher dispatcher = dispatchers.stream()
    47 +                .filter(item -> item.supports(event.channel()))
    48 +                .findFirst()
    49 +                .orElseThrow(() -> new NotificationDispatchException("No dispatcher found for channel: "
    50 +                        + event.channel()));
    51 +
    52 +        dispatcher.dispatch(event, rendered.subject(), rendered.body());
    53 +    }
    54 +}
    55 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/messaging/NotificationKafkaConsumer.java (+49 -0)
     1 +package com.sribank.notificationservice.messaging;
     2 +
     3 +import org.slf4j.Logger;
     4 +import org.slf4j.LoggerFactory;
     5 +import org.springframework.kafka.annotation.DltHandler;
     6 +import org.springframework.kafka.annotation.KafkaListener;
     7 +import org.springframework.kafka.annotation.RetryableTopic;
     8 +import org.springframework.kafka.retrytopic.TopicSuffixingStrategy;
     9 +import org.springframework.retry.annotation.Backoff;
    10 +import org.springframework.stereotype.Component;
    11 +
    12 +@Component
    13 +public class NotificationKafkaConsumer {
    14 +    private static final Logger log = LoggerFactory.getLogger(NotificationKafkaConsumer.class);
    15 +
    16 +    private final NotificationDeliveryOrchestrator orchestrator;
    17 +
    18 +    public NotificationKafkaConsumer(NotificationDeliveryOrchestrator orchestrator) {
    19 +        this.orchestrator = orchestrator;
    20 +    }
    21 +
    22 +    @RetryableTopic(
    23 +            attempts = "${notification.kafka.retry.attempts:4}",
    24 +            backoff = @Backoff(
    25 +                    delayExpression = "${notification.kafka.retry.delay-ms:2000}",
    26 +                    multiplierExpression = "${notification.kafka.retry.multiplier:2.0}"
    27 +            ),
    28 +            retryTopicSuffix = "-retry",
    29 +            dltTopicSuffix = "-dlt",
    30 +            topicSuffixingStrategy = TopicSuffixingStrategy.SUFFIX_WITH_INDEX_VALUE,
    31 +            autoCreateTopics = "true"
    32 +    )
    33 +    @KafkaListener(
    34 +            topics = "${notification.kafka.topics.delivery:sribank.notification.delivery.v1}",
    35 +            groupId = "${spring.kafka.consumer.group-id:notification-service}"
    36 +    )
    37 +    public void consume(NotificationDeliveryEvent event) {
    38 +        log.info("Notification event received. eventId={}, userId={}, type={}, channel={}",
    39 +                event.eventId(), event.userId(), event.notificationType(), event.channel());
    40 +        orchestrator.process(event);
    41 +    }
    42 +
    43 +    @DltHandler
    44 +    public void onDeadLetter(NotificationDeliveryEvent event) {
    45 +        log.error("Notification moved to DLT after retries exhausted. eventId={}, userId={}, type={}, channel={}",
    46 +                event.eventId(), event.userId(), event.notificationType(), event.channel());
    47 +    }
    48 +}
    49 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/messaging/NotificationKafkaPublisher.java (+24 -0)
     1 +package com.sribank.notificationservice.messaging;
     2 +
     3 +import org.springframework.beans.factory.annotation.Value;
     4 +import org.springframework.kafka.core.KafkaTemplate;
     5 +import org.springframework.stereotype.Component;
     6 +
     7 +@Component
     8 +public class NotificationKafkaPublisher {
     9 +
    10 +    private final KafkaTemplate<String, NotificationDeliveryEvent> kafkaTemplate;
    11 +    private final String deliveryTopic;
    12 +
    13 +    public NotificationKafkaPublisher(KafkaTemplate<String, NotificationDeliveryEvent> kafkaTemplate,
    14 +                                      @Value("${notification.kafka.topics.delivery:sribank.notification.delivery.v1}")
    15 +                                      String deliveryTopic) {
    16 +        this.kafkaTemplate = kafkaTemplate;
    17 +        this.deliveryTopic = deliveryTopic;
    18 +    }
    19 +
    20 +    public void publish(NotificationDeliveryEvent event) {
    21 +        kafkaTemplate.send(deliveryTopic, event.userId().toString(), event);
    22 +    }
    23 +}
    24 +

• Edited 3 files (+77 -0)
  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/controller/
NotificationDispatchController.java (+49 -0)
     1 +package com.sribank.notificationservice.interfaces.rest.controller;
     2 +
     3 +import com.sribank.notificationservice.interfaces.rest.request.EnqueueNotificationRequest;
     4 +import com.sribank.notificationservice.interfaces.rest.response.EnqueueNotificationResponse;
     5 +import com.sribank.notificationservice.messaging.NotificationDeliveryEvent;
     6 +import com.sribank.notificationservice.messaging.NotificationKafkaPublisher;
     7 +import jakarta.validation.Valid;
     8 +import org.springframework.http.HttpStatus;
     9 +import org.springframework.web.bind.annotation.PostMapping;
    10 +import org.springframework.web.bind.annotation.RequestBody;
    11 +import org.springframework.web.bind.annotation.RequestMapping;
    12 +import org.springframework.web.bind.annotation.ResponseStatus;
    13 +import org.springframework.web.bind.annotation.RestController;
    14 +
    15 +import java.time.Instant;
    16 +import java.util.Map;
    17 +import java.util.UUID;
    18 +
    19 +@RestController
    20 +@RequestMapping("/api/v1/notifications")
    21 +public class NotificationDispatchController {
    22 +
    23 +    private final NotificationKafkaPublisher kafkaPublisher;
    24 +
    25 +    public NotificationDispatchController(NotificationKafkaPublisher kafkaPublisher) {
    26 +        this.kafkaPublisher = kafkaPublisher;
    27 +    }
    28 +
    29 +    @PostMapping("/enqueue")
    30 +    @ResponseStatus(HttpStatus.ACCEPTED)
    31 +    public EnqueueNotificationResponse enqueue(@Valid @RequestBody EnqueueNotificationRequest request) {
    32 +        UUID eventId = UUID.randomUUID();
    33 +        Instant now = Instant.now();
    34 +        NotificationDeliveryEvent event = new NotificationDeliveryEvent(
    35 +                eventId,
    36 +                request.userId(),
    37 +                request.notificationType(),
    38 +                request.channel(),
    39 +                request.templateKey(),
    40 +                request.locale(),
    41 +                request.destination(),
    42 +                request.variables() == null ? Map.of() : request.variables(),
    43 +                now
    44 +        );
    45 +        kafkaPublisher.publish(event);
    46 +        return new EnqueueNotificationResponse(eventId, "QUEUED", now);
    47 +    }
    48 +}
    49 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/request/EnqueueNotificationRequest.java
(+20 -0)
     1 +package com.sribank.notificationservice.interfaces.rest.request;
     2 +
     3 +import com.sribank.notificationservice.domain.model.NotificationChannel;
     4 +import jakarta.validation.constraints.NotBlank;
     5 +import jakarta.validation.constraints.NotNull;
     6 +
     7 +import java.util.Map;
     8 +import java.util.UUID;
     9 +
    10 +public record EnqueueNotificationRequest(
    11 +        @NotNull UUID userId,
    12 +        @NotBlank String notificationType,
    13 +        @NotNull NotificationChannel channel,
    14 +        @NotBlank String templateKey,
    15 +        @NotBlank String locale,
    16 +        @NotBlank String destination,
    17 +        Map<String, String> variables
    18 +) {
    19 +}
    20 +

  └ sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/response/
EnqueueNotificationResponse.java (+8 -0)
    1 +package com.sribank.notificationservice.interfaces.rest.response;
    2 +
    3 +import java.time.Instant;
    4 +import java.util.UUID;
    5 +
    6 +public record EnqueueNotificationResponse(UUID eventId, String status, Instant queuedAt) {
    7 +}
    8 +

─ Worked for 2m 47s ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

• I’m doing final hardening: adding spring-retry dependency (needed by retry infrastructure), updating README with exact retry behavior, and
  writing a daily log entry for this Kafka reliability milestone.

• Edited sri bank/services/notification-service/pom.xml (+4 -0)
    62          <dependency>
    63 +            <groupId>org.springframework.retry</groupId>
    64 +            <artifactId>spring-retry</artifactId>
    65 +        </dependency>
    66 +        <dependency>
    67              <groupId>com.mysql</groupId>

• Edited sri bank/services/notification-service/.env.example (+6 -0)
     6  CONFIG_SERVER_URL=http://localhost:8888
     7 +SPRING_KAFKA_BOOTSTRAP_SERVERS=localhost:9092
     8 +NOTIFICATION_KAFKA_GROUP_ID=notification-service
     9 +NOTIFICATION_KAFKA_TOPIC_DELIVERY=sribank.notification.delivery.v1
    10 +NOTIFICATION_KAFKA_RETRY_ATTEMPTS=4
    11 +NOTIFICATION_KAFKA_RETRY_DELAY_MS=2000
    12 +NOTIFICATION_KAFKA_RETRY_MULTIPLIER=2.0

• Edited sri bank/services/notification-service/README.md (+33 -0)
    14  - `GET /api/v1/users/{userId}/notification-preferences/decision?notificationType=&channel=`
    15 +- `POST /api/v1/notifications/enqueue`
    16
       ⋮
    35  ```
    36 +
    37 +## Kafka retry reliability
    38 +
    39 +- Notification events are consumed from topic:
    40 +  - `notification.kafka.topics.delivery` (default: `sribank.notification.delivery.v1`)
    41 +- Failed deliveries are retried automatically via Kafka retry topics using `@RetryableTopic`.
    42 +- After retry attempts are exhausted, event moves to DLT topic with suffix `-dlt`.
    43 +
    44 +Config:
    45 +- `NOTIFICATION_KAFKA_RETRY_ATTEMPTS` (default `4`)
    46 +- `NOTIFICATION_KAFKA_RETRY_DELAY_MS` (default `2000`)
    47 +- `NOTIFICATION_KAFKA_RETRY_MULTIPLIER` (default `2.0`)
    48 +
    49 +### Simulate failure (for testing retries)
    50 +
    51 +When destination contains text `fail`, dispatcher throws a simulated failure.
    52 +
    53 +Example enqueue request:
    54 +```json
    55 +{
    56 +  "userId": "6f354e8d-3728-4207-b37a-278411434140",
    57 +  "notificationType": "TXN_SUCCESS",
    58 +  "channel": "EMAIL",
    59 +  "templateKey": "TXN_SUCCESS",
    60 +  "locale": "en-IN",
    61 +  "destination": "fail@example.com",
    62 +  "variables": {
    63 +    "firstName": "Sai",
    64 +    "amount": "1000.00"
    65 +  }
    66 +}
    67 +```

• Added Interview notes/project/02-daily-log/2026-04-14-05.md (+26 -0)
     1 +# 2026-04-14-05
     2 +## Notification Service - Kafka Retry Mechanism
     3 +
     4 +* Implemented reliable retry flow for failed notification deliveries using Kafka retry topics.
     7 +  - Event model: `NotificationDeliveryEvent`
     8 +  - Producer: `NotificationKafkaPublisher`
     9 +  - Consumer: `NotificationKafkaConsumer`
    10 +  - Orchestrator: `NotificationDeliveryOrchestrator`
    11 +  - Channel dispatchers: Email, SMS, Push
    12 +
    13 +* Retry and DLT behavior:
    14 +  - `@RetryableTopic` with configurable attempts/backoff.
    15 +  - Retry topic suffix: `-retry`
    16 +  - Dead-letter topic suffix: `-dlt`
    17 +  - Added DLT handler (`@DltHandler`) for final failure logging.
    18 +
    19 +* Added enqueue API for testing and integration:
    20 +  - `POST /api/v1/notifications/enqueue`
    21 +
    22 +* Added Kafka properties to notification service config:
    23 +  - local `application.yml`
    24 +  - config-server profiles (`dev`, `qa`, `prod`)
    25 +
    26 +* Added env vars for Kafka and retry tuning in `.env.example`.

─ Worked for 1m 08s ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

• I’ve completed the retry implementation. I’m doing a final scan of the new Kafka classes and config keys to ensure there are no missing
  references before I hand you exact run/verify steps.

• Running cat services/notification-service/src/main/java/com/sribank/notificationservice/messaging/NotificationKafkaConsumer.java

• Running rg "RetryableTopic|DltHandler|KafkaListener|notification.kafka|spring.kafka|NotificationKafkaPublisher|
  │ NotificationDeliveryOrchestrator" services/notification-service -n

• Running cat services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/controller/
  │ NotificationDispatchController.java

• Ran cat services/notification-service/src/main/java/com/sribank/notificationservice/messaging/NotificationDeliveryOrchestrator.java
  └ package com.sribank.notificationservice.messaging;

    … +67 lines
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\devblackops_icon.xml' is denied.
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\prefs.xml' is denied.

• Ran cat services/notification-service/src/main/java/com/sribank/notificationservice/messaging/NotificationKafkaConsumer.java
  └ package com.sribank.notificationservice.messaging;

    … +61 lines
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\devblackops_icon.xml' is denied.
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\prefs.xml' is denied.

• Ran cat services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/controller/
  │ NotificationDispatchController.java
  └ package com.sribank.notificationservice.interfaces.rest.controller;

    … +61 lines
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\devblackops_icon.xml' is denied.
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\prefs.xml' is denied.

• Ran rg "RetryableTopic|DltHandler|KafkaListener|notification.kafka|spring.kafka|NotificationKafkaPublisher|NotificationDeliveryOrchestrator"
  │ services/notification-service -n
  └ services/notification-service\README.md:40:  - `notification.kafka.topics.delivery` (default: `sribank.notification.delivery.v1`)
    services/notification-service\README.md:41:- Failed deliveries are retried automatically via Kafka retry topics using `@RetryableTopic`.
    … +39 lines
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\devblackops_icon.xml' is denied.
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\prefs.xml' is denied.

────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

• I found one reliability-critical config issue: with JSON type headers disabled, consumer needs an explicit default payload type. I’m patching
  that now in app + config-server files so Kafka deserialization works consistently.

• Edited sri bank/services/notification-service/src/main/resources/application.yml (+2 -0)
    35          spring.json.trusted.packages: "com.sribank.notificationservice.messaging"
    36 +        spring.json.value.default.type: com.sribank.notificationservice.messaging.NotificationDeliveryEvent
    37 +        spring.json.use.type.headers: false
    38      producer:

• Edited sri bank/services/config-server-service/src/main/resources/config-repo/notification-service-dev.yml (+2 -0)
    30          spring.json.trusted.packages: "com.sribank.notificationservice.messaging"
    31 +        spring.json.value.default.type: com.sribank.notificationservice.messaging.NotificationDeliveryEvent
    32 +        spring.json.use.type.headers: false
    33      producer:

• Edited sri bank/services/config-server-service/src/main/resources/config-repo/notification-service-qa.yml (+2 -0)
    30          spring.json.trusted.packages: "com.sribank.notificationservice.messaging"
    31 +        spring.json.value.default.type: com.sribank.notificationservice.messaging.NotificationDeliveryEvent
    32 +        spring.json.use.type.headers: false
    33      producer:

• Edited sri bank/services/config-server-service/src/main/resources/config-repo/notification-service-prod.yml (+2 -0)
    30          spring.json.trusted.packages: "com.sribank.notificationservice.messaging"
    31 +        spring.json.value.default.type: com.sribank.notificationservice.messaging.NotificationDeliveryEvent
    32 +        spring.json.use.type.headers: false
    33      producer:

────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

• Implemented.

  Added Kafka retry-topic based reliability in notification-service with retry + DLT flow, wired to your existing template and user-preference
  modules.

  What I changed

  1. Kafka + retry dependencies

  - [pom.xml](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-service\pom.xml)
      - Added spring-kafka
      - Added spring-retry

  2. Kafka configuration (local + config server profiles)

  - [application.yml](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-service\src\main\resources\application.yml)
  - [notification-service-dev.yml](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\config-server-service\src\main\resources\config-
    repo\notification-service-dev.yml)
  - [notification-service-qa.yml](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\config-server-service\src\main\resources\config-
    repo\notification-service-qa.yml)
  - [notification-service-prod.yml](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\config-server-service\src\main\resources\config-
    repo\notification-service-prod.yml)

  Includes:

  - topic name
  - retry attempts/delay/multiplier
  - JSON serializer/deserializer settings
  - safe default event type deserialization

  3. Retryable Kafka consumer + DLT handler

  - [NotificationKafkaConsumer.java](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-
    service\src\main\java\com\sribank\notificationservice\messaging\NotificationKafkaConsumer.java)
      - @RetryableTopic configured
      - retry topics suffix -retry
      - DLT suffix -dlt
      - @DltHandler logs exhausted failures

  4. Delivery orchestration + channel dispatch

  - [NotificationDeliveryOrchestrator.java](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-
    service\src\main\java\com\sribank\notificationservice\messaging\NotificationDeliveryOrchestrator.java)
      - checks user preference before sending
      - renders DB template
      - dispatches via channel-specific dispatcher
  - Dispatchers:
      - [EmailNotificationDispatcher.java](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-
        service\src\main\java\com\sribank\notificationservice\messaging\EmailNotificationDispatcher.java)
      - [SmsNotificationDispatcher.java](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-
        service\src\main\java\com\sribank\notificationservice\messaging\SmsNotificationDispatcher.java)
      - [PushNotificationDispatcher.java](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-
        service\src\main\java\com\sribank\notificationservice\messaging\PushNotificationDispatcher.java)

  5. Event model + publisher + enqueue API

  - [NotificationDeliveryEvent.java](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-
    service\src\main\java\com\sribank\notificationservice\messaging\NotificationKafkaPublisher.java)
  - [NotificationDispatchController.java](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-
    service\src\main\java\com\sribank\notificationservice\interfaces\rest\controller\NotificationDispatchController.java)
      - POST /api/v1/notifications/enqueue
  - [README.md](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-service\README.md)
  - [.env.example](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-service.env.example)
  - [2026-04-14-05.md](C:\Users\Sai\Desktop\WORK\interview prep\Interview notes\project\02-daily-log\2026-04-14-05.md)

  Verification (your machine)

  1. Start Kafka and notification-service.
  2. Create a template (already available endpoint).
  3. Enqueue event:

  - normal destination -> should succeed.
  - destination containing "fail" -> triggers simulated dispatch failure, retries, then DLT logging.

  Note
  I couldn’t run Maven compile in sandbox due blocked external Maven download access, so please run locally and share any compile/runtime error;
  I’ll fix immediately.


› enhance the system to support multiple notification channels such as email, SMS, and push notifications based on user preferences.


• I’ll enhance it so a single notification request can fan out to multiple channels (EMAIL/SMS/PUSH) using each user’s saved preferences,
  instead of requiring one channel per event. I’m checking the current messaging flow and then patching event model + orchestrator + enqueue
  API.

• Running cat services/notification-service/src/main/java/com/sribank/notificationservice/messaging/NotificationDeliveryEvent.java

• Running cat services/notification-service/src/main/java/com/sribank/notificationservice/messaging/NotificationChannelDispatcher.java

• Running cat services/notification-service/src/main/java/com/sribank/notificationservice/messaging/NotificationDeliveryOrchestrator.java

• Running cat services/notification-service/src/main/java/com/sribank/notificationservice/application/usecase/
  │ GetUserNotificationPreferencesUseCase.java

• Running cat services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/controller/
  │ NotificationDispatchController.java

• Ran cat services/notification-service/src/main/java/com/sribank/notificationservice/messaging/NotificationDeliveryEvent.java
  └ package com.sribank.notificationservice.messaging;

    … +31 lines
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\devblackops_icon.xml' is denied.
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\prefs.xml' is denied.

• Ran cat services/notification-service/src/main/java/com/sribank/notificationservice/application/usecase/
  │ GetUserNotificationPreferencesUseCase.java
  └ package com.sribank.notificationservice.application.usecase;

    … +52 lines
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\devblackops_icon.xml' is denied.
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\prefs.xml' is denied.

• Ran cat services/notification-service/src/main/java/com/sribank/notificationservice/messaging/NotificationChannelDispatcher.java
  └ package com.sribank.notificationservice.messaging;

    … +22 lines
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\devblackops_icon.xml' is denied.
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\prefs.xml' is denied.

• Ran cat services/notification-service/src/main/java/com/sribank/notificationservice/messaging/NotificationDeliveryOrchestrator.java
  └ package com.sribank.notificationservice.messaging;

    … +67 lines
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\devblackops_icon.xml' is denied.
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\prefs.xml' is denied.

• Ran cat services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/request/EnqueueNotificationRequest.java
  └ package com.sribank.notificationservice.interfaces.rest.request;

    … +32 lines
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\devblackops_icon.xml' is denied.
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\prefs.xml' is denied.

• Ran cat services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/controller/
  │ NotificationDispatchController.java
  └ package com.sribank.notificationservice.interfaces.rest.controller;

    … +61 lines
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\devblackops_icon.xml' is denied.
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\prefs.xml' is denied.

─ Worked for 1m 21s ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

• I’m implementing backward-compatible multi-channel fan-out: one event can carry channel→destination mappings, and the orchestrator will send
  across all requested channels while still honoring per-channel user preferences.

• Edited sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/messaging/NotificationDeliveryEvent.java (+3 -1)
     5  import java.time.Instant;
     6 +import java.util.List;
     7  import java.util.Map;
       ⋮
    16                                          String destination,
    17 +                                        Map<NotificationChannel, String> channelDestinations,
    18 +                                        List<NotificationChannel> targetChannels,
    19                                          Map<String, String> variables,
       ⋮
    21  }
    19 -

────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

• Next I’m updating the enqueue request/controller to accept multi-channel destination map while retaining old single-channel fields for
  compatibility.

• Edited sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/request/
EnqueueNotificationRequest.java (+5 -3)
     6
     7 +import java.util.List;
     8  import java.util.Map;
       ⋮
    13          @NotBlank String notificationType,
    13 -        @NotNull NotificationChannel channel,
    14 +        NotificationChannel channel,
    15          @NotBlank String templateKey,
    16          @NotBlank String locale,
    16 -        @NotBlank String destination,
    17 +        String destination,
    18 +        Map<NotificationChannel, String> channelDestinations,
    19 +        List<NotificationChannel> targetChannels,
    20          Map<String, String> variables
       ⋮
    22  }
    20 -

• Edited sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/controller/
NotificationDispatchController.java (+2 -1)
    41                  request.destination(),
    42 +                request.channelDestinations(),
    43 +                request.targetChannels(),
    44                  request.variables() == null ? Map.of() : request.variables(),
       ⋮
    50  }
    49 -

────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

• I’m now patching the orchestrator for channel fan-out with per-channel preference filtering and channel-specific template rendering/dispatch.

• Edited sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/messaging/NotificationDeliveryOrchestrator.java
(+0 -0)

────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

• I’m adding an input guard so enqueue fails fast when neither single-channel nor multi-channel destination details are provided.

• Edited sri bank/services/notification-service/src/main/java/com/sribank/notificationservice/interfaces/rest/controller/
NotificationDispatchController.java (+10 -0)
    31      public EnqueueNotificationResponse enqueue(@Valid @RequestBody EnqueueNotificationRequest request) {
    32 +        boolean hasSingleChannelPayload = request.channel() != null
    33 +                && request.destination() != null
    34 +                && !request.destination().isBlank();
    35 +        boolean hasMultiChannelPayload = request.channelDestinations() != null
    36 +                && !request.channelDestinations().isEmpty();
    37 +
    38 +        if (!hasSingleChannelPayload && !hasMultiChannelPayload) {
    39 +            throw new IllegalArgumentException("Provide either (channel + destination) or channelDestinations");
    40 +        }
    41 +
    42          UUID eventId = UUID.randomUUID();

• Edited sri bank/services/notification-service/README.md (+8 -2)
    57    "notificationType": "TXN_SUCCESS",
    58 -  "channel": "EMAIL",
    58    "templateKey": "TXN_SUCCESS",
    59    "locale": "en-IN",
    61 -  "destination": "fail@example.com",
    60 +  "channelDestinations": {
    61 +    "EMAIL": "fail@example.com",
    62 +    "SMS": "fail-+919876543210",
    63 +    "PUSH": "fail-device-token-1"
    64 +  },
    65 +  "targetChannels": ["EMAIL", "SMS", "PUSH"],
    66    "variables": {
       ⋮
    71  ```
    72 +
    73 +The system will evaluate user preferences per channel and send only enabled channels.

• I’m recording this as a new daily log entry for channel fan-out support based on user preferences.

• Added Interview notes/project/02-daily-log/2026-04-14-06.md (+21 -0)
     1 +# 2026-04-14-06
     2 +## Notification Service - Multi-channel Delivery Enhancement
     3 +
     4 +* Enhanced notification delivery to support multiple channels in a single event:
     5 +  - `EMAIL`
     6 +  - `SMS`
     7 +  - `PUSH`
     8 +
     9 +* Updated event/request model to support channel fan-out:
    10 +  - Added `channelDestinations` map (`channel -> destination`)
    11 +  - Added optional `targetChannels` list to control subset routing
    12 +  - Kept single-channel fields for backward compatibility
    13 +
    14 +* Updated orchestrator behavior:
    15 +  - Resolves channel targets from request payload
    16 +  - Applies user preference checks per channel
    17 +  - Renders template per channel
    18 +  - Dispatches only to enabled channels with valid destination
    19 +
    20 +* Added validation guard on enqueue API:
    21 +  - Requires either `(channel + destination)` or `channelDestinations`.

• Ran cat services/notification-service/src/main/java/com/sribank/notificationservice/messaging/NotificationDeliveryOrchestrator.java
  └ package com.sribank.notificationservice.messaging;

    … +125 lines
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\devblackops_icon.xml' is denied.
    Export-Clixml: Access to the path 'C:\Users\Sai\AppData\Roaming\powershell\Community\Terminal-Icons\prefs.xml' is denied.

────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

• Enhanced. The system now supports multi-channel notification delivery (EMAIL, SMS, PUSH) in one request, while still applying user preference
  checks per channel.

  ### What changed

  1. Multi-channel event payload support

  - Updated event model with:
      - channelDestinations (channel -> destination)
      - targetChannels (optional subset)
      - kept old single-channel fields for backward compatibility
  - [NotificationDeliveryEvent.java](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-
    service\src\main\java\com\sribank\notificationservice\messaging\NotificationDeliveryEvent.java)

  2. Fan-out orchestration by preference

  - Orchestrator now:
      - resolves all target channels
      - checks preference per channel
      - renders template per channel
      - dispatches only enabled channels with valid destination
  - [NotificationDeliveryOrchestrator.java](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-
    service\src\main\java\com\sribank\notificationservice\messaging\NotificationDeliveryOrchestrator.java)

  3. Enqueue API upgraded for multi-channel

  - Request now accepts:
      - channelDestinations map
      - targetChannels list
      - old channel + destination still supported
  - Added validation guard: require either single-channel payload or map payload
  - [EnqueueNotificationRequest.java](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-
    service\src\main\java\com\sribank\notificationservice\interfaces\rest\request\EnqueueNotificationRequest.java)
  - [NotificationDispatchController.java](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-
    service\src\main\java\com\sribank\notificationservice\interfaces\rest\controller\NotificationDispatchController.java)

  4. Documentation + log updated

  - [README.md](C:\Users\Sai\Desktop\WORK\interview prep\sri bank\services\notification-service\README.md)
  - [2026-04-14-06.md](C:\Users\Sai\Desktop\WORK\interview prep\Interview notes\project\02-daily-log\2026-04-14-06.md)

  ### Example request (multi-channel)

  POST /api/v1/notifications/enqueue

  {
    "userId": "6f354e8d-3728-4207-b37a-278411434140",
    "notificationType": "TXN_SUCCESS",
    "templateKey": "TXN_SUCCESS",
    "locale": "en-IN",
    "channelDestinations": {
      "EMAIL": "sai@example.com",
      "SMS": "+919876543210",
      "PUSH": "device-token-1"
    },
    "targetChannels": ["EMAIL", "SMS", "PUSH"],
    "variables": {
      "firstName": "Sai",
      "amount": "1000.00"
    }
  }

  I couldn’t run Maven compile in sandbox due blocked external dependency access, so run locally and share any error immediately.
