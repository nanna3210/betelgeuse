---
notion_page_id: 3f5db6aa-17a8-81ef-ba36-e5d01bbbcd0d
---
### **Step-by-Step Guide to Configuring Logback in Spring Boot**

🚀 **Goal:** Set up structured logging in Spring Boot using `logback-spring.xml` with **Console and File logging**, including **log rotation**.

---

## **🛠 Step 1: Remove Unnecessary Configurations**

If you've previously set up logging in `application.properties` or `logback.xml`, remove them to avoid conflicts.

### **Check and Delete (if exists):**

```sh
src/main/resources/application.properties  # Remove logging-related configs
src/main/resources/logback.xml  # Delete if present
```

---

## **🛠 Step 2: Create a `logback-spring.xml` File**

👉 **Location:**  
📁 `src/main/resources/logback-spring.xml`

```xml
<configuration>
    <!-- Define log file location -->
    <property name="LOG_PATH" value="logs/" />
    <property name="LOG_FILE" value="app.log" />

    <!-- Console Appender -->
    <appender name="CONSOLE" class="ch.qos.logback.core.ConsoleAppender">
        <encoder>
            <pattern>%d{yyyy-MM-dd HH:mm:ss} [%thread] %-5level %logger{36} - %msg%n</pattern>
        </encoder>
    </appender>

    <!-- File Appender with Log Rotation -->
    <appender name="FILE" class="ch.qos.logback.core.rolling.RollingFileAppender">
        <file>${LOG_PATH}${LOG_FILE}</file>
        <rollingPolicy class="ch.qos.logback.core.rolling.TimeBasedRollingPolicy">
            <fileNamePattern>${LOG_PATH}app-%d{yyyy-MM-dd}.log</fileNamePattern>
            <maxHistory>30</maxHistory>  <!-- Keep logs for 30 days -->
        </rollingPolicy>
        <encoder>
            <pattern>%d{yyyy-MM-dd HH:mm:ss} [%thread] %-5level %logger{36} - %msg%n</pattern>
        </encoder>
    </appender>

    <!-- Logger for your package -->
    <logger name="com.barclays" level="DEBUG"/>

    <!-- Root Logger (Applies to all logs) -->
    <root level="INFO">
        <appender-ref ref="CONSOLE"/>
        <appender-ref ref="FILE"/>
    </root>
</configuration>
```

---

## **🛠 Step 3: Verify Logback is Enabled in `application.properties`**

(Optional) You can define **log levels** in `application.properties`:

```properties
logging.level.root=INFO
logging.level.com.barclays=DEBUG
```

---

## **🛠 Step 4: Run Your Spring Boot Application**

```sh
mvn spring-boot:run
```

OR

```sh
java -jar target/your-app.jar
```

✅ You should see **logs in the console** and a **log file** (`logs/app.log`) being created.

---

## **🛠 Step 5: Verify Log Rotation (Optional)**

1. Let the application run for a day (or manually change the system date).
2. Check the `logs/` folder.
3. You should see rotated log files like:
    
    ```
    logs/app-2025-03-14.log
    logs/app-2025-03-13.log
    ```
    

---

## **🚀 Summary:**

✔ **Delete `logback.xml` and `application.properties` logging settings**  
✔ **Create `logback-spring.xml`**  
✔ **Use console and file appenders with rotation**  
✔ **Run the application and verify logs**

Now, your Spring Boot app logs efficiently! 🚀🔥


No, the **code written in `logback.xml` will still work in `logback-spring.xml`** without any modifications. However, **`logback-spring.xml` provides additional features** that `logback.xml` does not support, such as:

### ✅ **What Works in Both `logback.xml` and `logback-spring.xml`**

✔ Log level configurations  
✔ Appenders (Console, File, RollingFile, etc.)  
✔ Pattern Layouts  
✔ Logger definitions

---

### 🚀 **Additional Features in `logback-spring.xml`**

1️⃣ **Property Placeholder Support (`${}`)**

- In `logback.xml`, environment variables and properties **won’t resolve** automatically.
- In `logback-spring.xml`, they **will be resolved dynamically**.

**Example: Using Spring Boot properties**

```xml
<property name="LOG_PATH" value="${LOG_PATH:/var/logs/app/}" />
<appender name="FILE" class="ch.qos.logback.core.FileAppender">
    <file>${LOG_PATH}/app.log</file>
    <encoder>
        <pattern>%d{yyyy-MM-dd HH:mm:ss} - %msg%n</pattern>
    </encoder>
</appender>
```

**👉 Works only in `logback-spring.xml`**, not in `logback.xml`.

---

2️⃣ **Spring Profiles (`<springProfile>` Tag)**

- You can **define different logging configurations for different environments**.
- This is **not possible** in `logback.xml`.

**Example: Different Logging Levels for `dev` and `prod`**

```xml
<springProfile name="dev">
    <logger name="com.barclays" level="DEBUG"/>
</springProfile>

<springProfile name="prod">
    <logger name="com.barclays" level="ERROR"/>
</springProfile>
```

**👉 Only works in `logback-spring.xml`.**

---

### ❌ **What Won't Work in `logback.xml`**

- `${}` placeholders **won't resolve** in `logback.xml`.
- `<springProfile>` **is not supported** in `logback.xml`.

---

### 🔥 **Final Verdict:**

✔ **`logback.xml` will work in `logback-spring.xml` without changes**.  
✔ But **if you want to use Spring Boot features**, **always prefer `logback-spring.xml`**. 🚀