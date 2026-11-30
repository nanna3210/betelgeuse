---
notion_page_id: 3f5db6aa-17a8-81f9-a195-d33425774b54
---
# 086 - Bellman-Ford

## Summary
Single source shortest path with possible negative edges.

## Core Idea
Relax all edges V-1 times. Detect negative cycle with one more pass.

## Java Skeleton
```java
int[] bellmanFord(int n, int[][] edges, int src) {
    int INF = 1_000_000_000;
    int[] dist = new int[n]; Arrays.fill(dist, INF); dist[src]=0;
    for (int i = 1; i < n; i++) {
        boolean changed = false;
        for (int[] e : edges) {
            int u=e[0], v=e[1], w=e[2];
            if (dist[u] != INF && dist[v] > dist[u] + w) {
                dist[v] = dist[u] + w; changed = true;
            }
        }
        if (!changed) break;
    }
    return dist;
}
```

## Complexity
Time: `O(V*E)`
Space: `O(V)`

## Diagram
```mermaid
flowchart TD
  A[relax all edges] --> B[V-1 times]
```
