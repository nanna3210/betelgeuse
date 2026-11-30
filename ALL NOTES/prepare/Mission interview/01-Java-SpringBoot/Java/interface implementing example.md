---
notion_page_id: 3f5db6aa-17a8-81d0-8749-e12a3c9fb5db
---
Sure! Here's a complete example showing how a **Java `enum`** can **implement an interface**, using a "weekdays" enum:

---

## ✅ Step-by-Step: Enum Implementing an Interface

---

### 👇 Interface: `Workable`

```java
public interface Workable {
    boolean isWorkingDay();
}
```

---

### 👇 Enum: `WeekDay` implementing `Workable`

```java
public enum WeekDay implements Workable {
    MONDAY(true),
    TUESDAY(true),
    WEDNESDAY(true),
    THURSDAY(true),
    FRIDAY(true),
    SATURDAY(false),
    SUNDAY(false);

    private final boolean workingDay;

    WeekDay(boolean workingDay) {
        this.workingDay = workingDay;
    }

    @Override
    public boolean isWorkingDay() {
        return workingDay;
    }
}
```

---

### 🔍 Usage Example:

```java
public class Main {
    public static void main(String[] args) {
        for (WeekDay day : WeekDay.values()) {
            System.out.println(day + ": " +
                (day.isWorkingDay() ? "Working Day" : "Holiday"));
        }
    }
}
```

---

### 🧾 Output:

```
MONDAY: Working Day  
TUESDAY: Working Day  
WEDNESDAY: Working Day  
THURSDAY: Working Day  
FRIDAY: Working Day  
SATURDAY: Holiday  
SUNDAY: Holiday  
```

---

## ✅ Summary

|Concept|Used?|
|---|---|
|Enum constants|✅ Yes (`MONDAY`, `TUESDAY`, ...)|
|Interface|✅ `Workable`|
|Method implementation|✅ `isWorkingDay()`|
|Field in enum|✅ `private final boolean`|

Enums can implement interfaces just like classes — but **they can't extend other classes** because they already extend `java.lang.Enum`.

---

Let me know if you’d like an example where each enum constant **overrides methods differently** (called _constant-specific class bodies_).