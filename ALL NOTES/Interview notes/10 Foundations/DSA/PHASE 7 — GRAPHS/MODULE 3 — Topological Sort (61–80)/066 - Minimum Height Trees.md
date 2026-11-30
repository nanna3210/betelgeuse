---
notion_page_id: 3f5db6aa-17a8-81b2-a464-f5fed2e0b1cb
---
# 066 - Minimum Height Trees

## Summary
Find all roots that produce minimum height trees.

## Core Idea
Trim leaves layer by layer (topological pruning on undirected graph).

## Java Skeleton
```java
List<Integer> findMinHeightTrees(int n, int[][] edges) {
    if (n == 1) return List.of(0);
    List<Integer>[] g = new ArrayList[n];
    int[] deg = new int[n];
    for (int i = 0; i < n; i++) g[i] = new ArrayList<>();
    for (int[] e : edges) { g[e[0]].add(e[1]); g[e[1]].add(e[0]); deg[e[0]]++; deg[e[1]]++; }
    Deque<Integer> q = new ArrayDeque<>();
    for (int i = 0; i < n; i++) if (deg[i] == 1) q.add(i);
    int remaining = n;
    while (remaining > 2) {
        int size = q.size();
        remaining -= size;
        for (int i = 0; i < size; i++) {
            int u = q.poll();
            for (int v : g[u]) if (--deg[v] == 1) q.add(v);
        }
    }
    return new ArrayList<>(q);
}
```

## Complexity
Time: `O(n + m)`
Space: `O(n + m)`

## Diagram
```mermaid
flowchart TD
  A[trim leaves] --> B[last 1-2 nodes]
```
