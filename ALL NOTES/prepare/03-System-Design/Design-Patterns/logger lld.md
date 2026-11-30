---
notion_page_id: 3f5db6aa-17a8-8175-8718-fd8688f53a32
---
Here’s how a **Logger LLD using Chain of Responsibility Design Pattern** would look:

---

# Low-Level Design — Logger (Chain of Responsibility Pattern)

## 🎯 Goal

Design a logger framework that allows **multiple loggers** (e.g., Console, File, Database, Remote) to process log messages in sequence, where each handler decides whether to handle or pass the request along.

---

## 🔑 Core Entities

### 1. **LogLevel (Enum)**

Defines severity levels:

```java
public enum LogLevel {
    INFO,
    DEBUG,
    ERROR
}
```

---

### 2. **Logger (Abstract Handler)**

Base class for all loggers.

```java
public abstract class Logger {
    protected LogLevel level;
    protected Logger nextLogger;

    public Logger(LogLevel level) {
        this.level = level;
    }

    public void setNextLogger(Logger nextLogger) {
        this.nextLogger = nextLogger;
    }

    public void logMessage(LogLevel requestLevel, String message) {
        if (this.level == requestLevel) {
            write(message);
        }
        if (nextLogger != null) {
            nextLogger.logMessage(requestLevel, message);
        }
    }

    protected abstract void write(String message);
}
```

---

### 3. **Concrete Handlers**

Each logger writes to a different target.

- **ConsoleLogger**
    

```java
public class ConsoleLogger extends Logger {
    public ConsoleLogger(LogLevel level) {
        super(level);
    }

    @Override
    protected void write(String message) {
        System.out.println("[Console]: " + message);
    }
}
```

- **FileLogger**
    

```java
public class FileLogger extends Logger {
    public FileLogger(LogLevel level) {
        super(level);
    }

    @Override
    protected void write(String message) {
        // Append message to file
        System.out.println("[File]: " + message);
    }
}
```

- **ErrorLogger**
    

```java
public class ErrorLogger extends Logger {
    public ErrorLogger(LogLevel level) {
        super(level);
    }

    @Override
    protected void write(String message) {
        System.err.println("[Error]: " + message);
    }
}
```

---

### 4. **Client Setup (Chain Creation)**

```java
public class LoggerChain {
    public static Logger getLoggerChain() {
        Logger errorLogger = new ErrorLogger(LogLevel.ERROR);
        Logger fileLogger = new FileLogger(LogLevel.DEBUG);
        Logger consoleLogger = new ConsoleLogger(LogLevel.INFO);

        errorLogger.setNextLogger(fileLogger);
        fileLogger.setNextLogger(consoleLogger);

        return errorLogger;  // Head of chain
    }
}
```

---

### 5. **Usage**

```java
public class Main {
    public static void main(String[] args) {
        Logger loggerChain = LoggerChain.getLoggerChain();

        loggerChain.logMessage(LogLevel.INFO, "This is an information.");
        loggerChain.logMessage(LogLevel.DEBUG, "This is a debug message.");
        loggerChain.logMessage(LogLevel.ERROR, "This is an error message.");
    }
}
```

---

## 📌 Flow

1. **Client** calls `logMessage(level, message)` on head of chain.
    
2. **Each handler** checks if it should handle the log.
    
3. If yes → it writes. Regardless, it forwards to `nextLogger`.
    
4. This ensures flexibility: logs can be sent to **multiple destinations** without changing client code.
    

---

✅ Benefits:

- Open/closed principle: add new loggers without modifying existing ones.
    
- Flexible chain arrangement.
    
- Multiple handlers can act on the same message.
    

---

👉 Do you want me to also make a **UML sequence/structure diagram** for this logger chain so it’s easier to visualize?