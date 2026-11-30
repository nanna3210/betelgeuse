---
notion_page_id: 3f5db6aa-17a8-815c-b36a-cc05b69bdf6e
---
# 081 - Dijkstra (Single Source Shortest Path)

## Summary
Find shortest paths from a source in a weighted graph with non-negative weights.

## Core Idea
Use priority queue (min-heap), relax edges.

## Java Skeleton
```java
int[] dijkstra(int n, int[][] edges, int src) {
    List<int[]>[] g = new ArrayList[n];
    for (int i = 0; i < n; i++) g[i] = new ArrayList<>();
    for (int[] e : edges) { g[e[0]].add(new int[]{e[1], e[2]}); g[e[1]].add(new int[]{e[0], e[2]}); }
    int[] dist = new int[n]; Arrays.fill(dist, Integer.MAX_VALUE);
    dist[src] = 0;
    PriorityQueue<int[]> pq = new PriorityQueue<>(Comparator.comparingInt(a -> a[0]));
    pq.add(new int[]{0, src});
    while (!pq.isEmpty()) {
        int[] cur = pq.poll();
        int d = cur[0], u = cur[1];
        if (d != dist[u]) continue;
        for (int[] e : g[u]) {
            int v = e[0], w = e[1];
            if (dist[v] > d + w) {
                dist[v] = d + w;
                pq.add(new int[]{dist[v], v});
            }
        }
    }
    return dist;
}
```

## Complexity
Time: `O((V+E) log V)`
Space: `O(V+E)`

## Diagram
```mermaid
flowchart TD
  A[min-heap] --> B[relax edges]
```
