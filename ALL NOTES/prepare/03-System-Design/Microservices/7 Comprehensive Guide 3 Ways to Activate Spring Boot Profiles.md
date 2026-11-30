---
notion_page_id: 3f5db6aa-17a8-8153-845d-d0e1e81c1685
---
# Comprehensive Guide: 3 Ways to Activate Spring Boot Profiles

## Table of Contents
1. [Overview](#overview)
2. [Command Line Arguments](#command-line)
3. [Environment Variables](#environment-variables)
4. [JVM System Properties](#jvm-args)
5. [Comparison & Decision Guide](#comparison)
6. [Advanced Scenarios](#advanced-scenarios)

## 1. Overview <a name="overview"></a>

### Profile Activation Methods Hierarchy

```mermaid
graph TD
    A[Profile Activation] --> B[Command Line Args]
    A --> C[Environment Variables]
    A --> D[JVM System Properties]
    A --> E[Configuration Files]
    
    B --> F[Highest Priority]
    C --> G[Medium Priority]
    D --> H[Medium Priority]
    E --> I[Lowest Priority]
```

### Precedence Order
```
1. Command Line Arguments (--spring.profiles.active)
2. JVM System Properties (-Dspring.profiles.active)
3. Environment Variables (SPRING_PROFILES_ACTIVE)
4. application.properties/yml files
5. @ActiveProfiles (testing only)
```

## 2. Command Line Arguments <a name="command-line"></a>

### Mechanism & Flow

```mermaid
sequenceDiagram
    participant User
    participant JVM
    participant SpringApp
    participant Environment
    participant BeanFactory
    
    User->>JVM: java -jar app.jar --spring.profiles.active=prod
    JVM->>SpringApp: main() method with args
    SpringApp->>Environment: parseCommandLineArgs()
    Environment->>Environment: setActiveProfiles("prod")
    Environment->>BeanFactory: refresh context with profiles
    BeanFactory->>BeanFactory: load profile-specific beans
```

### Syntax & Examples

#### Basic Usage
```bash
# Single profile
java -jar myapp.jar --spring.profiles.active=prod

# Multiple profiles (comma-separated)
java -jar myapp.jar --spring.profiles.active=dev,debug,audit

# With other arguments
java -jar myapp.jar --spring.profiles.active=prod --server.port=9090 --app.name=MyApplication
```

#### Spring Boot 2.4+ Enhanced Syntax
```bash
# Profile groups
java -jar myapp.jar --spring.profiles.active=production

# Profile expressions (with groups)
java -jar myapp.jar --spring.profiles.active="prod & cloud"

# Negative profiles (exclude)
java -jar myapp.jar --spring.profiles.active="!test"
```

### Programmatic Access
```java
@SpringBootApplication
public class MyApplication {
    
    public static void main(String[] args) {
        SpringApplication app = new SpringApplication(MyApplication.class);
        
        // Check for profile arguments
        for (String arg : args) {
            if (arg.startsWith("--spring.profiles.active")) {
                String profiles = arg.split("=")[1];
                System.out.println("Activating profiles: " + profiles);
            }
        }
        
        app.run(args);
    }
}

@Component
public class ProfileLogger {
    
    @Autowired
    private Environment env;
    
    @PostConstruct
    public void logProfiles() {
        System.out.println("Active profiles: " + 
            String.join(", ", env.getActiveProfiles()));
    }
}
```

### Real-World Examples

#### Docker Deployment
```dockerfile
FROM openjdk:17-jre-slim
COPY target/myapp.jar /app.jar
ENTRYPOINT ["java", "-jar", "/app.jar"]
```

```bash
docker run -p 8080:8080 myapp:latest \
  --spring.profiles.active=prod,docker \
  --server.port=8080
```

#### Kubernetes Deployment
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: myapp
spec:
  template:
    spec:
      containers:
      - name: myapp
        image: myapp:latest
        args:
        - "--spring.profiles.active=prod,k8s"
        - "--server.port=8080"
        - "--app.config.map=/config/app.properties"
```

### Advantages & Limitations

**✅ Advantages:**
- Highest precedence
- Explicit and clear
- Easy to modify per deployment
- Ideal for containerized environments

**❌ Limitations:**
- Can be verbose
- Security risk if passwords are passed directly
- Requires application restart to change

## 3. Environment Variables <a name="environment-variables"></a>

### Mechanism & Flow

```mermaid
sequenceDiagram
    participant OS
    participant JVM
    participant SpringApp
    participant Environment
    
    OS->>JVM: SPRING_PROFILES_ACTIVE=prod
    JVM->>SpringApp: Start application
    SpringApp->>Environment: getenv("SPRING_PROFILES_ACTIVE")
    Environment->>Environment: setActiveProfiles("prod")
    Note over Environment: Profiles activated before bean creation
```

### Syntax & Examples

#### Operating System Specific

**Linux/macOS:**
```bash
# Temporary (session only)
export SPRING_PROFILES_ACTIVE=prod
java -jar myapp.jar

# Permanent - add to ~/.bashrc or ~/.profile
echo 'export SPRING_PROFILES_ACTIVE=dev' >> ~/.bashrc
source ~/.bashrc

# One-liner
SPRING_PROFILES_ACTIVE=prod java -jar myapp.jar
```

**Windows:**
```cmd
# Command Prompt (temporary)
set SPRING_PROFILES_ACTIVE=prod
java -jar myapp.jar

# PowerShell (temporary)
$env:SPRING_PROFILES_ACTIVE="prod"
java -jar myapp.jar

# Permanent via System Properties
# [Control Panel] → [System] → [Advanced] → [Environment Variables]
```

#### Container & Cloud Environments

**Docker:**
```dockerfile
FROM openjdk:17-jre-slim
ENV SPRING_PROFILES_ACTIVE=prod
COPY target/myapp.jar /app.jar
ENTRYPOINT ["java", "-jar", "/app.jar"]
```

```bash
# Override at runtime
docker run -e SPRING_PROFILES_ACTIVE=staging myapp:latest
```

**Docker Compose:**
```yaml
version: '3.8'
services:
  app:
    image: myapp:latest
    environment:
      - SPRING_PROFILES_ACTIVE=prod
      - SPRING_DATASOURCE_URL=jdbc:mysql://db:3306/app
    ports:
      - "8080:8080"
```

**Kubernetes:**
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: myapp
spec:
  template:
    spec:
      containers:
      - name: myapp
        image: myapp:latest
        env:
        - name: SPRING_PROFILES_ACTIVE
          value: "prod"
        - name: JAVA_OPTS
          value: "-Xmx512m"
```

### Spring Boot Specific Variables

```bash
# Standard format
SPRING_PROFILES_ACTIVE=prod,monitoring

# Alternative format (less common)
SPRING_PROFILES_ACTIVE=prod
SPRING_PROFILES_INCLUDE=audit,security  # Additional profiles
SPRING_PROFILES_DEFAULT=dev  # Fallback profiles
```

### Programmatic Handling

```java
@Component
public class EnvironmentProfileManager {
    
    @Autowired
    private Environment env;
    
    @PostConstruct
    public void init() {
        // Check if profiles were set via environment variables
        String activeProfiles = System.getenv("SPRING_PROFILES_ACTIVE");
        if (activeProfiles != null) {
            System.out.println("Profiles from ENV: " + activeProfiles);
        }
        
        // Access all active profiles
        String[] profiles = env.getActiveProfiles();
        if (profiles.length == 0) {
            System.out.println("No active profiles set");
        }
    }
}

@Configuration
public class EnvironmentAwareConfig {
    
    @Bean
    @Profile("!prod")  // Activated when 'prod' profile is NOT active
    public DataSource devDataSource() {
        // Development data source
        return new EmbeddedDatabaseBuilder()
            .setType(EmbeddedDatabaseType.H2)
            .build();
    }
    
    @Bean
    @Profile("prod")
    public DataSource prodDataSource() {
        // Production data source from environment
        String dbUrl = System.getenv("DATABASE_URL");
        String username = System.getenv("DB_USERNAME");
        String password = System.getenv("DB_PASSWORD");
        
        HikariDataSource dataSource = new HikariDataSource();
        dataSource.setJdbcUrl(dbUrl);
        dataSource.setUsername(username);
        dataSource.setPassword(password);
        return dataSource;
    }
}
```

### Advantages & Limitations

**✅ Advantages:**
- OS-level configuration
- Secure for sensitive data
- Works well with containers and cloud
- Can be changed without code modification

**❌ Limitations:**
- Requires environment access to modify
- Can be overlooked in debugging
- Platform-specific syntax differences

## 4. JVM System Properties <a name="jvm-args"></a>

### Mechanism & Flow

```mermaid
sequenceDiagram
    participant User
    participant JVM
    participant SpringApp
    participant System
    participant Environment
    
    User->>JVM: java -Dspring.profiles.active=prod -jar app.jar
    JVM->>System: setProperty("spring.profiles.active", "prod")
    SpringApp->>Environment: getProperty("spring.profiles.active")
    Environment->>Environment: setActiveProfiles("prod")
    Environment->>SpringApp: Context refreshed with profiles
```

### Syntax & Examples

#### Basic Usage
```bash
# Single profile
java -Dspring.profiles.active=prod -jar myapp.jar

# Multiple profiles
java -Dspring.profiles.active=dev,debug -jar myapp.jar

# With other system properties
java -Dspring.profiles.active=prod -Dserver.port=9090 -Xmx512m -jar myapp.jar
```

#### Application Server Configuration
**Tomcat:**
```bash
# In setenv.sh
export JAVA_OPTS="$JAVA_OPTS -Dspring.profiles.active=prod"
export JAVA_OPTS="$JAVA_OPTS -Dapp.config.path=/etc/myapp"
```

**WebSphere:**
```xml
<!-- JVM custom properties -->
<jvmEntries>
    <property name="spring.profiles.active" value="prod"/>
</jvmEntries>
```

#### IDE Configuration
**IntelliJ IDEA:**
```
Run → Edit Configurations → VM options:
-Dspring.profiles.active=dev -Dapp.debug=true
```

**Eclipse:**
```
Run Configurations → Arguments → VM arguments:
-Dspring.profiles.active=dev -Dapp.debug=true
```

### Programmatic Access & Control

```java
@SpringBootApplication
public class JvmProfileApplication {
    
    public static void main(String[] args) {
        // Set profiles programmatically before Spring starts
        if (System.getProperty("spring.profiles.active") == null) {
            System.setProperty("spring.profiles.active", "default");
        }
        
        SpringApplication app = new SpringApplication(JvmProfileApplication.class);
        
        // Add custom initializer for JVM property handling
        app.addInitializers(new ApplicationContextInitializer<GenericApplicationContext>() {
            @Override
            public void initialize(GenericApplicationContext context) {
                String profiles = System.getProperty("spring.profiles.active");
                if (profiles != null) {
                    context.getEnvironment().setActiveProfiles(profiles.split(","));
                }
            }
        });
        
        app.run(args);
    }
}

@Component
public class JvmPropertyChecker {
    
    @PostConstruct
    public void checkJvmProperties() {
        // Check JVM properties
        String activeProfiles = System.getProperty("spring.profiles.active");
        String userHome = System.getProperty("user.home");
        String javaVersion = System.getProperty("java.version");
        
        System.out.println("JVM Properties:");
        System.out.println("  Active Profiles: " + activeProfiles);
        System.out.println("  User Home: " + userHome);
        System.out.println("  Java Version: " + javaVersion);
        
        // List all properties (for debugging)
        // System.getProperties().list(System.out);
    }
}
```

### Advanced JVM Configuration

#### Shell Script Wrapper
```bash
#!/bin/bash
# run-app.sh

# Default values
PROFILE=${1:-dev}
MEMORY=${2:-512m}
CONFIG_PATH=${3:-/etc/myapp}

JVM_OPTS="-Dspring.profiles.active=$PROFILE"
JVM_OPTS="$JVM_OPTS -Dapp.config.path=$CONFIG_PATH"
JVM_OPTS="$JVM_OPTS -Xmx$MEMORY -Xms256m"
JVM_OPTS="$JVM_OPTS -Djava.security.egd=file:/dev/./urandom"
JVM_OPTS="$JVM_OPTS -Dlogging.config=$CONFIG_PATH/logback.xml"

java $JVM_OPTS -jar myapp.jar
```

#### Production Deployment Script
```bash
#!/bin/bash
# deploy-prod.sh

export JAVA_HOME=/usr/lib/jvm/java-17-openjdk
export APP_HOME=/opt/myapp
export LOG_DIR=/var/log/myapp

cd $APP_HOME

# Stop existing application
pkill -f "myapp.jar"

# Start with production settings
nohup java \
  -Dspring.profiles.active=prod \
  -Dserver.port=8080 \
  -Dlogging.file.name=$LOG_DIR/application.log \
  -Dapp.metrics.enabled=true \
  -Djava.security.egd=file:/dev/./urandom \
  -Xmx1024m -Xms512m \
  -XX:+UseG1GC \
  -jar myapp.jar > $LOG_DIR/startup.log 2>&1 &

echo "Application started with PID: $!"
```

### Advantages & Limitations

**✅ Advantages:**
- Process-level isolation
- Good for application server deployments
- Can be set programmatically
- Consistent across different environments

**❌ Limitations:**
- Requires JVM restart to change
- Can be complex to manage
- Not as flexible as environment variables

## 5. Comparison & Decision Guide <a name="comparison"></a>

### Detailed Comparison Table

| Aspect | Command Line | Environment Variables | JVM System Properties |
|--------|-------------|---------------------|----------------------|
| **Precedence** | Highest | Medium | Medium |
| **Modification** | Per execution | OS/container level | JVM level |
| **Security** | ❌ Visible in process list | ✅ Secure | ⚠️ Visible in JVM args |
| **Persistence** | Temporary | Can be permanent | Temporary |
| **Container Support** | Excellent | Excellent | Good |
| **Cloud Native** | ✅ Ideal | ✅ Ideal | ⚠️ Limited |
| **Debugging** | Easy | Moderate | Easy |
| **Dynamic Changes** | ❌ Requires restart | ✅ Can be updated | ❌ Requires restart |

### Decision Flowchart

```mermaid
graph TD
    A[Choose Profile Activation Method] --> B{Environment?}
    B -->|Container/Cloud| C{Need secrets?}
    B -->|Traditional Server| D{Debugging needs?}
    B -->|Development| E[Use Command Line]
    
    C -->|Yes| F[Use Environment Variables]
    C -->|No| G[Use Command Line]
    
    D -->|High| H[Use JVM System Properties]
    D -->|Low| I[Use Command Line]
    
    E --> J[Simple and explicit]
    F --> K[Secure and flexible]
    G --> L[Explicit and clear]
    H --> M[Easy to debug]
    I --> N[Quick and simple]
```

### Best Practices by Scenario

#### Development Environment
```bash
# Command line (recommended)
./mvnw spring-boot:run -Dspring-boot.run.arguments="--spring.profiles.active=dev,debug"

# OR JVM properties
java -Dspring.profiles.active=dev -jar target/myapp.jar
```

#### CI/CD Pipeline
```yaml
# GitHub Actions example
jobs:
  deploy:
    steps:
    - name: Deploy to Production
      run: |
        java -jar myapp.jar \
          --spring.profiles.active=prod \
          --server.port=8080
      env:
        DATABASE_PASSWORD: ${{ secrets.DB_PASSWORD }}
```

#### Production Containers
```dockerfile
FROM openjdk:17-jre-slim

# Default profiles (can be overridden)
ENV SPRING_PROFILES_ACTIVE=prod

COPY target/myapp.jar /app.jar

# Use environment variables for flexibility
ENTRYPOINT ["java", "-jar", "/app.jar"]
```

## 6. Advanced Scenarios <a name="advanced-scenarios"></a>

### Hybrid Approaches

#### Combined Configuration
```bash
#!/bin/bash
# deploy.sh - Uses multiple methods with fallback

# Priority: Command line > Environment > JVM > Default

PROFILE=${1:-$SPRING_PROFILES_ACTIVE}
PROFILE=${PROFILE:-$(java -XshowSettings:properties -version 2>&1 | grep 'spring.profiles.active' | cut -d'=' -f2)}
PROFILE=${PROFILE:-dev}

echo "Using profile: $PROFILE"

java \
  ${JAVA_OPTS} \
  -Dspring.profiles.active=${PROFILE} \
  -jar myapp.jar \
  --spring.profiles.active=${PROFILE}
```

#### Profile Detection & Auto-Configuration
```java
@SpringBootApplication
public class SmartProfileApplication {
    
    public static void main(String[] args) {
        SpringApplication app = new SpringApplication(SmartProfileApplication.class);
        
        // Auto-detect environment and set profiles
        String[] detectedProfiles = detectProfiles();
        app.setAdditionalProfiles(detectedProfiles);
        
        app.run(args);
    }
    
    private static String[] detectProfiles() {
        List<String> profiles = new ArrayList<>();
        
        // Check if running in Docker
        if (Files.exists(Paths.get("/.dockerenv"))) {
            profiles.add("docker");
        }
        
        // Check cloud environment
        if (System.getenv("VCAP_APPLICATION") != null) {
            profiles.add("cloudfoundry");
        } else if (System.getenv("KUBERNETES_SERVICE_HOST") != null) {
            profiles.add("kubernetes");
        }
        
        // Check for development tools
        if (System.getProperty("idea.version") != null || 
            System.getProperty("eclipse.product") != null) {
            profiles.add("ide");
        }
        
        return profiles.toArray(new String[0]);
    }
}
```

### Troubleshooting Common Issues

#### Profile Conflict Resolution
```java
@Component
public class ProfileConflictResolver {
    
    @Autowired
    private Environment env;
    
    @PostConstruct
    public void resolveConflicts() {
        String[] activeProfiles = env.getActiveProfiles();
        
        // Ensure mutually exclusive profiles aren't active together
        if (contains(activeProfiles, "dev") && contains(activeProfiles, "prod")) {
            throw new IllegalStateException("Cannot have both 'dev' and 'prod' profiles active");
        }
        
        // Set default if no profiles active
        if (activeProfiles.length == 0) {
            System.setProperty("spring.profiles.active", "default");
            System.out.println("No active profiles detected, using 'default' profile");
        }
    }
    
    private boolean contains(String[] array, String value) {
        return Arrays.stream(array).anyMatch(value::equals);
    }
}
```

#### Debugging Profile Activation
```java
@Configuration
public class ProfileDebugConfig {
    
    private static final Logger logger = LoggerFactory.getLogger(ProfileDebugConfig.class);
    
    @Autowired
    private Environment environment;
    
    @PostConstruct
    public void debugProfiles() {
        logger.info("=== Profile Debug Information ===");
        logger.info("Active Profiles: {}", Arrays.toString(environment.getActiveProfiles()));
        logger.info("Default Profiles: {}", Arrays.toString(environment.getDefaultProfiles()));
        
        // Check all possible sources
        logger.info("Command Line: {}", System.getProperty("sun.java.command", ""));
        logger.info("Environment Variable: {}", System.getenv("SPRING_PROFILES_ACTIVE"));
        logger.info("JVM Property: {}", System.getProperty("spring.profiles.active"));
        
        // Check configuration files
        logger.info("Application Properties: {}", 
            environment.getProperty("spring.profiles.active", "Not set"));
    }
}
```

### Performance Considerations

#### Profile-Specific Bean Loading
```java
@Configuration
public class OptimizedProfileConfig {
    
    // Eager initialization for critical beans
    @Bean
    @Profile("prod")
    public DataSource prodDataSource() {
        // Production-optimized data source
        HikariDataSource ds = new HikariDataSource();
        ds.setMaximumPoolSize(50);
        ds.setMinimumIdle(10);
        return ds;
    }
    
    // Lazy initialization for development beans
    @Bean
    @Profile("dev")
    @Lazy
    public DataSource devDataSource() {
        // Lightweight development data source
        return new EmbeddedDatabaseBuilder()
            .setType(EmbeddedDatabaseType.H2)
            .build();
    }
}
```

This comprehensive guide covers all three methods of activating Spring Boot profiles, helping you choose the right approach for your specific use case and environment.