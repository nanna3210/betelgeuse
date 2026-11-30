---
notion_page_id: 3f5db6aa-17a8-81c6-a19f-fac9df459823
---
# 061 - Course Schedule

## Summary
Determine if all courses can be finished given prerequisites (DAG check).

## Core Idea
Topological sort or DFS cycle detection.

## Java Skeleton (Kahn)
```java
boolean canFinish(int n, int[][] pre) {
    List<Integer>[] g = new ArrayList[n];
    int[] indeg = new int[n];
    for (int i = 0; i < n; i++) g[i] = new ArrayList<>();
    for (int[] p : pre) { g[p[1]].add(p[0]); indeg[p[0]]++; }
    Deque<Integer> q = new ArrayDeque<>();
    for (int i = 0; i < n; i++) if (indeg[i] == 0) q.add(i);
    int count = 0;
    while (!q.isEmpty()) {
        int u = q.poll(); count++;
        for (int v : g[u]) if (--indeg[v] == 0) q.add(v);
    }
    return count == n;
}
```

## Complexity
Time: `O(n + m)`
Space: `O(n + m)`

## Diagram
```mermaid
flowchart TD
  A[zero indegree] --> B[pop + reduce]
```
