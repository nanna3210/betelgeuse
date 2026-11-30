---
notion_page_id: 3f5db6aa-17a8-81a9-b1d7-c0cbbb605ca6
---
# 120 - Detect Cycle Using DSU

## Summary
Detect if a graph has a cycle using Union-Find.

## Core Idea
If union finds nodes already connected, cycle exists.

## Java Skeleton
```java
boolean hasCycleDSU(int n, int[][] edges) {
    DSU dsu = new DSU(n);
    for (int[] e : edges) {
        if (!dsu.union(e[0], e[1])) return true;
    }
    return false;
}
```

## Complexity
Time: `O(E α(n))`
Space: `O(n)`

## Diagram
```mermaid
flowchart TD
  A[edge] --> B[already connected?]
```
