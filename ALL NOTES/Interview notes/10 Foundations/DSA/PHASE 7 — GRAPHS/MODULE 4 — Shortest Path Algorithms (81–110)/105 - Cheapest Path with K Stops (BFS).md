---
notion_page_id: 3f5db6aa-17a8-818d-8c21-c3666a2738ac
---
# 105 - K-Stop Cheapest Path (BFS + DP)

## Summary
Another approach to cheapest flights within K stops using BFS by levels.

## Core Idea
Level BFS with cost relaxation.

## Java Skeleton
```java
int cheapestKStopsBFS(int n, int[][] flights, int src, int dst, int K) {
    List<int[]>[] g = new ArrayList[n];
    for (int i=0;i<n;i++) g[i]=new ArrayList<>();
    for (int[] f: flights) g[f[0]].add(new int[]{f[1], f[2]});
    int[] dist = new int[n]; Arrays.fill(dist, Integer.MAX_VALUE); dist[src]=0;
    Deque<int[]> q = new ArrayDeque<>(); q.add(new int[]{src,0});
    int stops = 0;
    while (!q.isEmpty() && stops<=K) {
        int size = q.size();
        int[] tmp = dist.clone();
        for (int i=0;i<size;i++) {
            int[] cur = q.poll();
            int u=cur[0], cost=cur[1];
            for (int[] e: g[u]) {
                int v=e[0], w=e[1];
                if (cost + w < tmp[v]) {
                    tmp[v] = cost + w;
                    q.add(new int[]{v, tmp[v]});
                }
            }
        }
        dist = tmp;
        stops++;
    }
    return dist[dst] == Integer.MAX_VALUE ? -1 : dist[dst];
}
```

## Complexity
Time: `O(K * E)`
Space: `O(V + E)`

## Diagram
```mermaid
flowchart TD
  A[level BFS] --> B[relax costs]
```
