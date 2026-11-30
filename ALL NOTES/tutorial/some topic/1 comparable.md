---
notion_page_id: 3f5db6aa-17a8-81ac-aa99-f47ef10294f1
---
Perfect, Nav — let’s implement `Comparable` with **multiple fields** so you can see how ordering works when one field ties.

---

## ⚙️ Example: Person with `age` and `name`

```java
class Person implements Comparable<Person> {
    int age;
    String name;

    Person(int age, String name) {
        this.age = age;
        this.name = name;
    }

    @Override
    public int compareTo(Person other) {
        // First compare by age
        int ageCompare = Integer.compare(this.age, other.age);

        if (ageCompare != 0) {
            return ageCompare; // if ages differ, return result
        }

        // If age is same, compare by name (lexicographically)
        return this.name.compareTo(other.name);
    }

    @Override
    public String toString() {
        return name + " (" + age + ")";
    }
}
```

---

## 📊 Usage

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        List<Person> people = Arrays.asList(
            new Person(25, "Nav"),
            new Person(30, "Arjun"),
            new Person(25, "Karan"),
            new Person(30, "Bala")
        );

        Collections.sort(people);

        System.out.println(people);
        // Output: [Karan (25), Nav (25), Arjun (30), Bala (30)]
    }
}
```

---

## 📊 Diagram

```mermaid
flowchart LR
    subgraph Comparable
        A[Person List] --> B[compareTo method]
        B --> C[Compare age]
        C --> D[If age equal, compare name]
    end

    subgraph Comparator
        E[Person List] --> F[Comparator compare method]
        F --> G[Compare age]
        G --> H[If age equal, compare name]
    end

```

---

## ✅ Key Takeaways

- `Comparable` lets you define **one ordering** inside the class.
- You can chain comparisons: first by age, then by name, then by another field if needed.
- This is common in enterprise apps (e.g., sorting payments by date, then by amount, then by ID).

---

Would you like me to extend this into a **multi‑field comparison chain** (age → name → city) so you can see how to build a hierarchy of comparisons for complex domain objects like `Payment` or `Customer`?
Great, Nav — let’s implement the **multi‑field comparison (age → name)** using a **Comparator** instead of `Comparable`. This way, you can define sorting logic externally without modifying the `Person` class itself.

---

## ⚙️ Person Class

```java
class Person {
    int age;
    String name;

    Person(int age, String name) {
        this.age = age;
        this.name = name;
    }

    @Override
    public String toString() {
        return name + " (" + age + ")";
    }
}
```

---

## ⚙️ Comparator Implementation

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        List<Person> people = Arrays.asList(
            new Person(25, "Nav"),
            new Person(30, "Arjun"),
            new Person(25, "Karan"),
            new Person(30, "Bala")
        );

        // Comparator: first by age, then by name
        Comparator<Person> byAgeThenName = Comparator
            .comparingInt((Person p) -> p.age)
            .thenComparing(p -> p.name);

        Collections.sort(people, byAgeThenName);

        System.out.println(people);
        // Output: [Karan (25), Nav (25), Arjun (30), Bala (30)]
    }
}
```

---

## 📊 Diagram

```mermaid
flowchart TD
    A[Comparator: byAgeThenName] --> B[Compare age]
    B -->|Different| C[Order by age]
    B -->|Same| D[Compare name]
    D --> E[Order by name]
```

---

## ✅ Key Points

- **Comparable** → one ordering inside the class (`compareTo`).
- **Comparator** → external, flexible ordering (`compare`).
- With `Comparator`, you can chain multiple fields using `thenComparing`.
- This is the **industry standard** way in modern Java (especially with lambdas/streams).

---

👉 Do you want me to extend this into a **Comparator chain with three fields** (age → name → city) so you can see how to build complex sorting logic for real‑world domain objects like `Customer` or `Payment`?
Got it, Nav — let’s implement a **Comparator** using a separate class (no lambdas), so you can see the classic way of doing multi‑field comparisons.

---

## ⚙️ Person Class

```java
class Person {
    int age;
    String name;

    Person(int age, String name) {
        this.age = age;
        this.name = name;
    }

    @Override
    public String toString() {
        return name + " (" + age + ")";
    }
}
```

---

## ⚙️ Comparator Class

```java
import java.util.Comparator;

public class PersonAgeNameComparator implements Comparator<Person> {
    @Override
    public int compare(Person p1, Person p2) {
        // First compare by age
        int ageCompare = Integer.compare(p1.age, p2.age);

        if (ageCompare != 0) {
            return ageCompare; // if ages differ, return result
        }

        // If age is same, compare by name
        return p1.name.compareTo(p2.name);
    }
}
```

---

## ⚙️ Usage in Main

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        List<Person> people = Arrays.asList(
            new Person(25, "Nav"),
            new Person(30, "Arjun"),
            new Person(25, "Karan"),
            new Person(30, "Bala")
        );

        Collections.sort(people, new PersonAgeNameComparator());

        System.out.println(people);
        // Output: [Karan (25), Nav (25), Arjun (30), Bala (30)]
    }
}
```

---

## 📊 Diagram

```mermaid
flowchart TD
    A[PersonAgeNameComparator] --> B[Compare age]
    B -->|Different| C[Order by age]
    B -->|Same| D[Compare name]
    D --> E[Order by name]
```

---

## ✅ Key Points

- **Comparable** → logic inside the class (`compareTo`).
- **Comparator** → logic in a separate class (`compare`).
- This approach is useful when you don’t want to modify the domain class or when you need multiple sorting strategies.

---

Would you like me to extend this into a **set of multiple Comparator classes** (e.g., `PersonAgeComparator`, `PersonNameComparator`, `PersonAgeNameComparator`) so you can see how to plug in different strategies depending on the sorting requirement?