---
notion_page_id: 3f5db6aa-17a8-817b-9567-d8e1bc793f07
---
# 096 - Minimum Cost to Reach Destination in Time

## Summary
Edges have cost and time, find min cost under time constraint.

## Core Idea
Dijkstra with state (node, time) or DP on time.

## Java Skeleton
```java
int minCostWithTime(int n, int[][] edges, int maxTime, int[] fees) {
    List<int[]>[] g = new ArrayList[n];
    for (int i = 0; i < n; i++) g[i] = new ArrayList<>();
    for (int[] e : edges) { g[e[0]].add(new int[]{e[1], e[2]}); g[e[1]].add(new int[]{e[0], e[2]}); }
    int[][] dist = new int[n][maxTime+1];
    for (int[] row : dist) Arrays.fill(row, Integer.MAX_VALUE);
    dist[0][0] = fees[0];
    PriorityQueue<int[]> pq = new PriorityQueue<>(Comparator.comparingInt(a -> a[0]));
    pq.add(new int[]{fees[0], 0, 0}); // cost, node, time
    while (!pq.isEmpty()) {
        int[] cur = pq.poll();
        int cost=cur[0], u=cur[1], t=cur[2];
        if (u == n-1) return cost;
        if (cost != dist[u][t]) continue;
        for (int[] e : g[u]) {
            int v=e[0], w=e[1];
            int nt = t + w;
            if (nt <= maxTime && dist[v][nt] > cost + fees[v]) {
                dist[v][nt] = cost + fees[v];
                pq.add(new int[]{dist[v][nt], v, nt});
            }
        }
    }
    return -1;
}
```

## Complexity
Time: `O(E * maxTime log(V*maxTime))`
Space: `O(V * maxTime)`

## Diagram
```mermaid
flowchart TD
  A[node,time] --> B[relax within time]
```
