---
notion_page_id: 3f5db6aa-17a8-81ad-8ccb-c2a4ea6fd63c
---
In Java, `PriorityQueue` **does NOT store elements in sorted order when you print it**.  
It stores elements internally using a **min-heap** (smallest element always at the head), but the internal array representation is _not sorted_.

For your code:

```java
PriorityQueue<Integer> pq = new PriorityQueue<>();

pq.add(10);
pq.add(30);
pq.add(60);
pq.add(40);
pq.add(200);
pq.add(90);
pq.add(9);

System.out.println("PriorityQueue: " + pq);
```

### Output (likely):

```
PriorityQueue: [9, 30, 10, 40, 200, 60, 90]
```

Or it may be slightly different like:

```
PriorityQueue: [9, 30, 10, 40, 200, 90, 60]
```

➡️ **Important:** The printed order is _NOT guaranteed_ to be sorted.  
➡️ The only guarantee is that `pq.peek()` will return the smallest element (`9` here), and `poll()` removes elements in ascending order.

So the output is **not sorted**, but `9` will always be the first (root of the heap).
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

