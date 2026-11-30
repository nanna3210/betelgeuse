---
notion_page_id: 3f5db6aa-17a8-81e7-b8a2-efae59eb1b7a
---
# 079 - Topological Sort with Weights (Longest Path in DAG)

## Summary
Given weighted DAG, compute longest path from a source.

## Core Idea
Topo order + DP relax edges.

## Java Skeleton
```java
int longestPathDAG(int n, int[][] edges, int src) {
    List<int[]>[] g = new ArrayList[n];
    int[] indeg = new int[n];
    for (int i = 0; i < n; i++) g[i] = new ArrayList<>();
    for (int[] e : edges) { g[e[0]].add(new int[]{e[1], e[2]}); indeg[e[1]]++; }
    Deque<Integer> q = new ArrayDeque<>();
    for (int i = 0; i < n; i++) if (indeg[i]==0) q.add(i);
    int[] dp = new int[n];
    Arrays.fill(dp, Integer.MIN_VALUE/4);
    dp[src] = 0;
    while (!q.isEmpty()) {
        int u = q.poll();
        for (int[] e : g[u]) {
            int v = e[0], w = e[1];
            if (dp[u] != Integer.MIN_VALUE/4) dp[v] = Math.max(dp[v], dp[u] + w);
            if (--indeg[v]==0) q.add(v);
        }
    }
    int best = 0; for (int x : dp) best = Math.max(best, x); return best;
}
```

## Complexity
Time: `O(V + E)`
Space: `O(V + E)`

## Diagram
```mermaid
flowchart TD
  A[topo] --> B[relax weights]
```
