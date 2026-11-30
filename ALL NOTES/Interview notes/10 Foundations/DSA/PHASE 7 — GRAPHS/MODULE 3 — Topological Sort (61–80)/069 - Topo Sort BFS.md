---
notion_page_id: 3f5db6aa-17a8-815d-82f0-c8cc52c0c2bf
---
# 069 - Topo Sort using BFS (Kahn)

## Summary
Return a topological ordering using BFS and indegree.

## Java Skeleton
```java
int[] topoBFS(int n, int[][] edges) {
    List<Integer>[] g = new ArrayList[n];
    int[] indeg = new int[n];
    for (int i = 0; i < n; i++) g[i] = new ArrayList<>();
    for (int[] e : edges) { g[e[0]].add(e[1]); indeg[e[1]]++; }
    Deque<Integer> q = new ArrayDeque<>();
    for (int i = 0; i < n; i++) if (indeg[i]==0) q.add(i);
    int[] order = new int[n];
    int idx = 0;
    while (!q.isEmpty()) {
        int u = q.poll();
        order[idx++] = u;
        for (int v : g[u]) if (--indeg[v]==0) q.add(v);
    }
    return idx==n ? order : new int[0];
}
```

## Complexity
Time: `O(n + m)`
Space: `O(n + m)`

## Diagram
```mermaid
flowchart TD
  A[indegree 0] --> B[output order]
```
