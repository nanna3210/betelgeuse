---
notion_page_id: 3f5db6aa-17a8-81e2-a63b-fc510bd58c27
---
Great! Let's now enhance the `WeekDay` enum by adding a **member variable**, say `shortName` (like `Mon`, `Tue`, etc.), and integrate it with both:

- ✅ an **abstract method**
    
- ✅ a **concrete method**
    
- ✅ a **constructor with parameter**
    

---

### ✅ Enhanced `WeekDay` Enum with:

- `shortName` (member variable)
    
- Constructor to initialize it
    
- Abstract method `isWorkingDay()`
    
- Concrete method `getDisplayName()`
    

```java
public enum WeekDay {
    MONDAY("Mon") {
        @Override
        public boolean isWorkingDay() {
            return true;
        }
    },
    TUESDAY("Tue") {
        @Override
        public boolean isWorkingDay() {
            return true;
        }
    },
    WEDNESDAY("Wed") {
        @Override
        public boolean isWorkingDay() {
            return true;
        }
    },
    THURSDAY("Thu") {
        @Override
        public boolean isWorkingDay() {
            return true;
        }
    },
    FRIDAY("Fri") {
        @Override
        public boolean isWorkingDay() {
            return true;
        }
    },
    SATURDAY("Sat") {
        @Override
        public boolean isWorkingDay() {
            return false;
        }
    },
    SUNDAY("Sun") {
        @Override
        public boolean isWorkingDay() {
            return false;
        }
    };

    // ✅ Member variable
    private final String shortName;

    // ✅ Constructor (private by default in enums)
    WeekDay(String shortName) {
        this.shortName = shortName;
    }

    // ✅ Abstract method
    public abstract boolean isWorkingDay();

    // ✅ Concrete method
    public String getDisplayName() {
        return name().charAt(0) + name().substring(1).toLowerCase();
    }

    public String getShortName() {
        return shortName;
    }
}
```

---

### ✅ Example Usage

```java
public class Main {
    public static void main(String[] args) {
        for (WeekDay day : WeekDay.values()) {
            System.out.printf(
                "%-9s | Short: %s | Working Day? %s%n",
                day.getDisplayName(),
                day.getShortName(),
                day.isWorkingDay() ? "Yes" : "No"
            );
        }
    }
}
```

---

### 🧾 Output:

```
Monday    | Short: Mon | Working Day? Yes
Tuesday   | Short: Tue | Working Day? Yes
Wednesday | Short: Wed | Working Day? Yes
Thursday  | Short: Thu | Working Day? Yes
Friday    | Short: Fri | Working Day? Yes
Saturday  | Short: Sat | Working Day? No
Sunday    | Short: Sun | Working Day? No
```

---

Would you like to add even more data to each enum constant — like `dayNumber` (1 = Monday, 7 = Sunday) or localized names (Hindi, etc.)?