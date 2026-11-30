---
notion_page_id: 3f5db6aa-17a8-81d6-824a-e446b847ab12
---
Sure! Let's break down your `logback.xml` configuration **line by line** to understand what each section does.

---

## **1️⃣ XML Declaration**

```xml
<?xml version="1.0" encoding="UTF-8"?>
<configuration>
```

- Declares that this is an **XML** file with UTF-8 encoding.
- `<configuration>` is the **root element** of the Logback configuration.

---

## **2️⃣ Appenders:**

Logback uses **appenders** to define where and how logs are stored/output.

### **📌 DEBUG Appender**

```xml
<appender name="DEBUG" class="ch.qos.logback.core.ConsoleAppender">
```

- Defines an **appender** named `"DEBUG"`.
- `ConsoleAppender` outputs logs **to the console (stdout)**.

#### **Encoder (Pattern)**

```xml
    <encoder>
        <pattern>
            [Date=%d{MM/dd/yyyy}] [Time=%d{HH:mm:ss}] [Thread=%t] [Level=%p]
            [LOB=CardPayments] [APP=COMS] [BP=Forms] [Class=%c] [Method=%M]
            [HEADERINFO=%X{header_info}] [User=%X{client_id}] [Trace:%X{request_id}]
            [FRIENDLY_MSG=%m]%n
        </pattern>
    </encoder>
```

- Defines **log message format** using placeholders:
    - **`%d{MM/dd/yyyy}`** → Log Date (e.g., `04/01/2025`).
    - **`%d{HH:mm:ss}`** → Log Time (e.g., `14:32:10`).
    - **`%t`** → Thread name.
    - **`%p`** → Log level (DEBUG, INFO, WARN, ERROR).
    - **`%c`** → Logger name (typically the class).
    - **`%M`** → Method name where the log was generated.
    - **`%X{header_info}`** → MDC (Mapped Diagnostic Context) variable `header_info`.
    - **`%m`** → The actual log message.
    - **`%n`** → Newline.

---

### **📌 INFO Appender**

```xml
<appender name="INFO" class="ch.qos.logback.core.ConsoleAppender">
```

- Similar to `DEBUG`, but used for **INFO-level logs**.

---

### **📌 ERROR Appender**

```xml
<appender name="ERROR" class="ch.qos.logback.core.ConsoleAppender">
```

- Captures logs with **ERROR level and above**.
- Additional fields:
    
    ```xml
    [%X{svc_info}] [%X{err_info}]
    ```
    
    - `%X{svc_info}` → Captures **service-related details**.
    - `%X{err_info}` → Captures **error-specific details**.

---

### **📌 WARN Appender**

```xml
<appender name="WARN" class="ch.qos.logback.core.ConsoleAppender">
```

- Used for **WARN logs**.
- Includes **source and destination IPs**:
    
    ```xml
    [SourceIP=%X{source_ip}, DestIP=%X{dest_ip}]
    ```
    
    - `%X{source_ip}` → Captures **client's IP address**.
    - `%X{dest_ip}` → Captures **server's IP address**.

---

## **3️⃣ Logger Definitions**

Loggers define **which logs** should be captured by which appenders.

### **DEBUG Logger**

```xml
<logger name="DEBUG" additivity="false" level="debug">
    <appender-ref ref="DEBUG" />
</logger>
```

- **`name="DEBUG"`** → This logger handles all logs with `"DEBUG"` level.
- **`level="debug"`** → Captures logs of **DEBUG or higher** (INFO, WARN, ERROR).
- **`additivity="false"`** → Prevents logs from being sent to the root logger.
- **References `DEBUG` appender** → Sends logs to the `DEBUG` appender.

---

### **INFO Logger**

```xml
<logger name="INFO" additivity="false" level="info">
    <appender-ref ref="INFO" />
</logger>
```

- Handles **INFO-level** logs.
- Uses the `"INFO"` appender.

---

### **ERROR Logger**

```xml
<logger name="ERROR" additivity="false" level="error">
    <appender-ref ref="ERROR" />
</logger>
```

- Handles **ERROR-level** logs.
- Uses the `"ERROR"` appender.

---

### **WARN Logger**

```xml
<logger name="WARN" additivity="false" level="warn">
    <appender-ref ref="WARN" />
</logger>
```

- Handles **WARN-level** logs.
- Uses the `"WARN"` appender.

---

## **4️⃣ Root Logger**

```xml
<root level="info">
    <appender-ref ref="INFO"/>
    <appender-ref ref="DEBUG"/>
    <appender-ref ref="ERROR"/>
    <appender-ref ref="WARN"/>
</root>
```

- **Default logging level** is `INFO` (logs INFO, WARN, ERROR but not DEBUG).
- **All appenders** are referenced:
    - `INFO`
    - `DEBUG`
    - `ERROR`
    - `WARN`
- Ensures that all logs are properly handled.

---

## **Final Summary**

|Component|Purpose|
|---|---|
|`<configuration>`|Root element for Logback XML|
|`<appender>`|Defines where logs go (console, file, etc.)|
|`<logger>`|Controls which logs get written to which appenders|
|`<root>`|Default logger if no specific logger is found|

---

### **🔹 What Happens When You Log?**

1. You log an `INFO` message → Goes to `INFO` appender.
2. You log a `DEBUG` message → Goes to `DEBUG` appender.
3. You log an `ERROR` message → Goes to `ERROR` appender.
4. You log a `WARN` message → Goes to `WARN` appender.

---

### **🔥 Key Takeaways**

✔ **Multiple appenders allow different log levels to be handled separately.**  
✔ **MDC (`%X{key}`) helps add dynamic values like `source_ip`, `request_id`.**  
✔ **Root logger ensures logs are not lost.**

---

💡 **Now, if you need further modifications (e.g., file logging, JSON formatting), let me know!** 🚀