---
notion_page_id: 3f5db6aa-17a8-81cd-ab9a-c395d7b4c762
---
# 072 - Topological Sort with Lexicographic Order

## Summary
Return the smallest lexicographic topological order.

## Core Idea
Use min-heap (priority queue) instead of queue.

## Java Skeleton
```java
int[] topoLex(int n, int[][] edges) {
    List<Integer>[] g = new ArrayList[n];
    int[] indeg = new int[n];
    for (int i = 0; i < n; i++) g[i] = new ArrayList<>();
    for (int[] e : edges) { g[e[0]].add(e[1]); indeg[e[1]]++; }
    PriorityQueue<Integer> pq = new PriorityQueue<>();
    for (int i = 0; i < n; i++) if (indeg[i] == 0) pq.add(i);
    int[] order = new int[n]; int idx = 0;
    while (!pq.isEmpty()) {
        int u = pq.poll(); order[idx++] = u;
        for (int v : g[u]) if (--indeg[v] == 0) pq.add(v);
    }
    return idx == n ? order : new int[0];
}
```

## Complexity
Time: `O((V+E) log V)`
Space: `O(V+E)`

## Diagram
```mermaid
flowchart TD
  A[min-heap] --> B[lexicographic order]
```
