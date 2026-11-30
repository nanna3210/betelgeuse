---
notion_page_id: 3f5db6aa-17a8-8121-8264-d605937def9b
---
# 088 - Shortest Path in DAG

## Summary
Shortest path from source in DAG.

## Core Idea
Topological order + relax edges once.

## Java Skeleton
```java
int[] shortestPathDAG(int n, int[][] edges, int src) {
    List<int[]>[] g = new ArrayList[n];
    int[] indeg = new int[n];
    for (int i = 0; i < n; i++) g[i] = new ArrayList<>();
    for (int[] e : edges) { g[e[0]].add(new int[]{e[1], e[2]}); indeg[e[1]]++; }
    Deque<Integer> q = new ArrayDeque<>();
    for (int i = 0; i < n; i++) if (indeg[i]==0) q.add(i);
    int[] topo = new int[n]; int idx=0;
    while (!q.isEmpty()) {
        int u = q.poll(); topo[idx++] = u;
        for (int[] e : g[u]) if (--indeg[e[0]]==0) q.add(e[0]);
    }
    int INF = 1_000_000_000;
    int[] dist = new int[n]; Arrays.fill(dist, INF); dist[src]=0;
    for (int i = 0; i < n; i++) {
        int u = topo[i];
        if (dist[u] == INF) continue;
        for (int[] e : g[u]) {
            int v=e[0], w=e[1];
            dist[v] = Math.min(dist[v], dist[u] + w);
        }
    }
    return dist;
}
```

## Complexity
Time: `O(V + E)`
Space: `O(V + E)`

## Diagram
```mermaid
flowchart TD
  A[topo] --> B[relax edges]
```
