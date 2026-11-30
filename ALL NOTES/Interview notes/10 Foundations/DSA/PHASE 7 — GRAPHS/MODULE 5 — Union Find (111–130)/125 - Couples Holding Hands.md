---
notion_page_id: 3f5db6aa-17a8-81a4-8795-e1127a1230a4
---
# 125 - Couples Holding Hands

## Summary
Minimum swaps so each couple sits together.

## Core Idea
Treat each couple as node, union pairs sitting together. Swaps = components size - 1.

## Java Skeleton
```java
int minSwapsCouples(int[] row) {
    int n = row.length/2;
    DSU dsu = new DSU(n);
    for (int i = 0; i < row.length; i += 2) {
        int a = row[i]/2, b = row[i+1]/2;
        dsu.union(a, b);
    }
    int swaps = 0;
    Map<Integer, Integer> comp = new HashMap<>();
    for (int i = 0; i < n; i++) comp.put(dsu.find(i), comp.getOrDefault(dsu.find(i),0)+1);
    for (int size : comp.values()) swaps += size - 1;
    return swaps;
}
```

## Complexity
Time: `O(n α(n))`
Space: `O(n)`

## Diagram
```mermaid
flowchart TD
  A[union couples] --> B[size-1 swaps]
```
