---
notion_page_id: 3f5db6aa-17a8-8184-9519-ff04fa8c466a
---
# 068 - Detect Cycle in Directed Graph

## Summary
Detect if a directed graph has a cycle.

## Core Idea
DFS with recursion stack or Kahn's algorithm (if topo count < n).

## Java Skeleton
```java
boolean hasCycleDirected(int n, int[][] edges) {
    List<Integer>[] g = new ArrayList[n];
    for (int i = 0; i < n; i++) g[i] = new ArrayList<>();
    for (int[] e : edges) g[e[0]].add(e[1]);
    int[] state = new int[n];
    for (int i = 0; i < n; i++) if (state[i]==0 && dfs(i,g,state)) return true;
    return false;
}
```

## Complexity
Time: `O(n + m)`
Space: `O(n + m)`

## Diagram
```mermaid
flowchart TD
  A[DFS state] --> B[back-edge]
```
