---
notion_page_id: 3f5db6aa-17a8-8189-bd26-e19e0008d254
---
# 102 - Minimum Spanning Tree (Prim)

## Summary
Compute MST using Prim’s algorithm.

## Core Idea
Grow MST by selecting cheapest edge to a new node.

## Java Skeleton
```java
int primMST(int n, int[][] edges) {
    List<int[]>[] g = new ArrayList[n];
    for (int i = 0; i < n; i++) g[i] = new ArrayList<>();
    for (int[] e : edges) { g[e[0]].add(new int[]{e[1], e[2]}); g[e[1]].add(new int[]{e[0], e[2]}); }
    boolean[] vis = new boolean[n];
    PriorityQueue<int[]> pq = new PriorityQueue<>(Comparator.comparingInt(a -> a[1]));
    pq.add(new int[]{0,0});
    int cost = 0, used = 0;
    while (!pq.isEmpty()) {
        int[] cur = pq.poll();
        int u = cur[0], w = cur[1];
        if (vis[u]) continue;
        vis[u] = true; cost += w; used++;
        for (int[] e : g[u]) if (!vis[e[0]]) pq.add(new int[]{e[0], e[1]});
    }
    return used == n ? cost : -1;
}
```

## Complexity
Time: `O(E log V)`
Space: `O(V + E)`

## Diagram
```mermaid
flowchart TD
  A[heap] --> B[add nearest edge]
```
