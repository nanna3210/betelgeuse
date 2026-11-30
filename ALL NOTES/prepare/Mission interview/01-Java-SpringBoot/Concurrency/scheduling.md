---
notion_page_id: 3f5db6aa-17a8-8177-8f70-c27af41b561d
---
If you want to do this in **plain Java (no Spring, no Spring Boot)**, there are **3 common ways**. I’ll start from the **simplest and correct enterprise-safe way**.

---

## ✅ BEST & RECOMMENDED: `ScheduledExecutorService`

This is the **modern and correct** way in core Java.

---

### 1️⃣ Basic Idea

- Java runs a scheduler in the background
    
- Every Monday at **12:00 AM**
    
- Sends message (email / SMS / log / API call)
    

---

### 2️⃣ Example: Send Message Every Monday 12 AM

```java
import java.time.*;
import java.util.concurrent.*;

public class WeeklyNotification {

    public static void main(String[] args) {

        ScheduledExecutorService scheduler =
                Executors.newSingleThreadScheduledExecutor();

        long initialDelay = getInitialDelayToMondayMidnight();
        long period = TimeUnit.DAYS.toSeconds(7);

        scheduler.scheduleAtFixedRate(
                () -> sendMessage(),
                initialDelay,
                period,
                TimeUnit.SECONDS
        );
    }

    private static void sendMessage() {
        System.out.println("Sending message to customer at " + LocalDateTime.now());
        // Email / SMS / WhatsApp API call here
    }

    private static long getInitialDelayToMondayMidnight() {
        LocalDateTime now = LocalDateTime.now(ZoneId.of("Asia/Kolkata"));

        LocalDateTime nextMondayMidnight = now
                .with(TemporalAdjusters.nextOrSame(DayOfWeek.MONDAY))
                .withHour(0).withMinute(0).withSecond(0);

        if (now.compareTo(nextMondayMidnight) >= 0) {
            nextMondayMidnight = nextMondayMidnight.plusWeeks(1);
        }

        return Duration.between(now, nextMondayMidnight).getSeconds();
    }
}
```

---

### ✔ Why this is good

✔ Core Java  
✔ No external libraries  
✔ No deprecated APIs  
✔ Thread-safe  
✔ Used in real systems

---

## 2️⃣ SIMPLE BUT OLD WAY: `Timer` & `TimerTask` (NOT recommended)

```java
Timer timer = new Timer();

timer.scheduleAtFixedRate(new TimerTask() {
    @Override
    public void run() {
        System.out.println("Sending message...");
    }
}, delay, 7L * 24 * 60 * 60 * 1000);
```

❌ Problems:

- Single thread
    
- If one task fails → timer dies
    
- Deprecated usage style
    

👉 **Avoid in production**

---

## 3️⃣ OS LEVEL (BEST FOR REAL PRODUCTION)

Instead of Java doing scheduling, **let OS handle it**.

### Linux (cron)

```bash
0 0 * * 1 java -jar notification.jar
```

### Windows (Task Scheduler)

- Trigger → Weekly → Monday → 12:00 AM
    
- Action → `java -jar app.jar`
    

✔ Most reliable  
✔ Survives JVM crash  
✔ Zero code complexity

---

## 📌 Which Should YOU Choose?

|Scenario|Choice|
|---|---|
|Learning / simple app|`ScheduledExecutorService`|
|Production (server)|OS Cron / Task Scheduler|
|Spring Boot app|`@Scheduled`|
|Distributed systems|Quartz / Cloud scheduler|

---

## ✅ Final Recommendation

Since you asked **“simple Java”** 👇  
👉 **Use `ScheduledExecutorService`**

If you want next:

- Email example (JavaMail)
    
- SMS example
    
- WhatsApp example
    
- Retry & failure handling
    

Just tell me 👍