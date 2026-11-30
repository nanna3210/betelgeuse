---
notion_page_id: 3f5db6aa-17a8-8116-9dc5-f865bafbf793
---
# 140 - Course Schedule III (Greedy + Heap)

## Summary
Maximize number of courses that can be taken with durations and deadlines.

## Core Idea
Sort by deadline, use max-heap of durations.

## Java Skeleton
```java
int scheduleCourse(int[][] courses) {
    Arrays.sort(courses, Comparator.comparingInt(a -> a[1]));
    PriorityQueue<Integer> pq = new PriorityQueue<>(Collections.reverseOrder());
    int time = 0;
    for (int[] c : courses) {
        time += c[0];
        pq.add(c[0]);
        if (time > c[1]) time -= pq.poll();
    }
    return pq.size();
}
```

## Complexity
Time: `O(n log n)`
Space: `O(n)`

## Diagram
```mermaid
flowchart TD
  A[sort by deadline] --> B[max-heap durations]
```
