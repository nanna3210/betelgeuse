---
notion_page_id: 3f5db6aa-17a8-8180-9a59-c4b7b60c2178
---
Great question!

By default, **Java doesn't assign "priority" to objects** unless you define it explicitly — **priority is not a built-in property of Java objects**.

But if you're asking this in the context of **`PriorityQueue`**, here’s the full explanation:

---

## ✅ In a `PriorityQueue`:

### 🔸 Default Priority Rule

If you add objects **without a custom `Comparator`**, the `PriorityQueue` uses the object's **natural ordering**, defined by:

```java
public interface Comparable<T> {
    int compareTo(T o);
}
```

### So, the "default priority" of an object depends on:

- Whether it **implements `Comparable`**
    
- What its `compareTo()` method returns
    

---

### 🧪 Example 1: Strings (have default priority)

```java
PriorityQueue<String> pq = new PriorityQueue<>();
pq.offer("Banana");
pq.offer("Apple");
pq.offer("Cherry");

System.out.println(pq.poll()); // Apple (alphabetically first)
```

Here:

- Strings implement `Comparable<String>`
    
- The **natural order** is **alphabetical (A-Z)**
    

So, the **default priority** is based on lexicographic order.

---

### 🧪 Example 2: Custom object (no default priority)

```java
class Patient {
    String name;
    int severity;

    Patient(String name, int severity) {
        this.name = name;
        this.severity = severity;
    }
}
```

If you try this:

```java
PriorityQueue<Patient> pq = new PriorityQueue<>();
pq.offer(new Patient("Alice", 3)); // ❌ Compilation error
```

You get:

> `ClassCastException` or a compile-time error  
> Because Java doesn't know how to compare `Patient` objects — **they have no default priority**.

---

## 🧠 So what is the "default priority"?

|Type|Default Priority|
|---|---|
|`String`|Alphabetical order|
|`Integer`, `Double`|Numeric (ascending)|
|Custom Class|❌ No default — must implement `Comparable` or provide `Comparator`|
|`PriorityQueue<Object>`|❌ Throws exception if not comparable|

---

## ✅ To Set Custom Priority

You either:

1. **Implement `Comparable<T>`** in your class:
    

```java
class Patient implements Comparable<Patient> {
    int severity;

    public int compareTo(Patient other) {
        return Integer.compare(other.severity, this.severity); // higher severity first
    }
}
```

2. **Use a `Comparator<Patient>`** when constructing the queue:
    

```java
PriorityQueue<Patient> pq = new PriorityQueue<>(
    Comparator.comparingInt(Patient::getSeverity).reversed()
);
```

---

### Summary

- Java objects **do not have a default priority**
    
- `PriorityQueue` needs a **natural order (`Comparable`)** or a **custom `Comparator`**
    
- Types like `String`, `Integer`, etc., have a built-in order
    
- Custom classes must define how they should be prioritized
    

---

Let me know if you want a working demo of custom priority logic!