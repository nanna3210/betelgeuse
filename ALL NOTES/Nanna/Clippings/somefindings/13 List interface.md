---
notion_page_id: 3f5db6aa-17a8-8181-9b02-d735a29a66e0
---
Alright, Nav — let’s expand the **List branch** from `Collection` step by step.

---

## 3️⃣ Subinterface: `List`

- **Extends:** `Collection`
- **Purpose:** Ordered collection, allows duplicates, indexed access.
- **Key Methods:**
    - `get(int index)`
    - `set(int index, E element)`
    - `add(int index, E element)`
    - `remove(int index)`
    - `indexOf(Object o)`
    - `lastIndexOf(Object o)`
    - `listIterator()`

---

## 📊 Mermaid Diagram (List Branch)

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

    class List {
        +get(int index)
        +set(int index, Object)
        +add(int index, Object)
        +remove(int index)
        +indexOf(Object)
        +lastIndexOf(Object)
        +listIterator()
    }

    Collection <|-- List

    %% Concrete Implementations
    class ArrayList
    class LinkedList
    class Vector
    class Stack

    List <|-- ArrayList
    List <|-- LinkedList
    List <|-- Vector
    Vector <|-- Stack
```

---

## 🧠 Key Insight

- **ArrayList:** backed by a dynamic array, fast random access.
- **LinkedList:** doubly linked list, fast insert/remove in middle.
- **Vector:** synchronized version of ArrayList (legacy).
- **Stack:** extends Vector, adds LIFO operations (`push`, `pop`).

---

👉 Do you want me to now expand the **Set branch** (with `HashSet`, `LinkedHashSet`, `TreeSet`) before moving on to `Queue`?

Excellent question, Nav — let’s untangle this carefully.

---

## 🔎 Why `Stack` is connected to `Vector`

- **`Stack` is a concrete class.**
- In Java, `Stack` is declared as:
    
    ```java
    public class Stack<E> extends Vector<E>
    ```
    
- That means `Stack` **inherits** from `Vector` (extends it), rather than implementing it.
- `Vector` itself is a concrete class that implements `List`.
- So the chain looks like this:
    
    ```
    List (interface) → Vector (class) → Stack (class)
    ```
    

---

## 🧠 Key Insight

- `Stack` is not an interface; it’s a **specialized subclass of `Vector`**.
- It adds **LIFO (Last In, First Out)** operations:
    - `push(E item)`
    - `pop()`
    - `peek()`
    - `empty()`
    - `search(Object o)`
- Because `Stack` extends `Vector`, it inherits all the synchronized list behavior of `Vector` but adds stack‑specific methods.

---

## 📊 Corrected Mermaid Diagram (List Branch with Vector & Stack)

```mermaid
classDiagram
    class List {
        +get(int index)
        +set(int index, Object)
        +add(int index, Object)
        +remove(int index)
    }

    class ArrayList
    class LinkedList
    class Vector {
        +addElement(Object)
        +removeElement(Object)
    }
    class Stack {
        +push(Object)
        +pop()
        +peek()
        +empty()
        +search(Object)
    }

    List <|-- ArrayList
    List <|-- LinkedList
    List <|-- Vector
    Vector <|-- Stack
```

---

## 🧩 Why This Matters

- **ArrayList** → fast random access, unsynchronized.
- **LinkedList** → fast insert/remove, unsynchronized.
- **Vector** → synchronized, legacy.
- **Stack** → inherits Vector’s synchronization, adds LIFO operations.

So the arrow from `Stack` to `Vector` means **inheritance (extends)**, not interface implementation.

---

👉 Do you want me to now expand the **Set branch** (with `HashSet`, `LinkedHashSet`, `TreeSet`) step by step, just like we did for `List`?