---
notion_page_id: 3f5db6aa-17a8-8144-ae1e-e00dc4e89963
---
# 094 - Dijkstra with Path Reconstruction

## Summary
Compute shortest path and also return the actual path.

## Core Idea
Maintain parent array when relaxing edges.

## Java Skeleton
```java
List<Integer> dijkstraPath(int n, int[][] edges, int src, int dst) {
    List<int[]>[] g = new ArrayList[n];
    for (int i = 0; i < n; i++) g[i] = new ArrayList<>();
    for (int[] e : edges) { g[e[0]].add(new int[]{e[1], e[2]}); g[e[1]].add(new int[]{e[0], e[2]}); }
    int[] dist = new int[n]; Arrays.fill(dist, Integer.MAX_VALUE);
    int[] parent = new int[n]; Arrays.fill(parent, -1);
    dist[src] = 0;
    PriorityQueue<int[]> pq = new PriorityQueue<>(Comparator.comparingInt(a -> a[0]));
    pq.add(new int[]{0, src});
    while (!pq.isEmpty()) {
        int[] cur = pq.poll();
        int d=cur[0], u=cur[1];
        if (d != dist[u]) continue;
        for (int[] e : g[u]) {
            int v=e[0], w=e[1];
            if (dist[v] > d + w) {
                dist[v] = d + w;
                parent[v] = u;
                pq.add(new int[]{dist[v], v});
            }
        }
    }
    if (dist[dst] == Integer.MAX_VALUE) return List.of();
    List<Integer> path = new ArrayList<>();
    for (int v = dst; v != -1; v = parent[v]) path.add(v);
    Collections.reverse(path);
    return path;
}
```

## Complexity
Time: `O((V+E) log V)`
Space: `O(V+E)`

## Diagram
```mermaid
flowchart TD
  A[relax] --> B[parent update]
```
