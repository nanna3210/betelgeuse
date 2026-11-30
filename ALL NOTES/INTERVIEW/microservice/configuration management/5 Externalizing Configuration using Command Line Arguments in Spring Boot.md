# Externalizing Configuration using Command Line Arguments in Spring Boot

## Table of Contents
1. [Introduction](#introduction)
2. [Command Line Arguments Flow](#flow)
3. [Argument Precedence Hierarchy](#precedence)
4. [Basic Usage Examples](#basic-usage)
5. [Advanced Argument Types](#advanced-types)
6. [Custom Argument Processing](#custom-processing)
7. [Real-World Scenarios](#real-world)
8. [Best Practices](#best-practices)

## 1. Introduction <a name="introduction"></a>

### What is Externalized Configuration?
Externalized configuration allows you to configure your Spring Boot application from outside the application code, typically through command line arguments, environment variables, or configuration files.

### Why Use Command Line Arguments?
- **Runtime flexibility**: Change configuration without rebuilding
- **Container-friendly**: Ideal for Docker and Kubernetes
- **Environment-specific**: Different settings for different deployments
- **Secret management**: Pass sensitive data at runtime

## 2. Command Line Arguments Flow <a name="flow"></a>

### Configuration Resolution Process

```mermaid
graph TD
    A[Application Start] --> B[Parse Command Line Args]
    B --> C[Convert to Property Format]
    C --> D[Merge with Existing Config]
    D --> E[Resolve Property Placeholders]
    E --> F[Validate Configuration]
    F --> G[Application Context Refresh]
    G --> H[Application Ready]
    
    B --> I[Store in Environment]
    I --> J[Make Available to @Value]
    J --> K[Available to @ConfigurationProperties]
```

### Detailed Property Resolution Flow

```mermaid
sequenceDiagram
    participant C as Command Line
    participant SA as SpringApplication
    participant ENV as Environment
    participant BP as Bean PostProcessor
    participant B as Spring Bean
    
    C->>SA: --server.port=9090
    SA->>ENV: addCommandLinePropertySource()
    ENV->>ENV: parseArguments()
    ENV->>ENV: convertToProperties()
    
    loop For each bean
        BP->>B: populate @Value fields
        B->>ENV: resolve ${server.port}
        ENV-->>B: return 9090
    end
```

## 3. Argument Precedence Hierarchy <a name="precedence"></a>

### Spring Boot Property Source Order

```
Highest Priority (Wins)
    │
    ├── 1. DevTools global settings
    ├── 2. @TestPropertySource
    ├── 3. @SpringBootTest properties
    ├── 4. Command Line Arguments ← WE ARE HERE
    ├── 5. SPRING_APPLICATION_JSON
    ├── 6. ServletConfig Init Parameters
    ├── 7. ServletContext Init Parameters
    ├── 8. JNDI Attributes
    ├── 9. Java System Properties
    ├── 10. OS Environment Variables
    ├── 11. RandomValuePropertySource
    ├── 12. Profile-specific files
    ├── 13. Application properties
    ├── 14. @PropertySource
    ├── 15. Default properties
    │
Lowest Priority
```

### Visual Precedence Diagram

```mermaid
graph LR
    A[Command Line Args] --> B[Highest Priority]
    C[Env Variables] --> D[Medium Priority]
    E[Properties Files] --> F[Lowest Priority]
    
    B --> G[Wins Conflicts]
    D --> G
    F --> G
```

## 4. Basic Usage Examples <a name="basic-usage"></a>

### Simple Property Overrides

```bash
# Basic property override
java -jar myapp.jar --server.port=9090

# Multiple properties
java -jar myapp.jar --server.port=9090 --spring.datasource.url=jdbc:mysql://localhost:3306/mydb

# With environment variables and profiles
java -jar myapp.jar --spring.profiles.active=prod --server.port=${APP_PORT}
```

### Application Code Example

```java
@SpringBootApplication
public class ConfigApplication {
    
    @Value("${server.port:8080}")  // Default value 8080
    private String serverPort;
    
    @Value("${app.name:MyApp}")
    private String appName;
    
    @Value("${app.feature.flags:}")
    private String featureFlags;
    
    @PostConstruct
    public void printConfig() {
        System.out.println("Server Port: " + serverPort);
        System.out.println("App Name: " + appName);
        System.out.println("Feature Flags: " + featureFlags);
    }
    
    public static void main(String[] args) {
        SpringApplication.run(ConfigApplication.class, args);
    }
}
```

### Configuration Properties Class

```java
@Configuration
@ConfigurationProperties(prefix = "app")
public class AppConfig {
    
    private String name;
    private Database database;
    private Security security;
    
    // Getters and setters
    public static class Database {
        private String url;
        private String username;
        private String password;
        private int poolSize = 10;
        
        // getters and setters
    }
    
    public static class Security {
        private boolean enabled = true;
        private String secretKey;
        
        // getters and setters
    }
}
```

## 5. Advanced Argument Types <a name="advanced-types"></a>

### Complex Data Types

```bash
# Lists and arrays
java -jar app.jar --app.servers[0]=server1 --app.servers[1]=server2
java -jar app.jar --app.cors.allowed-origins=http://localhost:3000,http://localhost:3001

# Maps
java -jar app.jar --app.features.featureA=true --app.features.featureB=false

# Nested objects
java -jar app.jar --app.database.url=jdbc:mysql://localhost:3306/mydb \
                  --app.database.username=admin \
                  --app.database.password=secret
```

### YAML-like Structure via Command Line

```java
@ConfigurationProperties(prefix = "app")
public class ComplexConfig {
    
    private List<String> servers = new ArrayList<>();
    private Map<String, Boolean> features = new HashMap<>();
    private DatabaseConfig database;
    private SecurityConfig security;
    
    // Nested configuration classes
    public static class DatabaseConfig {
        private String url;
        private PoolConfig pool;
        
        public static class PoolConfig {
            private int maxSize = 20;
            private int minIdle = 5;
            // getters/setters
        }
        // getters/setters
    }
    
    public static class SecurityConfig {
        private List<String> allowedOrigins;
        private JwtConfig jwt;
        
        public static class JwtConfig {
            private String secret;
            private long expirationMs = 3600000;
            // getters/setters
        }
        // getters/setters
    }
    // getters/setters
}
```

### Command Line Usage for Complex Types

```bash
# Complex configuration via command line
java -jar app.jar \
  --app.servers=server1,server2,server3 \
  --app.features.ui-enabled=true \
  --app.features.api-version=2 \
  --app.database.url=jdbc:mysql://localhost:3306/mydb \
  --app.database.pool.max-size=50 \
  --app.security.allowed-origins=http://localhost:3000,https://myapp.com \
  --app.security.jwt.secret=myjwtsecret \
  --app.security.jwt.expiration-ms=7200000
```

## 6. Custom Argument Processing <a name="custom-processing"></a>

### Custom Command Line Runner

```java
@Component
public class CustomCommandLineProcessor implements CommandLineRunner, ApplicationRunner {
    
    private static final Logger logger = LoggerFactory.getLogger(CustomCommandLineProcessor.class);
    
    @Autowired
    private Environment environment;
    
    @Override
    public void run(ApplicationArguments args) throws Exception {
        logger.info("Application started with command-line arguments: {}", 
                   Arrays.toString(args.getSourceArgs()));
        
        // Access raw arguments
        String[] sourceArgs = args.getSourceArgs();
        
        // Access non-option arguments
        List<String> nonOptionArgs = args.getNonOptionArgs();
        
        // Access option arguments (--key=value)
        Set<String> optionNames = args.getOptionNames();
        for (String optionName : optionNames) {
            List<String> optionValues = args.getOptionValues(optionName);
            logger.info("Option: {} = {}", optionName, optionValues);
        }
        
        processCustomArguments(args);
    }
    
    @Override
    public void run(String... args) throws Exception {
        // Traditional CommandLineRunner interface
        logger.info("CommandLineRunner executed with {} arguments", args.length);
    }
    
    private void processCustomArguments(ApplicationArguments args) {
        if (args.containsOption("debug")) {
            logger.info("Debug mode enabled via command line");
            enableDebugFeatures();
        }
        
        if (args.containsOption("cluster-mode")) {
            logger.info("Cluster mode activated");
            initializeClusterMode();
        }
        
        // Process custom validation
        validateRequiredArguments(args);
    }
    
    private void validateRequiredArguments(ApplicationArguments args) {
        if (!args.containsOption("app.config.path") && 
            !environment.containsProperty("APP_CONFIG_PATH")) {
            logger.warn("No configuration path specified. Using defaults.");
        }
    }
}
```

### Custom Property Source

```java
public class CommandLinePropertySource extends EnumerablePropertySource<ApplicationArguments> {
    
    private static final String COMMAND_LINE_PROPERTY_SOURCE_NAME = "commandLineArgs";
    private static final String PREFIX = "--";
    
    public CommandLinePropertySource(ApplicationArguments args) {
        super(COMMAND_LINE_PROPERTY_SOURCE_NAME, args);
    }
    
    @Override
    public String[] getPropertyNames() {
        Set<String> optionNames = getSource().getOptionNames();
        return optionNames.toArray(new String[0]);
    }
    
    @Override