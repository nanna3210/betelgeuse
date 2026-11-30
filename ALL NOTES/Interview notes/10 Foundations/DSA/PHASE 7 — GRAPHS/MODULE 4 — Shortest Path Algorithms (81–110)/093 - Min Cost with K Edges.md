---
notion_page_id: 3f5db6aa-17a8-8152-83f0-ec5d02e93278
---
# 093 - Minimum Cost Path with K Edges

## Summary
Find min cost from src to dst using at most K edges.

## Core Idea
Bellman-Ford variant with K relaxations.

## Java Skeleton
```java
int minCostKEdges(int n, int[][] edges, int src, int dst, int K) {
    int INF = 1_000_000_000;
    int[] dist = new int[n]; Arrays.fill(dist, INF); dist[src]=0;
    for (int i = 0; i <= K; i++) {
        int[] tmp = dist.clone();
        for (int[] e : edges) {
            int u=e[0], v=e[1], w=e[2];
            if (dist[u] != INF) tmp[v] = Math.min(tmp[v], dist[u] + w);
        }
        dist = tmp;
    }
    return dist[dst] == INF ? -1 : dist[dst];
}
```

## Complexity
Time: `O(K*E)`
Space: `O(V)`

## Diagram
```mermaid
flowchart TD
  A[K relaxations] --> B[min cost]
```
