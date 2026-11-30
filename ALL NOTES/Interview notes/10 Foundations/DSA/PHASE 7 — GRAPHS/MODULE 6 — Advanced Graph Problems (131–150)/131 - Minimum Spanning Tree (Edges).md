---
notion_page_id: 3f5db6aa-17a8-819c-a99c-ea34e0fbeba7
---
# 131 - Minimum Spanning Tree (Advanced)

## Summary
Compute MST and also return its edges.

## Core Idea
Kruskal: keep chosen edges.

## Java Skeleton
```java
List<int[]> mstEdges(int n, int[][] edges) {
    Arrays.sort(edges, Comparator.comparingInt(a -> a[2]));
    DSU dsu = new DSU(n);
    List<int[]> res = new ArrayList<>();
    for (int[] e : edges) {
        if (dsu.union(e[0], e[1])) res.add(e);
    }
    return res.size() == n-1 ? res : List.of();
}
```

## Complexity
Time: `O(E log E)`
Space: `O(V)`

## Diagram
```mermaid
flowchart TD
  A[sorted edges] --> B[collect MST edges]
```
