---
notion_page_id: 3f5db6aa-17a8-81ed-8bee-ee5fd368a275
---
# 064 - Find Eventual Safe States

## Summary
Nodes in a directed graph that do not lead to a cycle.

## Core Idea
Reverse graph + topo on outdegree (similar to Kahn).

## Java Skeleton
```java
List<Integer> eventualSafeNodes(int[][] graph) {
    int n = graph.length;
    List<Integer>[] rev = new ArrayList[n];
    int[] out = new int[n];
    for (int i = 0; i < n; i++) rev[i] = new ArrayList<>();
    for (int u = 0; u < n; u++) {
        out[u] = graph[u].length;
        for (int v : graph[u]) rev[v].add(u);
    }
    Deque<Integer> q = new ArrayDeque<>();
    for (int i = 0; i < n; i++) if (out[i] == 0) q.add(i);
    boolean[] safe = new boolean[n];
    while (!q.isEmpty()) {
        int u = q.poll();
        safe[u] = true;
        for (int p : rev[u]) if (--out[p] == 0) q.add(p);
    }
    List<Integer> res = new ArrayList<>();
    for (int i = 0; i < n; i++) if (safe[i]) res.add(i);
    return res;
}
```

## Complexity
Time: `O(n + m)`
Space: `O(n + m)`

## Diagram
```mermaid
flowchart TD
  A[reverse edges] --> B[remove terminal nodes]
```
