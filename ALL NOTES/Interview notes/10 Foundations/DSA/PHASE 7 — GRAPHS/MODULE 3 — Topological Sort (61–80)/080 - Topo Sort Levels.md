---
notion_page_id: 3f5db6aa-17a8-814b-acb1-ee589dcd2a77
---
# 080 - Topological Sort with Levels

## Summary
Assign each node a level (longest distance from any source) using topological order.

## Core Idea
Topo + DP for levels.

## Java Skeleton
```java
int[] topoLevels(int n, int[][] edges) {
    List<Integer>[] g = new ArrayList[n];
    int[] indeg = new int[n];
    for (int i = 0; i < n; i++) g[i] = new ArrayList<>();
    for (int[] e : edges) { g[e[0]].add(e[1]); indeg[e[1]]++; }
    Deque<Integer> q = new ArrayDeque<>();
    int[] level = new int[n];
    for (int i = 0; i < n; i++) if (indeg[i]==0) q.add(i);
    while (!q.isEmpty()) {
        int u = q.poll();
        for (int v : g[u]) {
            level[v] = Math.max(level[v], level[u] + 1);
            if (--indeg[v]==0) q.add(v);
        }
    }
    return level;
}
```

## Complexity
Time: `O(V + E)`
Space: `O(V + E)`

## Diagram
```mermaid
flowchart TD
  A[topo] --> B[level DP]
```
