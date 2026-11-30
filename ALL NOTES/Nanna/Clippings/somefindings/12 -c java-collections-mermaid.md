---
notion_page_id: 3f5db6aa-17a8-8188-9d07-ff4b8efa10a9
---
## Complete Collections Framework Hierarchy
```mermaid
classDiagram
    %% ========================================
    %% CORE INTERFACES
    %% ========================================
    class Iterable {
        <<interface>>
        +iterator() Iterator~T~
        +forEach(Consumer) void
        +spliterator() Spliterator~T~
    }
    class Collection {
        <<interface>>
        +add(E) boolean
        +addAll(Collection) boolean
        +remove(Object) boolean
        +removeAll(Collection) boolean
        +retainAll(Collection) boolean
        +clear() void
        +contains(Object) boolean
        +containsAll(Collection) boolean
        +isEmpty() boolean
        +size() int
        +toArray() Object[]
        +toArray(T[]) T[]
        +stream() Stream~E~
        +parallelStream() Stream~E~
        +removeIf(Predicate) boolean
    }
    class List {
        <<interface>>
        +get(int) E
        +set(int, E) E
        +add(int, E) void
        +remove(int) E
        +indexOf(Object) int
        +lastIndexOf(Object) int
        +listIterator() ListIterator~E~
        +listIterator(int) ListIterator~E~
        +subList(int, int) List~E~
        +sort(Comparator) void
        +replaceAll(UnaryOperator) void
    }
    class Set {
        <<interface>>
        +add(E) boolean
        +remove(Object) boolean
        +contains(Object) boolean
        %% Inherits all Collection methods
        %% No duplicate elements allowed
    }
    class SortedSet {
        <<interface>>
        +comparator() Comparator~E~
        +first() E
        +last() E
        +headSet(E) SortedSet~E~
        +tailSet(E) SortedSet~E~
        +subSet(E, E) SortedSet~E~
    }
    class NavigableSet {
        <<interface>>
        +lower(E) E
        +floor(E) E
        +ceiling(E) E
        +higher(E) E
        +pollFirst() E
        +pollLast() E
        +descendingSet() NavigableSet~E~
        +descendingIterator() Iterator~E~
        +subSet(E, boolean, E, boolean) NavigableSet~E~
        +headSet(E, boolean) NavigableSet~E~
        +tailSet(E, boolean) NavigableSet~E~
    }
    class Queue {
        <<interface>>
        +offer(E) boolean
        +poll() E
        +peek() E
        +element() E
        +remove() E
        +add(E) boolean
    }
    class Deque {
        <<interface>>
        +addFirst(E) void
        +addLast(E) void
        +offerFirst(E) boolean
        +offerLast(E) boolean
        +removeFirst() E
        +removeLast() E
        +pollFirst() E
        +pollLast() E
        +getFirst() E
        +getLast() E
        +peekFirst() E
        +peekLast() E
        +removeFirstOccurrence(Object) boolean
        +removeLastOccurrence(Object) boolean
        +push(E) void
        +pop() E
        +descendingIterator() Iterator~E~
    }
    class BlockingQueue {
        <<interface>>
        +put(E) void
        +take() E
        +offer(E, long, TimeUnit) boolean
        +poll(long, TimeUnit) E
        +remainingCapacity() int
        +drainTo(Collection) int
        +drainTo(Collection, int) int
    }
    class BlockingDeque {
        <<interface>>
        +putFirst(E) void
        +putLast(E) void
        +takeFirst() E
        +takeLast() E
        +offerFirst(E, long, TimeUnit) boolean
        +offerLast(E, long, TimeUnit) boolean
        +pollFirst(long, TimeUnit) E
        +pollLast(long, TimeUnit) E
    }
    class TransferQueue {
        <<interface>>
        +tryTransfer(E) boolean
        +transfer(E) void
        +tryTransfer(E, long, TimeUnit) boolean
        +hasWaitingConsumer() boolean
        +getWaitingConsumerCount() int
    }
    %% ========================================
    %% LIST IMPLEMENTATIONS
    %% ========================================
    class ArrayList {
        -Object[] elementData
        -int size
        +ArrayList()
        +ArrayList(int)
        +ArrayList(Collection)
        +trimToSize() void
        +ensureCapacity(int) void
        +clone() Object
        +get(int) E
        +set(int, E) E
        +add(E) boolean
        +add(int, E) void
        +remove(int) E
        +remove(Object) boolean
        +clear() void
        +addAll(Collection) boolean
        +addAll(int, Collection) boolean
        +removeRange(int, int) void
        +indexOf(Object) int
        +lastIndexOf(Object) int
        +contains(Object) boolean
        +size() int
        +isEmpty() boolean
        +toArray() Object[]
    }
    class LinkedList {
        -Node~E~ first
        -Node~E~ last
        -int size
        +LinkedList()
        +LinkedList(Collection)
        +getFirst() E
        +getLast() E
        +removeFirst() E
        +removeLast() E
        +addFirst(E) void
        +addLast(E) void
        +contains(Object) boolean
        +add(E) boolean
        +remove(Object) boolean
        +addAll(Collection) boolean
        +addAll(int, Collection) boolean
        +clear() void
        +get(int) E
        +set(int, E) E
        +add(int, E) void
        +remove(int) E
        +indexOf(Object) int
        +lastIndexOf(Object) int
        +peek() E
        +element() E
        +poll() E
        +remove() E
        +offer(E) boolean
        +offerFirst(E) boolean
        +offerLast(E) boolean
        +peekFirst() E
        +peekLast() E
        +pollFirst() E
        +pollLast() E
        +push(E) void
        +pop() E
        +descendingIterator() Iterator~E~
    }
    class Vector {
        -Object[] elementData
        -int elementCount
        -int capacityIncrement
        +Vector()
        +Vector(int)
        +Vector(int, int)
        +Vector(Collection)
        +copyInto(Object[]) void
        +trimToSize() void
        +ensureCapacity(int) void
        +setSize(int) void
        +capacity() int
        +size() int
        +isEmpty() boolean
        +elements() Enumeration~E~
        +contains(Object) boolean
        +indexOf(Object) int
        +indexOf(Object, int) int
        +lastIndexOf(Object) int
        +lastIndexOf(Object, int) int
        +elementAt(int) E
        +firstElement() E
        +lastElement() E
        +setElementAt(E, int) void
        +removeElementAt(int) void
        +insertElementAt(E, int) void
        +addElement(E) void
        +removeElement(Object) boolean
        +removeAllElements() void
    }
    class Stack {
        +Stack()
        +push(E) E
        +pop() E
        +peek() E
        +empty() boolean
        +search(Object) int
    }
    class CopyOnWriteArrayList {
        -Object[] array
        +CopyOnWriteArrayList()
        +CopyOnWriteArrayList(Collection)
        +CopyOnWriteArrayList(E[])
        +size() int
        +isEmpty() boolean
        +contains(Object) boolean
        +indexOf(Object) int
        +indexOf(E, int) int
        +lastIndexOf(Object) int
        +lastIndexOf(E, int) int
        +clone() Object
        +toArray() Object[]
        +get(int) E
        +set(int, E) E
        +add(E) boolean
        +add(int, E) void
        +remove(int) E
        +remove(Object) boolean
        +addIfAbsent(E) boolean
        +addAllAbsent(Collection) int
        +clear() void
        +addAll(Collection) boolean
        +addAll(int, Collection) boolean
    }
    %% ========================================
    %% SET IMPLEMENTATIONS
    %% ========================================
    class HashSet {
        -HashMap~E,Object~ map
        +HashSet()
        +HashSet(Collection)
        +HashSet(int)
        +HashSet(int, float)
        +iterator() Iterator~E~
        +size() int
        +isEmpty() boolean
        +contains(Object) boolean
        +add(E) boolean
        +remove(Object) boolean
        +clear() void
        +clone() Object
    }
    class LinkedHashSet {
        +LinkedHashSet()
        +LinkedHashSet(int)
        +LinkedHashSet(int, float)
        +LinkedHashSet(Collection)
        %% Maintains insertion order
        %% Inherits all HashSet methods
    }
    class TreeSet {
        -NavigableMap~E,Object~ m
        +TreeSet()
        +TreeSet(Comparator)
        +TreeSet(Collection)
        +TreeSet(SortedSet)
        +iterator() Iterator~E~
        +descendingIterator() Iterator~E~
        +descendingSet() NavigableSet~E~
        +size() int
        +isEmpty() boolean
        +contains(Object) boolean
        +add(E) boolean
        +remove(Object) boolean
        +clear() void
        +addAll(Collection) boolean
        +subSet(E, E) SortedSet~E~
        +headSet(E) SortedSet~E~
        +tailSet(E) SortedSet~E~
        +comparator() Comparator~E~
        +first() E
        +last() E
        +lower(E) E
        +floor(E) E
        +ceiling(E) E
        +higher(E) E
        +pollFirst() E
        +pollLast() E
        +clone() Object
    }
    class EnumSet {
        <<abstract>>
        +noneOf(Class) EnumSet~E~
        +allOf(Class) EnumSet~E~
        +copyOf(EnumSet) EnumSet~E~
        +copyOf(Collection) EnumSet~E~
        +complementOf(EnumSet) EnumSet~E~
        +of(E) EnumSet~E~
        +of(E, E) EnumSet~E~
        +of(E, E, E) EnumSet~E~
        +of(E, E, E, E) EnumSet~E~
        +of(E, E, E, E, E) EnumSet~E~
        +range(E, E) EnumSet~E~
        +clone() EnumSet~E~
    }
    class CopyOnWriteArraySet {
        -CopyOnWriteArrayList~E~ al
        +CopyOnWriteArraySet()
        +CopyOnWriteArraySet(Collection)
        +size() int
        +isEmpty() boolean
        +contains(Object) boolean
        +toArray() Object[]
        +clear() void
        +remove(Object) boolean
        +add(E) boolean
        +addAll(Collection) boolean
        +removeAll(Collection) boolean
        +retainAll(Collection) boolean
        +iterator() Iterator~E~
    }
    class ConcurrentSkipListSet {
        -ConcurrentNavigableMap~E,Object~ m
        +ConcurrentSkipListSet()
        +ConcurrentSkipListSet(Comparator)
        +ConcurrentSkipListSet(Collection)
        +ConcurrentSkipListSet(SortedSet)
        +clone() ConcurrentSkipListSet~E~
        +size() int
        +isEmpty() boolean
        +contains(Object) boolean
        +add(E) boolean
        +remove(Object) boolean
        +clear() void
        +iterator() Iterator~E~
        +descendingIterator() Iterator~E~
        +descendingSet() NavigableSet~E~
        +lower(E) E
        +floor(E) E
        +ceiling(E) E
        +higher(E) E
        +pollFirst() E
        +pollLast() E
    }
    %% ========================================
    %% QUEUE IMPLEMENTATIONS
    %% ========================================
    class PriorityQueue {
        -Object[] queue
        -int size
        -Comparator~E~ comparator
        +PriorityQueue()
        +PriorityQueue(int)
        +PriorityQueue(Comparator)
        +PriorityQueue(int, Comparator)
        +PriorityQueue(Collection)
        +PriorityQueue(PriorityQueue)
        +PriorityQueue(SortedSet)
        +add(E) boolean
        +offer(E) boolean
        +peek() E
        +poll() E
        +remove(Object) boolean
        +contains(Object) boolean
        +toArray() Object[]
        +iterator() Iterator~E~
        +size() int
        +clear() void
        +comparator() Comparator~E~
    }
    class ArrayDeque {
        -Object[] elements
        -int head
        -int tail
        +ArrayDeque()
        +ArrayDeque(int)
        +ArrayDeque(Collection)
        +addFirst(E) void
        +addLast(E) void
        +offerFirst(E) boolean
        +offerLast(E) boolean
        +removeFirst() E
        +removeLast() E
        +pollFirst() E
        +pollLast() E
        +getFirst() E
        +getLast() E
        +peekFirst() E
        +peekLast() E
        +removeFirstOccurrence(Object) boolean
        +removeLastOccurrence(Object) boolean
        +add(E) boolean
        +offer(E) boolean
        +remove() E
        +poll() E
        +element() E
        +peek() E
        +push(E) void
        +pop() E
        +size() int
        +isEmpty() boolean
        +iterator() Iterator~E~
        +descendingIterator() Iterator~E~
        +contains(Object) boolean
        +remove(Object) boolean
        +clear() void
        +toArray() Object[]
        +clone() ArrayDeque~E~
    }
    class ArrayBlockingQueue {
        -Object[] items
        -int takeIndex
        -int putIndex
        -int count
        -ReentrantLock lock
        +ArrayBlockingQueue(int)
        +ArrayBlockingQueue(int, boolean)
        +ArrayBlockingQueue(int, boolean, Collection)
        +add(E) boolean
        +offer(E) boolean
        +put(E) void
        +offer(E, long, TimeUnit) boolean
        +poll() E
        +take() E
        +poll(long, TimeUnit) E
        +peek() E
        +size() int
        +remainingCapacity() int
        +remove(Object) boolean
        +contains(Object) boolean
        +clear() void
        +drainTo(Collection) int
        +drainTo(Collection, int) int
        +iterator() Iterator~E~
        +toArray() Object[]
    }
    class LinkedBlockingQueue {
        -Node~E~ head
        -Node~E~ last
        -AtomicInteger count
        -int capacity
        -ReentrantLock takeLock
        -ReentrantLock putLock
        +LinkedBlockingQueue()
        +LinkedBlockingQueue(int)
        +LinkedBlockingQueue(Collection)
        +size() int
        +remainingCapacity() int
        +put(E) void
        +offer(E, long, TimeUnit) boolean
        +offer(E) boolean
        +take() E
        +poll(long, TimeUnit) E
        +poll() E
        +peek() E
        +remove(Object) boolean
        +contains(Object) boolean
        +clear() void
        +drainTo(Collection) int
        +drainTo(Collection, int) int
        +iterator() Iterator~E~
        +toArray() Object[]
    }
    class LinkedBlockingDeque {
        -Node~E~ first
        -Node~E~ last
        -AtomicInteger count
        -int capacity
        -ReentrantLock lock
        +LinkedBlockingDeque()
        +LinkedBlockingDeque(int)
        +LinkedBlockingDeque(Collection)
        +addFirst(E) void
        +addLast(E) void
        +offerFirst(E) boolean
        +offerLast(E) boolean
        +putFirst(E) void
        +putLast(E) void
        +offerFirst(E, long, TimeUnit) boolean
        +offerLast(E, long, TimeUnit) boolean
        +removeFirst() E
        +removeLast() E
        +pollFirst() E
        +pollLast() E
        +takeFirst() E
        +takeLast() E
        +pollFirst(long, TimeUnit) E
        +pollLast(long, TimeUnit) E
        +getFirst() E
        +getLast() E
        +peekFirst() E
        +peekLast() E
        +removeFirstOccurrence(Object) boolean
        +removeLastOccurrence(Object) boolean
        +add(E) boolean
        +offer(E) boolean
        +put(E) void
        +offer(E, long, TimeUnit) boolean
        +remove() E
        +poll() E
        +take() E
        +poll(long, TimeUnit) E
        +element() E
        +peek() E
        +remainingCapacity() int
        +drainTo(Collection) int
        +drainTo(Collection, int) int
        +push(E) void
        +pop() E
        +remove(Object) boolean
        +size() int
        +contains(Object) boolean
        +iterator() Iterator~E~
        +descendingIterator() Iterator~E~
    }
    class PriorityBlockingQueue {
        -Object[] queue
        -int size
        -Comparator~E~ comparator
        -ReentrantLock lock
        +PriorityBlockingQueue()
        +PriorityBlockingQueue(int)
        +PriorityBlockingQueue(int, Comparator)
        +PriorityBlockingQueue(Collection)
        +add(E) boolean
        +offer(E) boolean
        +put(E) void
        +offer(E, long, TimeUnit) boolean
        +poll() E
        +take() E
        +poll(long, TimeUnit) E
        +peek() E
        +comparator() Comparator~E~
        +size() int
        +remainingCapacity() int
        +remove(Object) boolean
        +contains(Object) boolean
        +clear() void
        +drainTo(Collection) int
        +drainTo(Collection, int) int
        +iterator() Iterator~E~
        +toArray() Object[]
    }
    class DelayQueue {
        -PriorityQueue~E~ q
        -ReentrantLock lock
        +DelayQueue()
        +DelayQueue(Collection)
        +add(E) boolean
        +offer(E) boolean
        +put(E) void
        +offer(E, long, TimeUnit) boolean
        +poll() E
        +take() E
        +poll(long, TimeUnit) E
        +peek() E
        +size() int
        +drainTo(Collection) int
        +drainTo(Collection, int) int
        +clear() void
        +remainingCapacity() int
        +toArray() Object[]
        +remove(Object) boolean
        +iterator() Iterator~E~
    }
    class SynchronousQueue {
        +SynchronousQueue()
        +SynchronousQueue(boolean)
        +put(E) void
        +offer(E, long, TimeUnit) boolean
        +offer(E) boolean
        +take() E
        +poll(long, TimeUnit) E
        +poll() E
        +isEmpty() boolean
        +size() int
        +remainingCapacity() int
        +clear() void
        +contains(Object) boolean
        +remove(Object) boolean
        +containsAll(Collection) boolean
        +removeAll(Collection) boolean
        +retainAll(Collection) boolean
        +peek() E
        +iterator() Iterator~E~
        +toArray() Object[]
        +drainTo(Collection) int
        +drainTo(Collection, int) int
    }
    class LinkedTransferQueue {
        +LinkedTransferQueue()
        +LinkedTransferQueue(Collection)
        +tryTransfer(E) boolean
        +transfer(E) void
        +tryTransfer(E, long, TimeUnit) boolean
        +hasWaitingConsumer() boolean
        +getWaitingConsumerCount() int
        +size() int
        +isEmpty() boolean
        +put(E) void
        +offer(E, long, TimeUnit) boolean
        +offer(E) boolean
        +add(E) boolean
        +take() E
        +poll(long, TimeUnit) E
        +poll() E
        +drainTo(Collection) int
        +drainTo(Collection, int) int
        +iterator() Iterator~E~
        +peek() E
        +contains(Object) boolean
        +remove(Object) boolean
    }
    class ConcurrentLinkedQueue {
        -Node~E~ head
        -Node~E~ tail
        +ConcurrentLinkedQueue()
        +ConcurrentLinkedQueue(Collection)
        +add(E) boolean
        +offer(E) boolean
        +poll() E
        +peek() E
        +isEmpty() boolean
        +size() int
        +contains(Object) boolean
        +remove(Object) boolean
        +addAll(Collection) boolean
        +toArray() Object[]
        +iterator() Iterator~E~
    }
    class ConcurrentLinkedDeque {
        -Node~E~ head
        -Node~E~ tail
        +ConcurrentLinkedDeque()
        +ConcurrentLinkedDeque(Collection)
        +addFirst(E) void
        +addLast(E) void
        +offerFirst(E) boolean
        +offerLast(E) boolean
        +peekFirst() E
        +peekLast() E
        +pollFirst() E
        +pollLast() E
        +removeFirst() E
        +removeLast() E
        +getFirst() E
        +getLast() E
        +removeFirstOccurrence(Object) boolean
        +removeLastOccurrence(Object) boolean
        +add(E) boolean
        +offer(E) boolean
        +remove() E
        +poll() E
        +element() E
        +peek() E
        +push(E) void
        +pop() E
        +remove(Object) boolean
        +contains(Object) boolean
        +isEmpty() boolean
        +size() int
        +iterator() Iterator~E~
        +descendingIterator() Iterator~E~
    }
    %% ========================================
    %% RELATIONSHIPS - HIERARCHY
    %% ========================================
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
## Map Interface Hierarchy
```mermaid
classDiagram
    %% ========================================
    %% MAP INTERFACES
    %% ========================================
    class Map {
        <<interface>>
        +put(K, V) V
        +putAll(Map) void
        +get(Object) V
        +getOrDefault(Object, V) V
        +remove(Object) V
        +remove(Object, Object) boolean
        +containsKey(Object) boolean
        +containsValue(Object) boolean
        +size() int
        +isEmpty() boolean
        +clear() void
        +keySet() Set~K~
        +values() Collection~V~
        +entrySet() Set~Entry~K,V~~
        +putIfAbsent(K, V) V
        +replace(K, V) V
        +replace(K, V, V) boolean
        +computeIfAbsent(K, Function) V
        +computeIfPresent(K, BiFunction) V
        +compute(K, BiFunction) V
        +merge(K, V, BiFunction) V
        +forEach(BiConsumer) void
        +replaceAll(BiFunction) void
    }
    class SortedMap {
        <<interface>>
        +comparator() Comparator~K~
        +subMap(K, K) SortedMap~K,V~
        +headMap(K) SortedMap~K,V~
        +tailMap(K) SortedMap~K,V~
        +firstKey() K
        +lastKey() K
    }
    class NavigableMap {
        <<interface>>
        +lowerEntry(K) Entry~K,V~
        +lowerKey(K) K
        +floorEntry(K) Entry~K,V~
        +floorKey(K) K
        +ceilingEntry(K) Entry~K,V~
        +ceilingKey(K) K
        +higherEntry(K) Entry~K,V~
        +higherKey(K) K
        +firstEntry() Entry~K,V~
        +lastEntry() Entry~K,V~
        +pollFirstEntry() Entry~K,V~
        +pollLastEntry() Entry~K,V~
        +descendingMap() NavigableMap~K,V~
        +navigableKeySet() NavigableSet~K~
        +descendingKeySet() NavigableSet~K~
        +subMap(K, boolean, K, boolean) NavigableMap~K,V~
        +headMap(K, boolean) NavigableMap~K,V~
        +tailMap(K, boolean) NavigableMap~K,V~
    }
    class ConcurrentMap {
        <<interface>>
        +putIfAbsent(K, V) V
        +remove(Object, Object) boolean
        +replace(K, V, V) boolean
        +replace(K, V) V
    }
    class ConcurrentNavigableMap {
        <<interface>>
        +subMap(K, boolean, K, boolean) ConcurrentNavigableMap~K,V~
        +headMap(K, boolean) ConcurrentNavigableMap~K,V~
        +tailMap(K, boolean) ConcurrentNavigableMap~K,V~
        +descendingMap() ConcurrentNavigableMap~K,V~
        +navigableKeySet() NavigableSet~K~
        +keySet() NavigableSet~K~
        +descendingKeySet() NavigableSet~K~
    }
    class Entry {
        <<interface>>
        +getKey() K
        +getValue() V
        +setValue(V) V
        +equals(Object) boolean
        +hashCode() int
        +comparingByKey() Comparator
        +comparingByValue() Comparator
        +comparingByKey(Comparator) Comparator
        +comparingByValue(Comparator) Comparator
    }
    %% ========================================
    %% MAP IMPLEMENTATIONS
    %% ========================================
    class HashMap {
        -Node~K,V~[] table
        -int size
        -int threshold
        -float loadFactor
        +HashMap()
        +HashMap(int)
        +HashMap(int, float)
        +HashMap(Map)
        +size() int
        +isEmpty() boolean
        +get(Object) V
        +containsKey(Object) boolean
        +put(K, V) V
        +putAll(Map) void
        +remove(Object) V
        +clear() void
        +containsValue(Object) boolean
        +keySet() Set~K~
        +values() Collection~V~
        +entrySet() Set~Entry~K,V~~
        +getOrDefault(Object, V) V
        +putIfAbsent(K, V) V
        +remove(Object, Object) boolean
        +replace(K, V, V) boolean
        +replace(K, V) V
        +computeIfAbsent(K, Function) V
        +computeIfPresent(K, BiFunction) V
        +compute(K, BiFunction) V
        +merge(K, V, BiFunction) V
        +forEach(BiConsumer) void
        +replaceAll(BiFunction) void
        +clone() Object
    }
    class LinkedHashMap {
        -Entry~K,V~ head
        -Entry~K,V~ tail
        -boolean accessOrder
        +LinkedHashMap()
        +LinkedHashMap(int)
        +LinkedHashMap(int, float)
        +LinkedHashMap(int, float, boolean)
        +LinkedHashMap(Map)
        +containsValue(Object) boolean
        +get(Object) V
        +getOrDefault(Object, V) V
        +clear() void
        #removeEldestEntry(Entry) boolean
    }
    class TreeMap {
        -Entry~K,V~ root
        -Comparator~K~ comparator
        -int size
        +TreeMap()
        +TreeMap(Comparator)
        +TreeMap(Map)
        +TreeMap(SortedMap)
        +size() int
        +containsKey(Object) boolean
        +containsValue(Object) boolean
        +get(Object) V
        +comparator() Comparator~K~
        +firstKey() K
        +lastKey() K
        +putAll(Map) void
        +put(K, V) V
        +remove(Object) V
        +clear() void
        +clone() Object
        +firstEntry() Entry~K,V~
        +lastEntry() Entry~K,V~
        +pollFirstEntry() Entry~K,V~
        +pollLastEntry() Entry~K,V~
        +lowerEntry(K) Entry~K,V~
        +lowerKey(K) K
        +floorEntry(K) Entry~K,V~
        +floorKey(K) K
        +ceilingEntry(K) Entry~K,V~
        +ceilingKey(K) K
        +higherEntry(K) Entry~K,V~
        +higherKey(K) K
        +keySet() Set~K~
        +navigableKeySet() NavigableSet~K~
        +descendingKeySet() NavigableSet~K~
        +values() Collection~V~
        +entrySet() Set~Entry~K,V~~
        +descendingMap() NavigableMap~K,V~
        +subMap(K, boolean, K, boolean) NavigableMap~K,V~
        +headMap(K, boolean) NavigableMap~K,V~
        +tailMap(K, boolean) NavigableMap~K,V~
        +subMap(K, K) SortedMap~K,V~
        +headMap(K) SortedMap~K,V~
        +tailMap(K) SortedMap~K,V~
    }
    class Hashtable {
        -Entry~K,V~[] table
        -int count
        -int threshold
        -float loadFactor
        +Hashtable()
        +Hashtable(int)
        +Hashtable(int, float)
        +Hashtable(Map)
        +size() int
        +isEmpty() boolean
        +keys() Enumeration~K~
        +elements() Enumeration~V~
        +contains(Object) boolean
        +containsValue(Object) boolean
        +containsKey(Object) boolean
        +get(Object) V
        +put(K, V) V
        +remove(Object) V
        +putAll(Map) void
        +clear() void
        +clone() Object
        +toString() String
        +keySet() Set~K~
        +entrySet() Set~Entry~K,V~~
        +values() Collection~V~
        +equals(Object) boolean
        +hashCode() int
        +getOrDefault(Object, V) V
        +forEach(BiConsumer) void
        +replaceAll(BiFunction) void
        +putIfAbsent(K, V) V
        +remove(Object, Object) boolean
        +replace(K, V, V) boolean
        +replace(K, V) V
        +computeIfAbsent(K, Function) V
        +computeIfPresent(K, BiFunction) V
        +compute(K, BiFunction) V
        +merge(K, V, BiFunction) V
    }
    class WeakHashMap {
        -Entry~K,V~[] table
        -int size
        -int threshold
        -float loadFactor
        -ReferenceQueue~Object~ queue
        +WeakHashMap()
        +WeakHashMap(int)
        +WeakHashMap(int, float)
        +WeakHashMap(Map)
        +size() int
        +isEmpty() boolean
        +get(Object) V
        +containsKey(Object) boolean
        +put(K, V) V
        +putAll(Map) void
        +remove(Object) V
        +clear() void
        +containsValue(Object) boolean
        +keySet() Set~K~
        +values() Collection~V~
        +entrySet() Set~Entry~K,V~~
    }
    class IdentityHashMap {
        -Object[] table
        -int size
        +IdentityHashMap()
        +IdentityHashMap(int)
        +IdentityHashMap(Map)
        +size() int
        +isEmpty() boolean
        +get(Object) V
        +containsKey(Object) boolean
        +containsValue(Object) boolean
        +put(K, V) V
        +putAll(Map) void
        +remove(Object) V
        +clear() void
        +equals(Object) boolean
        +hashCode() int
        +clone() Object
        +keySet() Set~K~
        +values() Collection~V~
        +entrySet() Set~Entry~K,V~~
    }
    class EnumMap {
        -Class~K~ keyType
        -Object[] vals
        -int size
        +EnumMap(Class)
        +EnumMap(EnumMap)
        +EnumMap(Map)
        +size() int
        +containsValue(Object) boolean
        +containsKey(Object) boolean
        +get(Object) V
        +put(K, V) V
        +remove(Object) V
        +putAll(Map) void
        +clear() void
        +keySet() Set~K~
        +values() Collection~V~
        +entrySet() Set~Entry~K,V~~
        +equals(Object) boolean
        +hashCode() int
        +clone() EnumMap~K,V~
    }
    class ConcurrentHashMap {
        -Node~K,V~[] table
        -int sizeCtl
        +ConcurrentHashMap()
        +ConcurrentHashMap(int)
        +ConcurrentHashMap(Map)
        +ConcurrentHashMap(int, float)
        +ConcurrentHashMap(int, float, int)
        +size() int
        +isEmpty() boolean
        +get(Object) V
        +containsKey(Object) boolean
        +containsValue(Object) boolean
        +put(K, V) V
        +putAll(Map) void
        +remove(Object) V
        +remove(Object, Object) boolean
        +replace(K, V, V) boolean
        +replace(K, V) V
        +clear() void
        +keySet() KeySetView~K,V~
        +keySet(V) KeySetView~K,V~
        +values() Collection~V~
        +entrySet() Set~Entry~K,V~~
        +keys() Enumeration~K~
        +elements() Enumeration~V~
        +mappingCount() long
        +newKeySet() KeySetView~K,Boolean~
        +newKeySet(int) KeySetView~K,Boolean~
        +putIfAbsent(K, V) V
        +compute(K, BiFunction) V
        +computeIfAbsent(K, Function) V
        +computeIfPresent(K, BiFunction) V
        +merge(K, V, BiFunction) V
        +forEach(long, BiConsumer) void
        +search(long, BiFunction) U
        +reduce(long, BiFunction, BiFunction) V
        +reduceToDouble(long, ToDoubleBiFunction, DoubleBinaryOperator) double
    }
    class ConcurrentSkipListMap {
        -HeadIndex~K,V~ head
        -Comparator~K~ comparator
        +ConcurrentSkipListMap()
        +ConcurrentSkipListMap(Comparator)
        +ConcurrentSkipListMap(Map)
        +ConcurrentSkipListMap(SortedMap)
        +clone() ConcurrentSkipListMap~K,V~
        +containsKey(Object) boolean
        +get(Object) V
        +getOrDefault(Object, V) V
        +put(K, V) V
        +remove(Object) V
        +containsValue(Object) boolean
        +size() int
        +isEmpty() boolean
        +clear() void
        +computeIfAbsent(K, Function) V
        +computeIfPresent(K, BiFunction) V
        +compute(K, BiFunction) V
        +merge(K, V, BiFunction) V
        +keySet() NavigableSet~K~
        +navigableKeySet() NavigableSet~K~
        +values() Collection~V~
        +entrySet() Set~Entry~K,V~~
        +descendingMap() ConcurrentNavigableMap~K,V~
        +descendingKeySet() NavigableSet~K~
        +comparator() Comparator~K~
        +firstKey() K
        +lastKey() K
        +subMap(K,boolean,K,boolean) ConcurrentNavigableMap~K,V~
        +headMap(K,boolean) ConcurrentNavigableMap~K,V~
        +tailMap(K,boolean) ConcurrentNavigableMap~K,V~
        +subMap(K, K) ConcurrentNavigableMap~K,V~
        +headMap(K) ConcurrentNavigableMap~K,V~
        +tailMap(K) ConcurrentNavigableMap~K,V~
        +lowerEntry(K) Entry~K,V~
        +lowerKey(K) K
        +floorEntry(K) Entry~K,V~
        +floorKey(K) K
        +ceilingEntry(K) Entry~K,V~
        +ceilingKey(K) K
        +higherEntry(K) Entry~K,V~
        +higherKey(K) K
        +firstEntry() Entry~K,V~
        +lastEntry() Entry~K,V~
        +pollFirstEntry() Entry~K,V~
        +pollLastEntry() Entry~K,V~
    }
    %% ========================================
    %% MAP RELATIONSHIPS
    %% ========================================
    Map <|-- SortedMap
    SortedMap <|-- NavigableMap
    Map <|-- ConcurrentMap
    ConcurrentMap <|-- ConcurrentNavigableMap
    NavigableMap <|-- ConcurrentNavigableMap
    Map <|.. HashMap
    HashMap <|-- LinkedHashMap
    NavigableMap <|.. TreeMap
    Map <|.. Hashtable
    Map <|.. WeakHashMap
    Map <|.. IdentityHashMap
    Map <|.. EnumMap
    ConcurrentMap <|.. ConcurrentHashMap
    ConcurrentNavigableMap <|.. ConcurrentSkipListMap
    Map *-- Entry
```
## Iterator Hierarchy
```mermaid
classDiagram
    %% ========================================
    %% ITERATOR INTERFACES
    %% ========================================
    class Iterator {
        <<interface>>
        +hasNext() boolean
        +next() E
        +remove() void
        +forEachRemaining(Consumer) void
    }
    class ListIterator {
        <<interface>>
        +hasNext() boolean
        +next() E
        +hasPrevious() boolean
        +previous() E
        +nextIndex() int
        +previousIndex() int
        +remove() void
        +set(E) void
        +add(E) void
    }
    class Spliterator {
        <<interface>>
        +tryAdvance(Consumer) boolean
        +forEachRemaining(Consumer) void
        +trySplit() Spliterator~T~
        +estimateSize() long
        +getExactSizeIfKnown() long
        +characteristics() int
        +hasCharacteristics(int) boolean
        +getComparator() Comparator~T~
    }
    class Enumeration {
        <<interface>>
        +hasMoreElements() boolean
        +nextElement() E
        +asIterator() Iterator~E~
    }
    %% ========================================
    %% ITERATOR RELATIONSHIPS
    %% ========================================
    Iterator <|-- ListIterator
```
## Utility Classes
```mermaid
classDiagram
    %% ========================================
    %% UTILITY CLASSES
    %% ========================================
    class Collections {
        <<utility>>
        +sort(List) void
        +sort(List, Comparator) void
        +binarySearch(List, T) int
        +binarySearch(List, T, Comparator) int
        +reverse(List) void
        +shuffle(List) void
        +shuffle(List, Random) void
        +swap(List, int, int) void
        +fill(List, T) void
        +copy(List, List) void
        +min(Collection) T
        +min(Collection, Comparator) T
        +max(Collection) T
        +max(Collection, Comparator) T
        +rotate(List, int) void
        +replaceAll(List, T, T) boolean
        +indexOfSubList(List, List) int
        +lastIndexOfSubList(List, List) int
        +unmodifiableCollection(Collection) Collection~T~
        +unmodifiableSet(Set) Set~T~
        +unmodifiableSortedSet(SortedSet) SortedSet~T~
        +unmodifiableNavigableSet(NavigableSet) NavigableSet~T~
        +unmodifiableList(List) List~T~
        +unmodifiableMap(Map) Map~K,V~
        +unmodifiableSortedMap(SortedMap) SortedMap~K,V~
        +unmodifiableNavigableMap(NavigableMap) NavigableMap~K,V~
        +synchronizedCollection(Collection) Collection~T~
        +synchronizedSet(Set) Set~T~
        +synchronizedSortedSet(SortedSet) SortedSet~T~
        +synchronizedNavigableSet(NavigableSet) NavigableSet~T~
        +synchronizedList(List) List~T~
        +synchronizedMap(Map) Map~K,V~
        +synchronizedSortedMap(SortedMap) SortedMap~K,V~
        +synchronizedNavigableMap(NavigableMap) NavigableMap~K,V~
        +checkedCollection(Collection, Class) Collection~E~
        +checkedQueue(Queue, Class) Queue~E~
        +checkedSet(Set, Class) Set~E~
        +checkedSortedSet(SortedSet, Class) SortedSet~E~
        +checkedNavigableSet(NavigableSet, Class) NavigableSet~E~
        +checkedList(List, Class) List~E~
        +checkedMap(Map, Class, Class) Map~K,V~
        +checkedSortedMap(SortedMap, Class, Class) SortedMap~K,V~
        +checkedNavigableMap(NavigableMap, Class, Class) NavigableMap~K,V~
        +emptyIterator() Iterator~T~
        +emptyListIterator() ListIterator~T~
        +emptyEnumeration() Enumeration~T~
        +emptySet() Set~T~
        +emptySortedSet() SortedSet~E~
        +emptyNavigableSet() NavigableSet~E~
        +emptyList() List~T~
        +emptyMap() Map~K,V~
        +emptySortedMap() SortedMap~K,V~
        +emptyNavigableMap() NavigableMap~K,V~
        +singleton(T) Set~T~
        +singletonList(T) List~T~
        +singletonMap(K, V) Map~K,V~
        +nCopies(int, T) List~T~
        +reverseOrder() Comparator~T~
        +reverseOrder(Comparator) Comparator~T~
        +enumeration(Collection) Enumeration~T~
        +list(Enumeration) ArrayList~T~
        +frequency(Collection, Object) int
        +disjoint(Collection, Collection) boolean
        +addAll(Collection, T...) boolean
        +newSetFromMap(Map) Set~E~
        +asLifoQueue(Deque) Queue~T~
    }
    class Arrays {
        <<utility>>
        +sort(int[]) void
        +sort(int[], int, int) void
        +sort(long[]) void
        +sort(short[]) void
        +sort(char[]) void
        +sort(byte[]) void
        +sort(float[]) void
        +sort(double[]) void
        +sort(Object[]) void
        +sort(T[], Comparator) void
        +sort(Object[], int, int) void
        +sort(T[], int, int, Comparator) void
        +parallelSort(int[]) void
        +parallelSort(long[]) void
        +parallelSort(short[]) void
        +parallelSort(char[]) void
        +parallelSort(byte[]) void
        +parallelSort(float[]) void
        +parallelSort(double[]) void
        +parallelSort(T[]) void
        +parallelSort(T[], Comparator) void
        +binarySearch(int[], int) int
        +binarySearch(int[], int, int, int) int
        +binarySearch(long[], long) int
        +binarySearch(Object[], Object) int
        +binarySearch(T[], T, Comparator) int
        +equals(int[], int[]) boolean
        +equals(Object[], Object[]) boolean
        +fill(int[], int) void
        +fill(int[], int, int, int) void
        +fill(Object[], Object) void
        +fill(Object[], int, int, Object) void
        +copyOf(T[], int) T[]
        +copyOf(int[], int) int[]
        +copyOfRange(T[], int, int) T[]
        +copyOfRange(int[], int, int) int[]
        +asList(T...) List~T~
        +hashCode(int[]) int
        +hashCode(Object[]) int
        +deepHashCode(Object[]) int
        +toString(int[]) String
        +toString(Object[]) String
        +deepToString(Object[]) String
        +setAll(T[], IntFunction) void
        +parallelSetAll(T[], IntFunction) void
        +setAll(int[], IntUnaryOperator) void
        +parallelPrefix(T[], BinaryOperator) void
        +parallelPrefix(int[], IntBinaryOperator) void
        +stream(T[]) Stream~T~
        +stream(int[]) IntStream
        +spliterator(T[]) Spliterator~T~
        +compare(int[], int[]) int
        +compareUnsigned(int[], int[]) int
        +mismatch(int[], int[]) int
    }
```