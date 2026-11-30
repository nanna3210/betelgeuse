---
notion_page_id: 3f5db6aa-17a8-8135-9a57-eda0ce4b069f
---
# 100 - Shortest Path with Node Costs

## Summary
Each node has a cost to enter. Find min cost path from src to dst.

## Core Idea
Dijkstra where moving to neighbor adds neighbor cost.

## Java Skeleton
```java
int minCostNode(int n, int[][] edges, int[] cost, int src, int dst) {
    List<Integer>[] g = new ArrayList[n];
    for (int i = 0; i < n; i++) g[i] = new ArrayList<>();
    for (int[] e : edges) { g[e[0]].add(e[1]); g[e[1]].add(e[0]); }
    int[] dist = new int[n]; Arrays.fill(dist, Integer.MAX_VALUE);
    dist[src] = cost[src];
    PriorityQueue<int[]> pq = new PriorityQueue<>(Comparator.comparingInt(a -> a[0]));
    pq.add(new int[]{dist[src], src});
    while (!pq.isEmpty()) {
        int[] cur = pq.poll();
        int d=cur[0], u=cur[1];
        if (d != dist[u]) continue;
        for (int v : g[u]) {
            if (dist[v] > d + cost[v]) {
                dist[v] = d + cost[v];
                pq.add(new int[]{dist[v], v});
            }
        }
    }
    return dist[dst];
}
```

## Complexity
Time: `O((V+E) log V)`
Space: `O(V+E)`

## Diagram
```mermaid
flowchart TD
  A[node cost] --> B[Dijkstra relax]
```
