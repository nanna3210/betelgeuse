---
notion_page_id: 3f5db6aa-17a8-81fa-bad4-e57b12bc1840
---
# 099 - Minimum Cost to Reach Destination (Graph + Discount)

## Summary
Edges have costs, you can apply a discount once. Find min cost from src to dst.

## Core Idea
Dijkstra on state (node, usedDiscount).

## Java Skeleton
```java
int minCostDiscount(int n, int[][] edges, int src, int dst) {
    List<int[]>[] g = new ArrayList[n];
    for (int i = 0; i < n; i++) g[i] = new ArrayList<>();
    for (int[] e : edges) { g[e[0]].add(new int[]{e[1], e[2]}); g[e[1]].add(new int[]{e[0], e[2]}); }
    int[][] dist = new int[n][2];
    for (int[] row : dist) Arrays.fill(row, Integer.MAX_VALUE);
    dist[src][0] = 0;
    PriorityQueue<int[]> pq = new PriorityQueue<>(Comparator.comparingInt(a -> a[0]));
    pq.add(new int[]{0, src, 0});
    while (!pq.isEmpty()) {
        int[] cur = pq.poll();
        int d=cur[0], u=cur[1], used=cur[2];
        if (d != dist[u][used]) continue;
        for (int[] e : g[u]) {
            int v=e[0], w=e[1];
            if (dist[v][used] > d + w) {
                dist[v][used] = d + w;
                pq.add(new int[]{dist[v][used], v, used});
            }
            if (used == 0 && dist[v][1] > d + w/2) {
                dist[v][1] = d + w/2;
                pq.add(new int[]{dist[v][1], v, 1});
            }
        }
    }
    return Math.min(dist[dst][0], dist[dst][1]);
}
```

## Complexity
Time: `O((V+E) log V)`
Space: `O(V)`

## Diagram
```mermaid
flowchart TD
  A[state usedDiscount] --> B[Dijkstra]
```
