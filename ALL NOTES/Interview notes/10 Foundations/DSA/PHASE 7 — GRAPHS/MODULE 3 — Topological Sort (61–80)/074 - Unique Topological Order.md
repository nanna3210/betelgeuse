---
notion_page_id: 3f5db6aa-17a8-81d2-8981-e825c1359933
---
# 074 - Check If Unique Topological Order

## Summary
Determine if topological order is unique.

## Core Idea
Kahn's algorithm: if at any step multiple nodes have indegree 0, order is not unique.

## Java Skeleton
```java
boolean uniqueTopo(int n, int[][] edges) {
    List<Integer>[] g = new ArrayList[n];
    int[] indeg = new int[n];
    for (int i = 0; i < n; i++) g[i] = new ArrayList<>();
    for (int[] e : edges) { g[e[0]].add(e[1]); indeg[e[1]]++; }
    Deque<Integer> q = new ArrayDeque<>();
    for (int i = 0; i < n; i++) if (indeg[i] == 0) q.add(i);
    int count = 0;
    while (!q.isEmpty()) {
        if (q.size() > 1) return false;
        int u = q.poll(); count++;
        for (int v : g[u]) if (--indeg[v] == 0) q.add(v);
    }
    return count == n;
}
```

## Complexity
Time: `O(V + E)`
Space: `O(V+E)`

## Diagram
```mermaid
flowchart TD
  A[queue size > 1] --> B[not unique]
```
