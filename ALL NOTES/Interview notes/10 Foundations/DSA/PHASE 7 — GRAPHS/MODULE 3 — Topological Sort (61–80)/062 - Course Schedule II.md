---
notion_page_id: 3f5db6aa-17a8-814e-b482-e02e0ffb9eff
---
# 062 - Course Schedule II

## Summary
Return one valid course order or empty if impossible.

## Core Idea
Kahn’s topological sort.

## Java Skeleton
```java
int[] findOrder(int n, int[][] pre) {
    List<Integer>[] g = new ArrayList[n];
    int[] indeg = new int[n];
    for (int i = 0; i < n; i++) g[i] = new ArrayList<>();
    for (int[] p : pre) { g[p[1]].add(p[0]); indeg[p[0]]++; }
    Deque<Integer> q = new ArrayDeque<>();
    for (int i = 0; i < n; i++) if (indeg[i] == 0) q.add(i);
    int[] order = new int[n];
    int idx = 0;
    while (!q.isEmpty()) {
        int u = q.poll();
        order[idx++] = u;
        for (int v : g[u]) if (--indeg[v] == 0) q.add(v);
    }
    return idx == n ? order : new int[0];
}
```

## Complexity
Time: `O(n + m)`
Space: `O(n + m)`

## Diagram
```mermaid
flowchart TD
  A[Kahn] --> B[topo order]
```
