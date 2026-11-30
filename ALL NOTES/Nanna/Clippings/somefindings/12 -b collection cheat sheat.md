---
notion_page_id: 3f5db6aa-17a8-8122-8bb6-d51003e8c436
---
# Java Collections Framework - Interview Cheat Sheet

## Time Complexity Comparison Table

### List Implementations

|Operation|ArrayList|LinkedList|Vector|CopyOnWriteArrayList|
|---|---|---|---|---|
|**get(index)**|O(1)|O(n)|O(1)|O(1)|
|**add(element)**|O(1)*|O(1)|O(1)*|O(n)|
|**add(index, element)**|O(n)|O(n)|O(n)|O(n)|
|**remove(index)**|O(n)|O(n)|O(n)|O(n)|
|**remove(element)**|O(n)|O(n)|O(n)|O(n)|
|**contains(element)**|O(n)|O(n)|O(n)|O(n)|
|**Iterator.remove()**|O(n)|O(1)|O(n)|N/A|
|**Memory**|Low|High|Low|High|
|**Thread-Safe**|❌|❌|✅|✅|

*Amortized O(1) - occasionally O(n) when resizing

### Set Implementations

|Operation|HashSet|LinkedHashSet|TreeSet|EnumSet|ConcurrentSkipListSet|
|---|---|---|---|---|---|
|**add(element)**|O(1)|O(1)|O(log n)|O(1)|O(log n)|
|**remove(element)**|O(1)|O(1)|O(log n)|O(1)|O(log n)|
|**contains(element)**|O(1)|O(1)|O(log n)|O(1)|O(log n)|
|**Ordering**|None|Insertion|Sorted|Natural|Sorted|
|**Null allowed**|✅|✅|❌|❌|❌|
|**Thread-Safe**|❌|❌|❌|❌|✅|

### Map Implementations

|Operation|HashMap|LinkedHashMap|TreeMap|Hashtable|ConcurrentHashMap|
|---|---|---|---|---|---|
|**get(key)**|O(1)|O(1)|O(log n)|O(1)|O(1)|
|**put(key, value)**|O(1)|O(1)|O(log n)|O(1)|O(1)|
|**remove(key)**|O(1)|O(1)|O(log n)|O(1)|O(1)|
|**containsKey(key)**|O(1)|O(1)|O(log n)|O(1)|O(1)|
|**Ordering**|None|Insertion/Access|Sorted|None|None|
|**Null key**|✅|✅|❌|❌|❌|
|**Null value**|✅|✅|✅|❌|❌|
|**Thread-Safe**|❌|❌|❌|✅|✅|

### Queue Implementations

|Operation|PriorityQueue|ArrayDeque|LinkedList|ArrayBlockingQueue|LinkedBlockingQueue|
|---|---|---|---|---|---|
|**offer(element)**|O(log n)|O(1)*|O(1)|O(1)|O(1)|
|**poll()**|O(log n)|O(1)|O(1)|O(1)|O(1)|
|**peek()**|O(1)|O(1)|O(1)|O(1)|O(1)|
|**size()**|O(1)|O(1)|O(1)|O(1)|O(1)|
|**Ordering**|Priority|None|FIFO|FIFO|FIFO|
|**Thread-Safe**|❌|❌|❌|✅|✅|
|**Blocking**|❌|❌|❌|✅|✅|

*Amortized

## Common Interview Questions & Answers

### 1. ArrayList vs LinkedList - When to use which?

**ArrayList:**

- ✅ Fast random access (get/set) - O(1)
- ✅ Less memory overhead
- ✅ Better cache locality
- ❌ Slow insertion/deletion in middle - O(n)
- **Use when:** Lots of random access, few insertions/deletions

**LinkedList:**

- ✅ Fast insertion/deletion at ends - O(1)
- ✅ Fast insertion/deletion with iterator - O(1)
- ❌ Slow random access - O(n)
- ❌ More memory (node overhead)
- **Use when:** Frequent insertions/deletions, implementing Queue/Deque

### 2. HashMap vs TreeMap vs LinkedHashMap

**HashMap:**

- Performance: O(1) for get/put
- Order: No ordering
- Use: General purpose, fastest

**TreeMap:**

- Performance: O(log n) for get/put
- Order: Sorted by keys
- Use: Need sorted keys, range queries

**LinkedHashMap:**

- Performance: O(1) for get/put
- Order: Insertion order (or access order)
- Use: Need predictable iteration order, LRU cache

### 3. HashSet vs TreeSet

**HashSet:**

- O(1) operations
- No ordering
- Faster
- Allows one null

**TreeSet:**

- O(log n) operations
- Sorted order
- NavigableSet operations (floor, ceiling, etc.)
- No null allowed

### 4. ArrayList vs Vector

**ArrayList:**

- Not synchronized
- Grows by 50% when full
- Faster
- Modern choice

**Vector:**

- Synchronized (thread-safe)
- Grows by 100% when full
- Slower
- Legacy class

**Use Collections.synchronizedList(new ArrayList<>()) instead of Vector**

### 5. Hashtable vs HashMap vs ConcurrentHashMap

**Hashtable:**

- Synchronized (entire table)
- No null keys/values
- Legacy - don't use

**HashMap:**

- Not synchronized
- One null key, multiple null values
- Fast

**ConcurrentHashMap:**

- Thread-safe (lock striping)
- No null keys/values
- Better than synchronized HashMap
- Use for concurrent access

### 6. fail-fast vs fail-safe Iterators

**Fail-Fast (ConcurrentModificationException):**

- ArrayList, HashMap, HashSet
- Throws exception if modified during iteration
- Doesn't create copy

```java
List<String> list = new ArrayList<>();
list.add("A");
for (String s : list) {
    list.add("B"); // ConcurrentModificationException!
}
```

**Fail-Safe (no exception):**

- CopyOnWriteArrayList, ConcurrentHashMap
- Works on copy of collection
- Doesn't throw exception

```java
List<String> list = new CopyOnWriteArrayList<>();
list.add("A");
for (String s : list) {
    list.add("B"); // OK! (but won't see "B" in this iteration)
}
```

### 7. When to use which Queue?

|Queue Type|Use Case|
|---|---|
|**PriorityQueue**|Elements need to be processed by priority|
|**ArrayDeque**|Stack or queue, non-blocking, single-threaded|
|**LinkedList**|Queue/Deque, non-blocking|
|**ArrayBlockingQueue**|Fixed-size blocking queue, producer-consumer|
|**LinkedBlockingQueue**|Unbounded blocking queue, producer-consumer|
|**PriorityBlockingQueue**|Blocking queue with priority|
|**SynchronousQueue**|Direct handoff between threads|
|**DelayQueue**|Elements become available after delay|

### 8. Comparable vs Comparator

**Comparable:**

```java
class Person implements Comparable<Person> {
    String name;
    int age;
    
    public int compareTo(Person other) {
        return this.age - other.age; // Natural ordering by age
    }
}
```

- Implemented by the class itself
- Single sorting sequence
- `compareTo()` method

**Comparator:**

```java
Comparator<Person> byName = (p1, p2) -> p1.name.compareTo(p2.name);
Comparator<Person> byAge = (p1, p2) -> p1.age - p2.age;
```

- Separate class/lambda
- Multiple sorting sequences
- `compare()` method
- More flexible

### 9. How does HashMap work internally?

**Structure:**

- Array of Node<K,V> (buckets)
- Each Node contains: hash, key, value, next

**Process:**

1. Hash the key: `hash = key.hashCode()`
2. Calculate index: `index = hash & (n-1)` where n = array length
3. Store at index or handle collision

**Collision Handling:**

- JDK 7: Linked list
- JDK 8+: Linked list → converts to TreeNode when 8+ elements (O(log n))

**Load Factor:**

- Default: 0.75
- When size > capacity × loadFactor → resize (double capacity)
- Rehashing all elements

**Why equals() and hashCode() must be consistent:**

```java
if (obj1.equals(obj2)) {
    // Then obj1.hashCode() == obj2.hashCode() MUST be true
}
```

### 10. Differences between Collection and Collections

**Collection:**

- Interface
- Root interface of Collections Framework
- Methods: add(), remove(), size(), etc.

**Collections:**

- Utility class
- Static methods to operate on collections
- Methods: sort(), reverse(), synchronizedList(), etc.

## Important Methods to Remember

### Collection Interface

```java
boolean add(E e)
boolean remove(Object o)
boolean contains(Object o)
int size()
boolean isEmpty()
void clear()
Iterator<E> iterator()
Object[] toArray()
Stream<E> stream()
```

### List Interface (extends Collection)

```java
E get(int index)
E set(int index, E element)
void add(int index, E element)
E remove(int index)
int indexOf(Object o)
List<E> subList(int from, int to)
ListIterator<E> listIterator()
void sort(Comparator<? super E> c)
```

### Set Interface (extends Collection)

```java
// Same as Collection
// Key: No duplicate elements
```

### Map Interface

```java
V put(K key, V value)
V get(Object key)
V remove(Object key)
boolean containsKey(Object key)
boolean containsValue(Object value)
Set<K> keySet()
Collection<V> values()
Set<Map.Entry<K, V>> entrySet()
V getOrDefault(Object key, V defaultValue)
V putIfAbsent(K key, V value)
V computeIfAbsent(K key, Function<K, V> mappingFunction)
void forEach(BiConsumer<K, V> action)
```

### Queue Interface (extends Collection)

```java
boolean offer(E e)      // Add (returns false if full)
E poll()                // Remove and return head (null if empty)
E peek()                // Return head without removing (null if empty)
boolean add(E e)        // Add (throws exception if full)
E remove()              // Remove and return head (throws exception if empty)
E element()             // Return head without removing (throws exception if empty)
```

### Deque Interface (extends Queue)

```java
void addFirst(E e)
void addLast(E e)
E removeFirst()
E removeLast()
E getFirst()
E getLast()
boolean offerFirst(E e)
boolean offerLast(E e)
E pollFirst()
E pollLast()
E peekFirst()
E peekLast()
void push(E e)          // Stack operation
E pop()                 // Stack operation
```

## Collections Utility Methods

### Sorting

```java
Collections.sort(list)
Collections.sort(list, comparator)
Collections.reverse(list)
```

### Searching

```java
Collections.binarySearch(list, key)
Collections.binarySearch(list, key, comparator)
Collections.min(collection)
Collections.max(collection)
```

### Synchronization

```java
Collections.synchronizedList(list)
Collections.synchronizedSet(set)
Collections.synchronizedMap(map)
```

### Unmodifiable

```java
Collections.unmodifiableList(list)
Collections.unmodifiableSet(set)
Collections.unmodifiableMap(map)
```

### Others

```java
Collections.shuffle(list)
Collections.rotate(list, distance)
Collections.swap(list, i, j)
Collections.fill(list, obj)
Collections.copy(dest, src)
Collections.frequency(collection, obj)
Collections.disjoint(c1, c2)
```

## Key Points for Interviews

### 1. Thread-Safe Collections

- **Legacy (Don't use):** Vector, Hashtable, Stack
- **Synchronized wrappers:** Collections.synchronizedXxx()
- **Concurrent (Use these):**
    - CopyOnWriteArrayList
    - CopyOnWriteArraySet
    - ConcurrentHashMap
    - ConcurrentSkipListMap/Set
    - ConcurrentLinkedQueue/Deque
    - BlockingQueue implementations

### 2. When to Use What

**Need thread-safety?**

- Read-heavy: CopyOnWriteArrayList, CopyOnWriteArraySet
- Balanced read/write: ConcurrentHashMap, ConcurrentLinkedQueue
- Blocking operations: ArrayBlockingQueue, LinkedBlockingQueue

**Need sorting?**

- TreeSet, TreeMap (O(log n))
- PriorityQueue for partial ordering

**Need insertion order?**

- LinkedHashSet, LinkedHashMap

**Need fast access?**

- ArrayList (O(1) get)
- HashMap (O(1) get/put)

**Need fast insertion/deletion?**

- LinkedList (O(1) at ends with iterator)
- HashSet (O(1) add/remove)

### 3. Common Pitfalls

❌ **Don't:**

- Modify collection while iterating (use Iterator.remove())
- Use == for content comparison (use equals())
- Forget to override hashCode() when overriding equals()
- Use legacy classes (Vector, Hashtable, Stack)

✅ **Do:**

- Use ArrayList as default List
- Use HashMap as default Map
- Use HashSet as default Set
- Use ArrayDeque instead of Stack
- Use ConcurrentHashMap for concurrent access
- Specify initial capacity if size is known
- Use enhanced for-loop or streams when possible

### 4. equals() and hashCode() Contract

```java
// MUST follow these rules:
1. If a.equals(b) is true, then a.hashCode() == b.hashCode()
2. If a.hashCode() == b.hashCode(), a.equals(b) may or may not be true
3. equals() must be: reflexive, symmetric, transitive, consistent
4. hashCode() must be consistent (same object → same hashCode)
```

### 5. Initial Capacity and Load Factor

**HashMap/HashSet:**

```java
// Default: capacity=16, loadFactor=0.75
HashMap<K, V> map = new HashMap<>(initialCapacity, loadFactor);

// If you know you'll have 1000 elements:
int capacity = (int) (1000 / 0.75) + 1; // = 1334
HashMap<K, V> map = new HashMap<>(capacity); // Avoids resizing
```

**ArrayList:**

```java
// Default: capacity=10
ArrayList<E> list = new ArrayList<>(initialCapacity);

// If you know you'll have 1000 elements:
ArrayList<E> list = new ArrayList<>(1000); // Avoids resizing
```

## Quick Reference - Choose the Right Collection

```
Need List?
├─ Random access? → ArrayList
├─ Frequent insert/delete? → LinkedList
├─ Thread-safe + read-heavy? → CopyOnWriteArrayList
└─ Legacy/synchronized? → Vector (don't use)

Need Set?
├─ Fast lookup? → HashSet
├─ Sorted? → TreeSet
├─ Insertion order? → LinkedHashSet
├─ Enum elements? → EnumSet
└─ Thread-safe? → ConcurrentSkipListSet, CopyOnWriteArraySet

Need Map?
├─ Fast lookup? → HashMap
├─ Sorted keys? → TreeMap
├─ Insertion/access order? → LinkedHashMap
├─ Enum keys? → EnumMap
├─ Thread-safe? → ConcurrentHashMap
└─ Weak references? → WeakHashMap

Need Queue?
├─ FIFO? → ArrayDeque, LinkedList
├─ Priority? → PriorityQueue
├─ Blocking? → ArrayBlockingQueue, LinkedBlockingQueue
├─ Delay? → DelayQueue
├─ Transfer? → LinkedTransferQueue
└─ Synchronous handoff? → SynchronousQueue
```

## Interview Code Examples

### LRU Cache using LinkedHashMap

```java
class LRUCache<K, V> extends LinkedHashMap<K, V> {
    private final int capacity;
    
    public LRUCache(int capacity) {
        super(capacity, 0.75f, true); // accessOrder = true
        this.capacity = capacity;
    }
    
    @Override
    protected boolean removeEldestEntry(Map.Entry<K, V> eldest) {
        return size() > capacity;
    }
}
```

### Custom Comparator

```java
List<Person> people = new ArrayList<>();

// Sort by age
Collections.sort(people, Comparator.comparingInt(p -> p.age));

// Sort by name, then age
Collections.sort(people, 
    Comparator.comparing((Person p) -> p.name)
              .thenComparingInt(p -> p.age));

// Reverse order
Collections.sort(people, 
    Comparator.comparingInt((Person p) -> p.age).reversed());
```

### Frequency Counter

```java
Map<String, Integer> frequency = new HashMap<>();
for (String word : words) {
    frequency.merge(word, 1, Integer::sum);
    // Or: frequency.put(word, frequency.getOrDefault(word, 0) + 1);
}
```

### Finding Duplicates

```java
Set<String> set = new HashSet<>();
List<String> duplicates = new ArrayList<>();

for (String item : items) {
    if (!set.add(item)) {
        duplicates.add(item);
    }
}
```

Good luck with your interview! 🚀