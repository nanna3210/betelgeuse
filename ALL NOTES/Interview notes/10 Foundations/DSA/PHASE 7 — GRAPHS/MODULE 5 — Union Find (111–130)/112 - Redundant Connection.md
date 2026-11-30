---
notion_page_id: 3f5db6aa-17a8-811e-a8eb-d82a9c993c51
---
# 112 - Redundant Connection

## Summary
Given edges forming a tree plus one extra edge, return the redundant edge.

## Core Idea
Union-Find: the first edge that connects two nodes already in same set is redundant.

## Java Skeleton
```java
int[] findRedundantConnection(int[][] edges) {
    int n = edges.length;
    DSU dsu = new DSU(n+1);
    for (int[] e : edges) {
        if (!dsu.union(e[0], e[1])) return e;
    }
    return new int[0];
}
```

## Complexity
Time: `O(n α(n))`
Space: `O(n)`

## Diagram
```mermaid
flowchart TD
  A[edge] --> B[already connected?]
```
