---
notion_page_id: 3f5db6aa-17a8-8129-a71d-de271fb0dc30
---
Perfect, Nav — let’s make the **volatile problem crystal clear** with a concrete example using **two properties**. This will show how one thread can see a **partially initialized object** if `volatile` is missing.

---

## ⚠️ Singleton Without `volatile`

```java
public class Singleton {
    private static Singleton instance; // no volatile

    private String prop1;
    private String prop2;

    private Singleton() {
        prop1 = "Initialized";
        prop2 = "Ready";
    }

    public static Singleton getInstance() {
        if (instance == null) {
            synchronized (Singleton.class) {
                if (instance == null) {
                    instance = new Singleton(); // risk of reordering!
                }
            }
        }
        return instance;
    }

    public String getProp1() { return prop1; }
    public String getProp2() { return prop2; }
}
```

---

## 🔎 What Can Go Wrong

- Thread A starts creating the `Singleton`.
- Due to **instruction reordering**, the reference `instance` may be assigned **before** `prop1` and `prop2` are initialized.
- Thread B checks `instance != null` and returns it immediately.
- Thread B sees:
    - `prop1 = null` (not yet initialized)
    - `prop2 = null` (not yet initialized)

This is the **partially constructed object problem**.

---

## ✅ Correct Version With `volatile`

```java
public class Singleton {
    private static volatile Singleton instance; // volatile prevents reordering

    private String prop1;
    private String prop2;

    private Singleton() {
        prop1 = "Initialized";
        prop2 = "Ready";
    }

    public static Singleton getInstance() {
        if (instance == null) {
            synchronized (Singleton.class) {
                if (instance == null) {
                    instance = new Singleton(); // safe now
                }
            }
        }
        return instance;
    }
}
```

- `volatile` ensures that once `instance` is visible to other threads, the **constructor has fully completed**.
- Thread B will never see `prop1` or `prop2` as `null`.

---

## 📊 Sequence Diagram: Without vs With `volatile`

```mermaid
sequenceDiagram
    participant ThreadA
    participant ThreadB
    participant Singleton

    ThreadA->>Singleton: getInstance() (instance == null)
    activate Singleton
    Singleton-->>ThreadA: allocate memory
    Singleton-->>ThreadA: assign reference (instance != null)
    note over ThreadA: props not yet initialized
    deactivate Singleton

    ThreadB->>Singleton: getInstance() (sees instance != null)
    Singleton-->>ThreadB: returns partially constructed object
    ThreadB->>ThreadB: prop1=null, prop2=null (BUG!)

    Note over ThreadA,ThreadB: Without volatile → reordering causes partial object

    ThreadA->>Singleton: with volatile, assignment only after full init
    ThreadB->>Singleton: always sees fully constructed object
```

---

## 🧠 Key Takeaway

- **Outer + inner null checks** → performance + correctness.
- **volatile** → prevents reordering and ensures visibility.
- Without `volatile`, you risk returning a **half‑built object** with uninitialized properties.

---

Would you like me to also show a **memory model diagram** (heap + threads view) to visualize how Thread B can “see” the reference before the fields are initialized? That would make the partial initialization bug even more tangible.

Perfect, Nav — let’s make the **volatile issue** super visual with a **memory model diagram**. This will show how Thread A can assign the reference before finishing property initialization, and how Thread B sees a half‑built object.

---

## ⚠️ Without `volatile` (Problem Case)

Imagine the `Singleton` has two properties:

- `prop1 = "Initialized"`
- `prop2 = "Ready"`

### Memory Model Flow

```mermaid
graph TD
    subgraph Heap
        A[Singleton instance reference] --> P1[prop1: null]
        A --> P2[prop2: null]
    end

    subgraph ThreadA
        step1[Allocate memory]
        step2[Assign reference to instance]
        step3[Initialize prop1: Initialized]
        step4[Initialize prop2: Ready]
    end

    subgraph ThreadB
        check[Sees instance != null]
        read1[Reads prop1 -> null]
        read2[Reads prop2 -> null]
    end

    step1 --> step2 --> step3 --> step4
    step2 --> A
    check --> A
    check --> read1
    check --> read2

```

### What happens:

- **Thread A**: assigns `instance` before finishing property initialization.
- **Thread B**: sees `instance != null`, but reads `prop1=null`, `prop2=null`.
- Result → **partially constructed object**.

---

## ✅ With `volatile` (Safe Case)

```mermaid
graph TD
    subgraph Heap
        A[Singleton instance reference] --> P1[prop1: Initialized]
        A --> P2[prop2: Ready]
    end

    subgraph ThreadA
        step1[Allocate memory]
        step2[Initialize prop1: Initialized]
        step3[Initialize prop2: Ready]
        step4[Assign reference to instance]
    end

    subgraph ThreadB
        check[Sees instance != null]
        read1[Reads prop1 -> Initialized]
        read2[Reads prop2 -> Ready]
    end

    step1 --> step2 --> step3 --> step4
    step4 --> A
    check --> A
    check --> read1
    check --> read2

```

### What happens:

- **volatile** prevents reordering.
- Reference is assigned **only after full initialization**.
- **Thread B** always sees a fully constructed object.

---

## 🧠 Key Takeaway

- Without `volatile` → risk of **half‑built object** (props null).
- With `volatile` → guarantees **visibility + ordering**, so other threads only see a fully initialized object.

---

Would you like me to also create a **side‑by‑side timeline diagram** (Thread A vs Thread B execution steps) to show how reordering causes the bug and how volatile fixes it? That would make the race condition even clearer.

