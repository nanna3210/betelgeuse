---
notion_page_id: 3f5db6aa-17a8-811b-9c66-f906595ed643
---
# 114 - Graph Valid Tree (Union-Find)

## Summary
Check if graph is a valid tree using DSU.

## Core Idea
A valid tree has n-1 edges and no cycles; DSU detects cycles.

## Java Skeleton
```java
boolean validTreeUF(int n, int[][] edges) {
    if (edges.length != n-1) return false;
    DSU dsu = new DSU(n);
    for (int[] e : edges) if (!dsu.union(e[0], e[1])) return false;
    return true;
}
```

## Complexity
Time: `O(n α(n))`
Space: `O(n)`

## Diagram
```mermaid
flowchart TD
  A[n-1 edges] --> B[DSU cycle check]
```
