---
notion_page_id: 3f5db6aa-17a8-8148-baca-dcb0b5f1ff18
---
```mermaid
classDiagram
    direction TB

    %% Interface Hierarchy
    class Iterable~E~ {
        <<interface>>
        +iterator() Iterator~E~
        +forEach(Consumer~? super E~ action)
        +spliterator() Spliterator~E~
    }

    class Collection~E~ {
        <<interface>>
        +add(E e) boolean
        +remove(Object o) boolean
        +contains(Object o) boolean
        +size() int
        +isEmpty() boolean
        +clear() void
        +stream() Stream~E~
        +toArray() Object[]
    }

    class List~E~ {
        <<interface>>
        +get(int index) E
        +set(int index, E element) E
        +add(int index, E element) void
        +remove(int index) E
        +indexOf(Object o) int
    }

    class Set~E~ {
        <<interface>>
    }

    class SortedSet~E~ {
        <<interface>>
        +first() E
        +last() E
        +headSet(E toElement) SortedSet~E~
        +tailSet(E fromElement) SortedSet~E~
    }

    class NavigableSet~E~ {
        <<interface>>
        +lower(E e) E
        +floor(E e) E
        +ceiling(E e) E
        +higher(E e) E
        +pollFirst() E
        +pollLast() E
    }

    class Queue~E~ {
        <<interface>>
        +offer(E e) boolean
        +poll() E
        +peek() E
        +element() E
    }

    class Deque~E~ {
        <<interface>>
        +addFirst(E e) void
        +addLast(E e) void
        +pollFirst() E
        +pollLast() E
        +peekFirst() E
        +peekLast() E
        +push(E e) void
        +pop() E
    }

    %% Inheritance Relationships
    Iterable <|-- Collection
    Collection <|-- List
    Collection <|-- Set
    Collection <|-- Queue

    Set <|-- SortedSet
    SortedSet <|-- NavigableSet

    Queue <|-- Deque

    %% Key Implementation Examples
    class ArrayList~E~ {
        +"Dynamic Array"
    }
    class HashSet~E~ {
        +"HashTable"
    }
    class TreeSet~E~ {
        +"Red-Black Tree"
    }
    class ArrayDeque~E~ {
        +"Resizable Array"
    }
    class LinkedList~E~ {
        +"Doubly Linked List"
    }

    List <|.. ArrayList : implements
    Set <|.. HashSet : implements
    NavigableSet <|.. TreeSet : implements
    Deque <|.. ArrayDeque : implements
    List <|.. LinkedList : implements
    Deque <|.. LinkedList : implements
```

```mermaid
flowchart TD
    A["CPU Cache\n(Nanoseconds)"] --> B["RAM\n(Microseconds)"]
    B --> C["Redis Cache\n(Sub-milliseconds)"]
    C --> D["Database Query\n(Milliseconds)"]
    D --> E["Remote Database\n(Tens/Hundreds of ms)"]

    classDef fast fill:#2e7d32,stroke:#1b5e20,color:#fff;
    classDef medium fill:#f57f17,stroke:#fbc02d,color:#fff;
    classDef slow fill:#c62828,stroke:#b71c1c,color:#fff;

    class A,B fast;
    class C,D medium;
    class E slow;
```