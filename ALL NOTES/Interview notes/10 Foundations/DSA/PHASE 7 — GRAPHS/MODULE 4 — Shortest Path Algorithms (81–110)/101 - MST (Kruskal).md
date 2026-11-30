---
notion_page_id: 3f5db6aa-17a8-81c8-9fb8-d1f273ae3800
---
# 101 - Minimum Spanning Tree (Kruskal)

## Summary
Compute minimum total weight to connect all nodes.

## Core Idea
Sort edges by weight, union if they connect different components.

## Java Skeleton
```java
int kruskalMST(int n, int[][] edges) {
    Arrays.sort(edges, Comparator.comparingInt(a -> a[2]));
    DSU dsu = new DSU(n);
    int cost = 0, used = 0;
    for (int[] e : edges) {
        if (dsu.union(e[0], e[1])) {
            cost += e[2];
            used++;
            if (used == n-1) break;
        }
    }
    return used == n-1 ? cost : -1;
}
```

## Complexity
Time: `O(E log E)`
Space: `O(V)`

## Diagram
```mermaid
flowchart TD
  A[sorted edges] --> B[union if no cycle]
```
