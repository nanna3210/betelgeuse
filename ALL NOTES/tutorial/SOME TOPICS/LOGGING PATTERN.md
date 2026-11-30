---
notion_page_id: 3f5db6aa-17a8-81e3-be9a-c6768eb71683
---
Great question, Nav — let’s clear this up.

---

## 📌 `logging.pattern.level` Property

- This property comes from **Spring Boot’s logging system**, specifically its **Logback integration**.
- Spring Boot exposes a set of configuration properties under the `logging.pattern.*` namespace that let you customize how logs are formatted without writing a full `logback-spring.xml`.

---

## 🔎 Key Properties

- **`logging.pattern.console`** → Defines the log format for console output.
- **`logging.pattern.file`** → Defines the log format for file output.
- **`logging.pattern.level`** → Defines how the **log level** (INFO, DEBUG, ERROR, etc.) is displayed in the log pattern.

For example, in `application.yml`:

```yaml
logging:
  pattern:
    console: "%d{yyyy-MM-dd HH:mm:ss} [%thread] %-5level %logger{36} - %msg %n"
    level: "%5p"   # controls how the log level is rendered
```

Here:

- `%5p` means the log level will be printed in a 5-character wide field (e.g., `INFO`, `ERROR`).
- You can change it to something like `[%-5level]` to wrap the level in brackets.

---

## ⚙️ How It Works with OpenTelemetry

- OpenTelemetry **does not define logging patterns**.
- What happens is: when you add the OpenTelemetry Java agent, it can enrich MDC with `trace_id` and `span_id`.
- You then reference those MDC keys in your Spring Boot logging pattern (via `logging.pattern.console` or `logging.pattern.file`).

Example:

```yaml
logging:
  pattern:
    console: "%d{yyyy-MM-dd HH:mm:ss} [%thread] %-5level %logger{36} - %msg trace=%X{trace_id} span=%X{span_id}%n"
```

Now every log line will automatically include the OpenTelemetry trace/span IDs.

---

## ✅ Bottom Line

- `logging.pattern.level` is a **Spring Boot property** (not OpenTelemetry).
- It controls how the **log level** is displayed in your log output.
- OpenTelemetry enriches MDC with extra fields (trace/span IDs), which you can include in your logging patterns — but the **pattern itself is still controlled by Spring Boot/Logback**.

---

Would you like me to show you a **full Spring Boot + OpenTelemetry logging setup** (YAML + sample log output) so you can see exactly how `logging.pattern.level` and trace/span IDs work together in practice?