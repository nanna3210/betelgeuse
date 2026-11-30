---
notion_page_id: 3f5db6aa-17a8-81f4-88b7-c41b9446c4cc
---
# 163 - Tree DP: Sum of Distances in Tree

## Summary
For each node, compute sum of distances to all other nodes.

## Key Idea
Two DFS passes:
1. Post-order to compute subtree sizes and distances from root.
2. Pre-order to re-root using formula.

## DP State
- `count[u]` = size of subtree of u.
- `dist[u]` = sum of distances from u to nodes in its subtree.

## Transition
Re-root:
`dist[v] = dist[u] - count[v] + (N - count[v])` when moving root from u to v.

## Java Skeleton
```java
int[] sumOfDistancesInTree(int N, int[][] edges) {
    java.util.List<Integer>[] g = new java.util.ArrayList[N];
    for (int i = 0; i < N; i++) g[i] = new java.util.ArrayList<>();
    for (int[] e : edges) { g[e[0]].add(e[1]); g[e[1]].add(e[0]); }
    int[] count = new int[N];
    int[] dist = new int[N];
    dfs1(0, -1, g, count, dist);
    dfs2(0, -1, g, count, dist, N);
    return dist;
}

void dfs1(int u, int p, java.util.List<Integer>[] g, int[] count, int[] dist) {
    count[u] = 1;
    for (int v : g[u]) if (v != p) {
        dfs1(v, u, g, count, dist);
        count[u] += count[v];
        dist[u] += dist[v] + count[v];
    }
}

void dfs2(int u, int p, java.util.List<Integer>[] g, int[] count, int[] dist, int N) {
    for (int v : g[u]) if (v != p) {
        dist[v] = dist[u] - count[v] + (N - count[v]);
        dfs2(v, u, g, count, dist, N);
    }
}
```

## Complexity
Time: `O(n)`
Space: `O(n)`

## Diagram
```mermaid
flowchart TD
  A[postorder: count+dist] --> B[preorder: reroot]
```
