---
notion_page_id: 3f5db6aa-17a8-81d7-a435-ffad1fc77bd6
---
# 083 - Cheapest Flights Within K Stops

## Summary
Find cheapest flight price with at most K stops.

## Core Idea
Use modified BFS (levels = stops) or Bellman-Ford for K+1 edges.

## Java Skeleton (Bellman-Ford)
```java
int findCheapestPrice(int n, int[][] flights, int src, int dst, int K) {
    int INF = 1_000_000_000;
    int[] dist = new int[n]; Arrays.fill(dist, INF); dist[src] = 0;
    for (int i = 0; i <= K; i++) {
        int[] tmp = dist.clone();
        for (int[] f : flights) {
            int u = f[0], v = f[1], w = f[2];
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
