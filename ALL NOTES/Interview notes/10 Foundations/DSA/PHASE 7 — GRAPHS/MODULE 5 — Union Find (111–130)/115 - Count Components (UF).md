---
notion_page_id: 3f5db6aa-17a8-81f5-b078-d76b90815fe3
---
# 115 - Number of Connected Components

## Summary
Count connected components in an undirected graph using Union-Find.

## Core Idea
Union all edges, count distinct roots.

## Java Skeleton
```java
int countComponentsUF(int n, int[][] edges) {
    DSU dsu = new DSU(n);
    for (int[] e : edges) dsu.union(e[0], e[1]);
    return dsu.count;
}
```

## Complexity
Time: `O(n α(n))`
Space: `O(n)`

## Diagram
```mermaid
flowchart TD
  A[union edges] --> B[count roots]
```
