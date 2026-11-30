---
notion_page_id: 3f5db6aa-17a8-8136-863a-d5d1c8bea223
---
collection
```mermaid
classDiagram
    direction BT
    %% Core Interfaces
    Iterable <|-- Collection
    Collection <|-- List
    Collection <|-- Set
    Collection <|-- Queue
    Set <|-- SortedSet
    SortedSet <|-- NavigableSet
    Queue <|-- Deque
    Queue <|-- BlockingQueue
    BlockingQueue <|-- BlockingDeque
    BlockingQueue <|-- TransferQueue
    
    %% List implementations
    List <|.. ArrayList
    List <|.. LinkedList
    List <|.. Vector
    Vector <|-- Stack
    List <|.. CopyOnWriteArrayList
    
    %% Deque implementation
    Deque <|.. LinkedList
    Deque <|.. ArrayDeque
    
    %% Set implementations
    Set <|.. HashSet
    HashSet <|-- LinkedHashSet
    NavigableSet <|.. TreeSet
    Set <|.. EnumSet
    Set <|.. CopyOnWriteArraySet
    NavigableSet <|.. ConcurrentSkipListSet
    
    %% Queue implementations
    Queue <|.. PriorityQueue
    Queue <|.. ConcurrentLinkedQueue
    Deque <|.. ConcurrentLinkedDeque
    
    %% BlockingQueue implementations
    BlockingQueue <|.. ArrayBlockingQueue
    BlockingQueue <|.. LinkedBlockingQueue
    BlockingQueue <|.. PriorityBlockingQueue
    BlockingQueue <|.. DelayQueue
    BlockingQueue <|.. SynchronousQueue
    
    %% BlockingDeque implementation
    BlockingDeque <|.. LinkedBlockingDeque
    
    %% TransferQueue implementation
    TransferQueue <|.. LinkedTransferQueue
```