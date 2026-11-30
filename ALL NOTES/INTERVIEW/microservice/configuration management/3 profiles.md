---
notion_page_id: 3f5db6aa-17a8-815d-8d1b-f260b80ea6a3
---
# Spring Boot Profiles: In-Depth Guide

## Table of Contents
1. [Introduction to Profiles](#introduction)
2. [Profile Flow and Architecture](#architecture)
3. [Profile Configuration](#configuration)
4. [Profile-Specific Properties](#properties)
5. [Programmatic Profile Management](#programmatic)
6. [Real-World Examples](#examples)
7. [Best Practices](#best-practices)

## 1. Introduction to Profiles <a name="introduction"></a>

### What are Spring Boot Profiles?
Profiles are a core feature of Spring Framework that allow you to define different configurations for different environments (dev, test, prod, etc.). They enable your application to behave differently based on the active profile without changing the code.

### Key Benefits
- **Environment-specific configuration**
- **Conditional bean creation**
- **Simplified deployment process**
- **Better testing capabilities**

## 2. Profile Flow and Architecture <a name="architecture"></a>

### Profile Resolution Flow

```mermaid
graph TD
    A[Application Start] --> B[Profile Detection]
    B --> C{Active Profiles Set?}
    C -->|No| D[Use Default Profile]
    C -->|Yes| E[Use Specified Profiles]
    D --> F[Load Profile-Specific Configs]
    E --> F
    F --> G[Merge Configuration]
    G --> H[Application Ready]
```

### Profile Precedence Hierarchy
```
Highest Priority
    │
    ├── @TestPropertySource
    ├── Command Line Arguments
    ├── SPRING_APPLICATION_JSON
    ├── ServletConfig Init Parameters
    ├── ServletContext Init Parameters
    ├── JNDI Attributes
    ├── Java System Properties
    ├── OS Environment Variables
    ├── RandomValuePropertySource
    ├── Profile-specific application-{profile}.properties/yml
    ├── Application.properties/yml
    ├── @PropertySource
    ├── Default Properties
    │
Lowest Priority
```

## 3. Profile Configuration <a name="configuration"></a>

### Setting Active Profiles

#### 1. Command Line
```bash
java -jar myapp.jar --spring.profiles.active=dev,debug
```

#### 2. Environment Variable
```bash
export SPRING_PROFILES_ACTIVE=prod
```

#### 3. application.properties
```properties
spring.profiles.active=dev
```

#### 4. application.yml
```yaml
spring:
  profiles:
    active: dev
```

#### 5. Programmatically
```java
@SpringBootApplication
public class MyApplication {
    public static void main(String[] args) {
        SpringApplication app = new SpringApplication(MyApplication.class);
        app.setAdditionalProfiles("dev");
        app.run(args);
    }
}
```

## 4. Profile-Specific Properties <a name="properties"></a>

### File Naming Convention
```
application-{profile}.properties
application-{profile}.yml
```

### Example Structure

#### Base application.yml
```yaml
# application.yml (default configuration)
spring:
  application:
    name: MyApp
server:
  port: 8080

logging:
  level:
    root: INFO

---
# Development Profile
spring:
  profiles: dev
  
server:
  port: 8081

database:
  url: jdbc:h2:mem:devdb
  username: devuser
  password: devpass

logging:
  level:
    root: DEBUG
    com.myapp: TRACE

---
# Production Profile
spring:
  profiles: prod

server:
  port: 80

database:
  url: jdbc:mysql://prod-db:3306/mydb
  username: produser
  password: ${DB_PASSWORD}

logging:
  level:
    root: WARN
```

#### Profile-specific property files
**application-dev.properties**
```properties
# Server Configuration
server.port=8081

# Database Configuration
spring.datasource.url=jdbc:h2:mem:devdb
spring.datasource.username=devuser
spring.datasource.password=devpass

# H2 Console (Dev only)
spring.h2.console.enabled=true

# Logging
logging.level.com.myapp=DEBUG
```

**application-prod.properties**
```properties
# Server Configuration
server.port=80

# Database Configuration
spring.datasource.url=jdbc:mysql://prod-db:3306/mydb
spring.datasource.username=produser
spring.datasource.password=${DB_PASSWORD}

# Production Settings
spring.jpa.show-sql=false
spring.jpa.properties.hibernate.format_sql=false

# Logging
logging.level.root=WARN
logging.file.name=/var/log/myapp/application.log
```

## 5. Programmatic Profile Management <a name="programmatic"></a>

### Profile-based Bean Configuration

#### Using @Profile Annotation
```java
@Configuration
public class DatabaseConfig {
    
    @Bean
    @Profile("dev")
    public DataSource devDataSource() {
        HikariDataSource dataSource = new HikariDataSource();
        dataSource.setJdbcUrl("jdbc:h2:mem:devdb");
        dataSource.setUsername("devuser");
        dataSource.setPassword("devpass");
        return dataSource;
    }
    
    @Bean
    @Profile("prod")
    public DataSource prodDataSource() {
        HikariDataSource dataSource = new HikariDataSource();
        dataSource.setJdbcUrl("jdbc:mysql://prod-db:3306/mydb");
        dataSource.setUsername("produser");
        dataSource.setPassword(System.getenv("DB_PASSWORD"));
        return dataSource;
    }
}
```

#### Conditional Configuration with @ConditionalOnProfile
```java
@Configuration
@ConditionalOnProfile("dev")
public class DevToolsConfig {
    
    @Bean
    public DeveloperTools developerTools() {
        return new DeveloperTools();
    }
    
    @Bean
    public LiveReloadServer liveReloadServer() {
        return new LiveReloadServer();
    }
}
```

### Programmatic Profile Checks
```java
@Component
public class ProfileManager {
    
    @Autowired
    private Environment environment;
    
    public boolean isDevProfileActive() {
        return Arrays.asList(environment.getActiveProfiles()).contains("dev");
    }
    
    public boolean isProfileActive(String profile) {
        return Arrays.asList(environment.getActiveProfiles()).contains(profile);
    }
    
    public String[] getActiveProfiles() {
        return environment.getActiveProfiles();
    }
    
    public void printActiveProfiles() {
        System.out.println("Active profiles: " + 
            String.join(", ", environment.getActiveProfiles()));
    }
}
```

### Profile-based Configuration Classes
```java
@Configuration
public class AppConfig {
    
    @Autowired
    private Environment env;
    
    @Bean
    public MyService myService() {
        if (env.acceptsProfiles(Profiles.of("dev"))) {
            return new DevMyService();
        } else if (env.acceptsProfiles(Profiles.of("prod"))) {
            return new ProdMyService();
        }
        return new DefaultMyService();
    }
}
```

## 6. Real-World Examples <a name="examples"></a>

### Multi-Environment Setup

#### Complete Application Configuration
```java
@SpringBootApplication
public class MultiProfileApplication {
    
    public static void main(String[] args) {
        SpringApplication.run(MultiProfileApplication.class, args);
    }
    
    @Component
    @Profile("dev")
    public static class DevConfig {
        @PostConstruct
        public void init() {
            System.out.println("Development configuration loaded");
        }
    }
    
    @Component
    @Profile("prod")
    public static class ProdConfig {
        @PostConstruct
        public void init() {
            System.out.println("Production configuration loaded");
        }
    }
}
```

#### Profile-specific Service Implementation
```java
public interface EmailService {
    void sendEmail(String to, String subject, String body);
}

@Service
@Profile("dev")
public class DevEmailService implements EmailService {
    
    private static final Logger logger = LoggerFactory.getLogger(DevEmailService.class);
    
    @Override
    public void sendEmail(String to, String subject, String body) {
        // In development, just log the email instead of sending
        logger.info("DEV EMAIL - To: {}, Subject: {}, Body: {}", to, subject, body);
    }
}

@Service
@Profile("prod")
public class ProdEmailService implements EmailService {
    
    @Autowired
    private JavaMailSender mailSender;
    
    @Override
    public void sendEmail(String to, String subject, String body) {
        MimeMessage message = mailSender.createMimeMessage();
        try {
            MimeMessageHelper helper = new MimeMessageHelper(message, true);
            helper.setTo(to);
            helper.setSubject(subject);
            helper.setText(body, true);
            mailSender.send(message);
        } catch (MessagingException e) {
            throw new RuntimeException("Failed to send email", e);
        }
    }
}
```

### Testing with Profiles

#### Test Configuration
```java
@SpringBootTest
// Activate test profile for all tests in class
@ActiveProfiles("test")
public class ProfileBasedTest {
    
    @Autowired
    private Environment environment;
    
    @Test
    public void testActiveProfiles() {
        assertThat(environment.getActiveProfiles())
            .contains("test");
    }
    
    @Test
    @ActiveProfiles({"test", "integration"})
    public void testMultipleProfiles() {
        assertThat(environment.getActiveProfiles())
            .contains("test", "integration");
    }
}

// Profile-specific test configuration
@TestConfiguration
@Profile("test")
public class TestConfig {
    
    @Bean
    @Primary
    public DataSource testDataSource() {
        // Embedded database for testing
        return new EmbeddedDatabaseBuilder()
            .setType(EmbeddedDatabaseType.H2)
            .addScript("classpath:test-schema.sql")
            .build();
    }
}
```

### Advanced Profile Usage

#### Profile Groups (Spring Boot 2.4+)
```yaml
# application.yml
spring:
  profiles:
    group:
      production:
        - "prod"
        - "audit"
        - "monitoring"
      development:
        - "dev"
        - "debug"
      local:
        - "local"
        - "dev"
        - "h2"

# Usage: --spring.profiles.active=production
```

#### Profile Expression
```java
@Configuration
public class AdvancedProfileConfig {
    
    // Bean created when either dev OR test profile is active
    @Bean
    @Profile("dev | test")
    public DataSource embeddedDataSource() {
        return new EmbeddedDatabaseBuilder()
            .setType(EmbeddedDatabaseType.H2)
            .build();
    }
    
    // Bean created when prod profile is active AND cloud profile is not active
    @Bean
    @Profile("prod & !cloud")
    public DataSource standaloneDataSource() {
        return new StandaloneDataSource();
    }
    
    // Complex expression
    @Bean
    @Profile("(dev | test) & !integration")
    public MockService mockService() {
        return new MockService();
    }
}
```

## 7. Best Practices <a name="best-practices"></a>

### 1. Profile Organization
```yaml
# Good structure
spring:
  config:
    activate:
      on-profile: "dev"
    
app:
  security:
    require-ssl: false
  cache:
    enabled: false
  debug:
    enabled: true

# Avoid mixing different concerns in one profile
```

### 2. Security Considerations
```properties
# Never commit sensitive data in profile files
# Use environment variables or secure vaults

# Bad (committing passwords)
spring.datasource.password=mysecretpassword

# Good (using environment variables)
spring.datasource.password=${DB_PASSWORD}
```

### 3. Profile Naming Convention
```bash
# Standard profiles
dev       # Development
test      # Testing  
staging   # Staging
prod      # Production

# Feature-specific profiles
debug     # Debug mode
audit     # Audit logging
monitoring # Monitoring features
```

### 4. Default Profile Strategy
```java
@SpringBootApplication
public class Application {
    
    public static void main(String[] args) {
        SpringApplication app = new SpringApplication(Application.class);
        
        // Set default profile if none specified
        if (app.getAdditionalProfiles().length == 0) {
            app.setAdditionalProfiles("dev");
        }
        
        app.run(args);
    }
}
```

### 5. Profile Validation
```java
@Component
public class ProfileValidator implements ApplicationListener<ApplicationPreparedEvent> {
    
    @Override
    public void onApplicationEvent(ApplicationPreparedEvent event) {
        ConfigurableEnvironment env = event.getApplicationContext().getEnvironment();
        String[] activeProfiles = env.getActiveProfiles();
        
        if (activeProfiles.length == 0) {
            System.err.println("Warning: No active profiles set. Using default configuration.");
        }
        
        // Validate profile combinations
        if (Arrays.asList(activeProfiles).contains("prod") && 
            Arrays.asList(activeProfiles).contains("dev")) {
            throw new IllegalStateException("Cannot have both 'prod' and 'dev' profiles active");
        }
    }
}
```

## Summary

Spring Boot Profiles provide a powerful mechanism for managing environment-specific configurations. By understanding the profile resolution flow, utilizing profile-specific properties, and following best practices, you can create applications that seamlessly adapt to different deployment environments while maintaining clean, maintainable code.

The key takeaways are:
- Use profiles to separate environment-specific configurations
- Leverage profile-specific property files for clean organization
- Utilize programmatic profile management for complex scenarios
- Follow security best practices for sensitive configuration
- Implement proper testing strategies with profiles
- Use profile groups and expressions for advanced scenarios