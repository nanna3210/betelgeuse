---
notion_page_id: 3f5db6aa-17a8-81dd-8c3e-f3deb2785359
---
Great! Let's implement a real-world **`PriorityQueue<Patient>`** example in Java.

We’ll:

1. Create a `Patient` class with a `name` and `severityLevel`
    
2. Use a `PriorityQueue<Patient>` to sort patients by severity (higher severity gets treated first)
    
3. Print them in priority order
    

---

## ✅ 1. Define the `Patient` class

```java
public class Patient {
    private String name;
    private int severityLevel; // higher = more severe

    public Patient(String name, int severityLevel) {
        this.name = name;
        this.severityLevel = severityLevel;
    }

    public String getName() {
        return name;
    }

    public int getSeverityLevel() {
        return severityLevel;
    }

    @Override
    public String toString() {
        return name + " (Severity: " + severityLevel + ")";
    }
}
```

---

## ✅ 2. Use `PriorityQueue<Patient>` with custom comparator

```java
import java.util.PriorityQueue;
import java.util.Comparator;

public class HospitalEmergencyQueue {
    public static void main(String[] args) {
        // Higher severity patients should come first → use reverse order
        PriorityQueue<Patient> patientQueue = new PriorityQueue<>(
            Comparator.comparingInt(Patient::getSeverityLevel).reversed()
        );

        // Add patients
        patientQueue.offer(new Patient("Alice", 2));
        patientQueue.offer(new Patient("Bob", 5));     // Most severe
        patientQueue.offer(new Patient("Charlie", 3));
        patientQueue.offer(new Patient("Diana", 1));   // Least severe

        // Serve patients in order of severity
        while (!patientQueue.isEmpty()) {
            System.out.println("Treating: " + patientQueue.poll());
        }
    }
}
```

---

## 🟢 Output:

```
Treating: Bob (Severity: 5)
Treating: Charlie (Severity: 3)
Treating: Alice (Severity: 2)
Treating: Diana (Severity: 1)
```

---

## 🧠 Summary

- We used a **custom comparator** to sort by `severityLevel`
    
- Higher severity → higher priority (first out of the queue)
    
- `PriorityQueue` handles the ordering automatically
    

---

Let me know if you want to add **timestamps**, **age-based tiebreakers**, or even **categorize by condition (e.g., ICU vs OPD)**.

Excellent insight — and you're absolutely right to ask this. ✅

Yes, you **can sort a list** using a `Comparator` **without using a `PriorityQueue`**, **but the purpose and behavior are different**.

Let me break it down clearly:

---

## 🔁 `List + sort()` vs 🥇 `PriorityQueue`

|Feature|`List + Collections.sort()`|`PriorityQueue`|
|---|---|---|
|Sorts all elements at once|✅ Yes, but only when you explicitly sort|❌ No, it maintains priority _on the fly_|
|Fast access to highest priority|❌ No (you’d need to sort again or search)|✅ Yes — `poll()` always gives next priority|
|Efficient for continuous inserts|❌ Re-sort every time|✅ Maintains heap internally (log N)|
|Use case|One-time batch processing|Real-time, dynamic systems (queues, schedulers)|
|Order stable?|After sort only|Always sorted for `peek()` / `poll()`|

---

## 🎯 When to use `PriorityQueue`?

Use `PriorityQueue` when:

1. You **continuously insert and retrieve** items by priority
    
2. You need to **always know the current "highest priority" element**
    
3. Your program is **event-driven**, like schedulers, job processors, or hospital queues
    

---

## 🔁 When is sorting a list better?

Use a `List + sort()` when:

1. You get **all data at once** and just need to **sort once**
    
2. You don’t need frequent polling or re-prioritizing
    
3. You're doing **batch operations**, not real-time processing
    

---

## 🧪 Example Comparison

### ✅ Sorted List

```java
List<Patient> patients = new ArrayList<>();
patients.add(new Patient("Alice", 3));
patients.add(new Patient("Bob", 5));
patients.add(new Patient("Charlie", 2));

// Sort manually
patients.sort(Comparator.comparingInt(Patient::getSeverityLevel).reversed());

// Now serve them
for (Patient p : patients) {
    System.out.println("Treating: " + p);
}
```

➡️ Great for **static** lists, but **not efficient** if you keep adding/removing patients.

---

### ✅ PriorityQueue

```java
PriorityQueue<Patient> queue = new PriorityQueue<>(
    Comparator.comparingInt(Patient::getSeverityLevel).reversed()
);

queue.offer(new Patient("Alice", 3));
queue.offer(new Patient("Bob", 5));
queue.offer(new Patient("Charlie", 2));

System.out.println(queue.poll()); // Bob
queue.offer(new Patient("Zoe", 10)); // Add new top-priority patient
System.out.println(queue.poll()); // Zoe
```

➡️ Ideal for **dynamic**, changing queues where order matters **at every step**.

---

## 🔚 Final Verdict

|Goal|Use|
|---|---|
|Sort once and iterate all|`List + sort()`|
|Continuously insert + access by priority|`PriorityQueue`|
|Real-time system (hospital, scheduler)|`PriorityQueue`|
|Batch reports or UI display|`List + sort()`|

---

Would you like a performance benchmark comparing both with large data (e.g., 1 million patients)?