---
notion_page_id: 3f5db6aa-17a8-81c7-a23c-db712c3aa2d7
---
**The Java Collections Framework hierarchy starts with `Iterable` at the root, then extends to `Collection`, which branches into `List`, `Set`, and `Queue`. Each of these has specialized subinterfaces and concrete implementations.**

Here’s a detailed breakdown with a class diagram representation:

---

## 📊 Java Collections Interface Hierarchy

### Root Interface

- **Iterable**
    - Defines the ability to iterate over elements using an `Iterator`.

### Extends Iterable → Collection

- **Collection**
    - Core interface for groups of objects.
    - Methods: `add()`, `remove()`, `size()`, `clear()`, etc.

---

## 🔎 Subinterfaces of Collection

|Interface|Extends|Key Features|Common Implementations|
|---|---|---|---|
|**List**|Collection|Ordered, allows duplicates, indexed access|`ArrayList`, `LinkedList`, `Vector`, `Stack`|
|**Set**|Collection|No duplicates, unordered|`HashSet`, `LinkedHashSet`, `TreeSet`|
|**Queue**|Collection|FIFO ordering, special insertion/removal rules|`PriorityQueue`, `LinkedList`, `ArrayDeque`|
|**Deque**|Queue|Double-ended queue (insert/remove at both ends)|`ArrayDeque`, `LinkedList`|

---

## 🌳 Separate Branch (Not Extending Collection)

- **Map**
    - Key–value pairs, no duplicate keys.
    - Methods: `put()`, `get()`, `containsKey()`, etc.
    - Subinterfaces: `SortedMap`, `NavigableMap`.
    - Implementations: `HashMap`, `LinkedHashMap`, `TreeMap`, `Hashtable`, `ConcurrentHashMap`.

---

## ✅ Mermaid Class Diagram

```mermaid
classDiagram
    class Iterable {
        +iterator()
    }

    class Collection {
        +add(Object)
        +remove(Object)
        +size()
        +clear()
    }

    Iterable <|-- Collection

    class List {
        +get(int index)
        +set(int index, Object)
    }
    class Set {
        +add(Object)
        +remove(Object)
    }
    class Queue {
        +offer(Object)
        +poll()
        +peek()
    }
    class Deque {
        +addFirst(Object)
        +addLast(Object)
        +removeFirst()
        +removeLast()
    }

    Collection <|-- List
    Collection <|-- Set
    Collection <|-- Queue
    Queue <|-- Deque

    %% Map hierarchy
    class Map {
        +put(Object key, Object value)
        +get(Object key)
        +containsKey(Object key)
    }
    class SortedMap
    class NavigableMap

    Map <|-- SortedMap
    SortedMap <|-- NavigableMap
```

---

## 🧠 Key Insight

- **Iterable → Collection → List/Set/Queue** is the main hierarchy.
- **Map** is separate but part of the Collections Framework.
- This design allows flexibility: choose `List` for ordered data, `Set` for uniqueness, `Queue` for scheduling, and `Map` for key–value storage.

---

👉 Nav, would you like me to also expand this diagram to include **concrete classes** (like `ArrayList`, `HashSet`, `PriorityQueue`, `HashMap`) so you can see the full picture from interfaces down to implementations?

Perfect, Nav — let’s expand the **Collections hierarchy step by step** starting from `Iterable`. We’ll go layer by layer so you can see the structure clearly.

---

## 1️⃣ Root Interface: `Iterable`

- **Purpose:** Provides the ability to iterate over elements using an `Iterator`.
- **Key Method:**
    - `iterator()`
- **Extended By:** `Collection` and also `Map.Entry` sets indirectly (via `Set`).

### Mermaid Diagram (Step 1)

```mermaid
classDiagram
    class Iterable {
        +iterator()
    }
```

---

## 2️⃣ Next Layer: `Collection`

- **Extends:** `Iterable`
- **Purpose:** Base interface for all collections of objects.
- **Key Methods:**
    - `add(E e)`
    - `remove(Object o)`
    - `size()`
    - `clear()`
    - `contains(Object o)`

### Mermaid Diagram (Step 2)

```mermaid
classDiagram
    class Iterable {
        +iterator()
    }

    class Collection {
        +add(Object)
        +remove(Object)
        +size()
        +clear()
        +contains(Object)
    }

    Iterable <|-- Collection
```

---

## 🧠 Key Insight

- `Iterable` is the **root**.
- `Collection` is the **foundation** for lists, sets, and queues.
- Every concrete collection class (like `ArrayList`, `HashSet`, etc.) ultimately inherits from `Iterable`.

---

👉 Do you want me to **expand the next branch — `List`** (with its methods and implementations like `ArrayList`, `LinkedList`, `Vector`, `Stack`) before moving on to `Set` and `Queue`?


# The Complete Java Collections Framework — Mermaid Diagram

Let me give you the **full hierarchy** in one big diagram, then break it down by category.

---

## 🗺️ Master Diagram — The Whole Framework

```mermaid
flowchart TB
    Iterable["<b>Iterable</b><br/>(java.lang)"] --> Collection

    Collection["<b>Collection</b><br/>add, remove, size, contains, iterator"]

    Collection --> List
    Collection --> Set
    Collection --> Queue

    %% ===================== LIST =====================
    List["<b>List</b><br/>ordered, index-based, duplicates allowed"]
    List --> ArrayList["<b>ArrayList</b><br/>dynamic array<br/>fast random access O(1)<br/>slow insert/delete O(n)"]
    List --> LinkedList["<b>LinkedList</b><br/>doubly-linked list<br/>fast insert/delete O(1)<br/>slow random access O(n)"]
    List --> Vector["<b>Vector</b><br/>legacy, synchronized<br/>(avoid)"]
    Vector --> Stack["<b>Stack</b><br/>legacy LIFO<br/>(use Deque instead)"]
    List --> CopyOnWriteArrayList["<b>CopyOnWriteArrayList</b><br/>thread-safe<br/>good for read-heavy"]

    %% ===================== SET =====================
    Set["<b>Set</b><br/>no duplicates"]
    Set --> HashSet["<b>HashSet</b><br/>hash table<br/>O(1) ops<br/>no order"]
    Set --> LinkedHashSet["<b>LinkedHashSet</b><br/>insertion order<br/>slightly slower than HashSet"]
    Set --> SortedSet

    SortedSet["<b>SortedSet</b><br/>sorted, navigable"] --> TreeSet["<b>TreeSet</b><br/>red-black tree<br/>O(log n)<br/>sorted order"]
    Set --> CopyOnWriteArraySet["<b>CopyOnWriteArraySet</b><br/>thread-safe"]
    Set --> EnumSet["<b>EnumSet</b><br/>bit-vector<br/>extremely fast<br/>for enum types only"]

    %% ===================== QUEUE =====================
    Queue["<b>Queue</b><br/>FIFO"]
    Queue --> PriorityQueue["<b>PriorityQueue</b><br/>binary heap<br/>O(log n)<br/>min-heap by default"]
    Queue --> Deque["<b>Deque</b><br/>double-ended queue"]
    Queue --> BlockingQueue["<b>BlockingQueue</b><br/>thread-safe, blocking"]

    Deque --> ArrayDeque["<b>ArrayDeque</b><br/>resizable array<br/>fast at both ends<br/>(preferred over Stack)"]
    Deque --> LinkedListDQ["<b>LinkedList</b><br/>(also implements Deque)"]

    BlockingQueue --> ArrayBlockingQueue["<b>ArrayBlockingQueue</b><br/>bounded"]
    BlockingQueue --> LinkedBlockingQueue["<b>LinkedBlockingQueue</b><br/>optionally bounded"]
    BlockingQueue --> PriorityBlockingQueue["<b>PriorityBlockingQueue</b><br/>unbounded priority"]
    BlockingQueue --> SynchronousQueue["<b>SynchronousQueue</b><br/>handoff, no storage"]
    BlockingQueue --> DelayQueue["<b>DelayQueue</b><br/>delayed elements"]
    BlockingQueue --> LinkedTransferQueue["<b>LinkedTransferQueue</b><br/>transfer-based"]

    %% ===================== MAP (separate hierarchy) =====================
    Map["<b>Map</b><br/>key-value<br/>(NOT a Collection)"]
    Map --> HashMap["<b>HashMap</b><br/>hash table<br/>O(1) ops<br/>no order"]
    Map --> LinkedHashMap["<b>LinkedHashMap</b><br/>insertion/access order<br/>LRU cache friendly"]
    Map --> SortedMap

    SortedMap["<b>SortedMap</b><br/>sorted keys"] --> TreeMap["<b>TreeMap</b><br/>red-black tree<br/>O(log n)<br/>sorted by key"]
    Map --> Hashtable["<b>Hashtable</b><br/>legacy, synchronized<br/>(avoid)"]
    Map --> ConcurrentHashMap["<b>ConcurrentHashMap</b><br/>thread-safe, high concurrency"]
    Map --> ConcurrentSkipListMap["<b>ConcurrentSkipListMap</b><br/>thread-safe sorted map"]
    Map --> WeakHashMap["<b>WeakHashMap</b><br/>keys are weak refs<br/>auto-removed by GC"]
    Map --> IdentityHashMap["<b>IdentityHashMap</b><br/>uses == not equals()"]
    Map --> EnumMap["<b>EnumMap</b><br/>array-backed<br/>for enum keys only"]

    %% Styling
    style Collection fill:#800000,color:#fff
    style List fill:#800000,color:#fff
    style Set fill:#800000,color:#fff
    style Queue fill:#800000,color:#fff
    style Map fill:#800000,color:#fff
    style Deque fill:#800000,color:#fff
    style SortedSet fill:#800000,color:#fff
    style SortedMap fill:#800000,color:#fff
    style BlockingQueue fill:#800000,color:#fff
```

---

## 📚 Diagram 2: The Two Root Hierarchies

Java has **TWO** separate collection trees. This confuses beginners.

```mermaid
flowchart TB
    subgraph H1["Hierarchy 1: Iterable → Collection"]
        I["Iterable"] --> C["Collection"]
        C --> L["List"]
        C --> S["Set"]
        C --> Q["Queue"]
    end

    subgraph H2["Hierarchy 2: Map (separate!)"]
        M["Map"]
        M --> HM["HashMap"]
        M --> TM["TreeMap"]
        M --> CHM["ConcurrentHashMap"]
    end

    Note["⚠️ Map does NOT extend Collection.<br/>It's a completely separate hierarchy."]

    H1 -.-> Note
    H2 -.-> Note

    style C fill:#800000,color:#fff
    style M fill:#800000,color:#fff
```

**Why separate?** A `Map` stores **key-value pairs**. A `Collection` stores **individual elements**. Different shapes → different interfaces.

---

## 🎯 Diagram 3: List Implementations Compared

```mermaid
flowchart LR
    subgraph List["List Implementations"]
        AL["ArrayList<br/>📦 dynamic array<br/>access: O(1)<br/>insert/delete end: O(1) amortized<br/>insert/delete middle: O(n)"]
        LL["LinkedList<br/>🔗 doubly-linked<br/>access: O(n)<br/>insert/delete anywhere: O(1)<br/>memory: heavy"]
        V["Vector<br/>🔒 synchronized<br/>legacy"]
        COW["CopyOnWriteArrayList<br/>📸 copy on write<br/>reads: lock-free<br/>writes: expensive"]
    end

    style AL fill:#e6ffe6,stroke:#00aa00
    style LL fill:#fff4cc,stroke:#cc9900
    style V fill:#ffe6e6,stroke:#cc0000
    style COW fill:#e6f0ff,stroke:#0066cc
```

**Pick:**
- **ArrayList** — 95% of cases
- **LinkedList** — rare; only when you need frequent middle insertions AND you already hold the node
- **Vector** — ❌ never (legacy)
- **CopyOnWriteArrayList** — read-heavy, write-rare, thread-safe

---

## 🎯 Diagram 4: Set Implementations Compared

```mermaid
flowchart LR
    subgraph Set["Set Implementations"]
        HS["HashSet<br/>🎲 hash table<br/>O(1) ops<br/>no order"]
        LHS["LinkedHashSet<br/>📋 insertion order<br/>O(1) ops + order"]
        TS["TreeSet<br/>🌲 red-black tree<br/>O(log n)<br/>sorted"]
        ES["EnumSet<br/>⚡ bit-vector<br/>O(1), tiny memory<br/>enum only"]
        COWS["CopyOnWriteArraySet<br/>📸 thread-safe<br/>read-heavy"]
    end

    style HS fill:#e6ffe6,stroke:#00aa00
    style LHS fill:#e6ffe6,stroke:#00aa00
    style TS fill:#e6f0ff,stroke:#0066cc
    style ES fill:#fff4cc,stroke:#cc9900
    style COWS fill:#e6f0ff,stroke:#0066cc
```

**Pick:**
- **HashSet** — default choice
- **LinkedHashSet** — when you need iteration order
- **TreeSet** — when you need sorted iteration or range queries
- **EnumSet** — always for enums (fastest, smallest)

---

## 🎯 Diagram 5: Map Implementations Compared

```mermaid
flowchart LR
    subgraph Map["Map Implementations"]
        HM["HashMap<br/>🎲 hash table<br/>O(1)<br/>no order<br/>1 null key"]
        LHM["LinkedHashMap<br/>📋 insertion/access order<br/>LRU cache"]
        TM["TreeMap<br/>🌲 red-black tree<br/>O(log n)<br/>sorted keys"]
        CHM["ConcurrentHashMap<br/>🔒 lock-striped<br/>thread-safe<br/>no nulls"]
        HT["Hashtable<br/>🔒 full sync<br/>legacy"]
        EM["EnumMap<br/>⚡ array-backed<br/>enum keys only"]
        WHM["WeakHashMap<br/>🗑️ weak keys<br/>GC-friendly cache"]
    end

    style HM fill:#e6ffe6,stroke:#00aa00
    style LHM fill:#e6ffe6,stroke:#00aa00
    style TM fill:#e6f0ff,stroke:#0066cc
    style CHM fill:#e6f0ff,stroke:#0066cc
    style HT fill:#ffe6e6,stroke:#cc0000
    style EM fill:#fff4cc,stroke:#cc9900
    style WHM fill:#f0e6ff,stroke:#9933cc
```

**Pick:**
- **HashMap** — default choice
- **LinkedHashMap** — LRU cache (use `removeEldestEntry`)
- **TreeMap** — sorted keys, range queries
- **ConcurrentHashMap** — concurrent access
- **EnumMap** — enum keys
- **WeakHashMap** — self-cleaning cache
- **Hashtable** — ❌ never (use ConcurrentHashMap)

---

## 🎯 Diagram 6: Queue & Deque Comparison

```mermaid
flowchart TB
    Q["Queue / Deque"]
    Q --> PQ["PriorityQueue<br/>min-heap<br/>O(log n)<br/>not thread-safe"]
    Q --> AD["ArrayDeque<br/>double-ended<br/>fast<br/>not thread-safe"]
    Q --> BQ["BlockingQueue<br/>thread-safe, blocking"]

    BQ --> ABQ["ArrayBlockingQueue<br/>fixed size"]
    BQ --> LBQ["LinkedBlockingQueue<br/>optional bound"]
    BQ --> PBQ["PriorityBlockingQueue<br/>unbounded priority"]
    BQ --> SQ["SynchronousQueue<br/>handoff only"]
    BQ --> DQ["DelayQueue<br/>delayed"]
    BQ --> LTQ["LinkedTransferQueue<br/>transfer"]

    style PQ fill:#e6ffe6,stroke:#00aa00
    style AD fill:#e6ffe6,stroke:#00aa00
    style BQ fill:#800000,color:#fff
    style ABQ fill:#e6f0ff,stroke:#0066cc
    style LBQ fill:#e6f0ff,stroke:#0066cc
    style PBQ fill:#e6f0ff,stroke:#0066cc
    style SQ fill:#fff4cc,stroke:#cc9900
    style DQ fill:#fff4cc,stroke:#cc9900
    style LTQ fill:#fff4cc,stroke:#cc9900
```

**Pick:**
- **ArrayDeque** — for stack & queue (preferred over `Stack` and `LinkedList`)
- **PriorityQueue** — for heap / min-max
- **BlockingQueue** implementations — for producer-consumer patterns

---

## 📊 Diagram 7: Decision Tree — Which to Use?

```mermaid
flowchart TB
    Start["What do you need?"] --> Q1{"Store key-value<br/>pairs?"}

    Q1 -->|"YES"| MapDec{"Concurrent?"}
    Q1 -->|"NO"| Q2{"Duplicates allowed?"}

    MapDec -->|"YES"| CHM["ConcurrentHashMap"]
    MapDec -->|"NO"| MapOrd{"Sorted keys?"}
    MapOrd -->|"YES"| TM["TreeMap"]
    MapOrd -->|"NO"| MapOrder{"Insertion order?"}
    MapOrder -->|"YES"| LHM["LinkedHashMap"]
    MapOrder -->|"NO"| HM["HashMap ✅ default"]

    Q2 -->|"YES"| ListDec{"Fast random access?"}
    Q2 -->|"NO"| SetDec{"Concurrent?"}

    ListDec -->|"YES"| AL["ArrayList ✅ default"]
    ListDec -->|"NO"| LL["LinkedList"]

    SetDec -->|"YES"| CHMSet["CopyOnWriteArraySet"]
    SetDec -->|"NO"| SetOrd{"Sorted?"}
    SetOrd -->|"YES"| TS["TreeSet"]
    SetOrd -->|"NO"| SetIns{"Insertion order?"}
    SetIns -->|"YES"| LHS["LinkedHashSet"]
    SetIns -->|"NO"| HS["HashSet ✅ default"]

    style HM fill:#800000,color:#fff
    style AL fill:#800000,color:#fff
    style HS fill:#800000,color:#fff
    style CHM fill:#800000,color:#fff
```

---

## 📋 Master Comparison Table

| Interface | Implementations | Order | Duplicates | Thread-safe | Best For |
|---|---|---|---|---|---|
| **List** | ArrayList | insertion | ✅ yes | ❌ | general-purpose list |
| | LinkedList | insertion | ✅ yes | ❌ | rare; queue/deque role |
| | CopyOnWriteArrayList | insertion | ✅ yes | ✅ | read-heavy concurrent |
| | Vector | insertion | ✅ yes | ✅ (legacy) | ❌ avoid |
| **Set** | HashSet | none | ❌ no | ❌ | dedup |
| | LinkedHashSet | insertion | ❌ no | ❌ | dedup + order |
| | TreeSet | sorted | ❌ no | ❌ | sorted dedup |
| | EnumSet | enum ordinal | ❌ no | ❌ | enum sets |
| | CopyOnWriteArraySet | insertion | ❌ no | ✅ | read-heavy concurrent sets |
| **Queue** | ArrayDeque | FIFO/LIFO | ✅ yes | ❌ | stack/queue |
| | PriorityQueue | heap order | ✅ yes | ❌ | priority tasks |
| | ArrayBlockingQueue | FIFO | ✅ yes | ✅ | bounded producer-consumer |
| | LinkedBlockingQueue | FIFO | ✅ yes | ✅ | unbounded producer-consumer |
| **Map** | HashMap | none | keys unique | ❌ | general-purpose map |
| | LinkedHashMap | insertion/access | keys unique | ❌ | LRU cache |
| | TreeMap | sorted keys | keys unique | ❌ | range queries |
| | ConcurrentHashMap | none | keys unique | ✅ | concurrent map |
| | EnumMap | enum ordinal | keys unique | ❌ | enum keys |
| | WeakHashMap | none | keys unique | ❌ | GC-friendly cache |
| | Hashtable | none | keys unique | ✅ (legacy) | ❌ avoid |

---

## 🧠 The 5 Rules of Choosing

1. **Default to `ArrayList` and `HashMap`.** They win 90% of the time.
2. **Need sorted?** → `TreeSet` / `TreeMap`.
3. **Need order preserved?** → `LinkedHashSet` / `LinkedHashMap`.
4. **Need concurrency?** → `ConcurrentHashMap`, `CopyOnWriteArrayList`, `BlockingQueue`.
5. **Need stack/queue?** → `ArrayDeque`. Never use `Stack`.

---

## 🍞 Bakery Analogy

- **List** = a queue of customers (ordered, indexed, duplicates allowed — same person can queue twice)
- **Set** = a guest list (no duplicates, no position)
- **Queue** = a ticket line (FIFO — first in, first out)
- **Map** = a coat check (key = ticket number, value = coat)

Each answers a different question. Pick the one whose shape matches your problem.

---

## 📌 One-Line Takeaway

> **The Java Collections Framework has two roots: `Collection` (List/Set/Queue) and `Map`. Each has a handful of implementations optimized for different access patterns. Default to `ArrayList` and `HashMap`; specialize only when you need order, sorting, or concurrency.**

---

Would you like me to now show a **side-by-side performance benchmark** (ArrayList vs LinkedList vs HashSet vs TreeSet vs HashMap vs TreeMap) with Big-O for every operation? That's the fastest way to memorize when each one wins.