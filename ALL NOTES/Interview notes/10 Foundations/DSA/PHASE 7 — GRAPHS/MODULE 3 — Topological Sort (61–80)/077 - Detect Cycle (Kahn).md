---
notion_page_id: 3f5db6aa-17a8-81a1-97d6-f9f64b044ae1
---
# 077 - Detect Cycle (Kahn Count)

## Summary
Detect cycle by running Kahn’s algorithm and comparing processed count.

## Core Idea
If processed nodes < n, cycle exists.

## Java Skeleton
```java
boolean hasCycleKahn(int n, int[][] edges) {
    List<Integer>[] g = new ArrayList[n];
    int[] indeg = new int[n];
    for (int i = 0; i < n; i++) g[i] = new ArrayList<>();
    for (int[] e : edges) { g[e[0]].add(e[1]); indeg[e[1]]++; }
    Deque<Integer> q = new ArrayDeque<>();
    for (int i = 0; i < n; i++) if (indeg[i]==0) q.add(i);
    int count = 0;
    while (!q.isEmpty()) {
        int u = q.poll(); count++;
        for (int v : g[u]) if (--indeg[v]==0) q.add(v);
    }
    return count != n;
}
```

## Complexity
Time: `O(V + E)`
Space: `O(V + E)`

## Diagram
```mermaid
flowchart TD
  A[Kahn count] --> B[count < n => cycle]
```
