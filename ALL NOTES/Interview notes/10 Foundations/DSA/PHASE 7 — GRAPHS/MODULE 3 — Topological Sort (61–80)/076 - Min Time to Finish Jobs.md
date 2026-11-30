---
notion_page_id: 3f5db6aa-17a8-81ba-ad2a-e4cc794d590b
---
# 076 - Minimum Time to Finish Jobs (Parallel DAG)

## Summary
Given job durations and dependencies, compute total minimum time to finish all jobs.

## Core Idea
Topological order + DP for earliest completion time.

## Java Skeleton
```java
int minTime(int n, int[] time, int[][] dep) {
    List<Integer>[] g = new ArrayList[n];
    int[] indeg = new int[n];
    for (int i = 0; i < n; i++) g[i] = new ArrayList<>();
    for (int[] e : dep) { g[e[0]].add(e[1]); indeg[e[1]]++; }
    int[] dp = new int[n];
    Deque<Integer> q = new ArrayDeque<>();
    for (int i = 0; i < n; i++) if (indeg[i]==0) { q.add(i); dp[i]=time[i]; }
    while (!q.isEmpty()) {
        int u = q.poll();
        for (int v : g[u]) {
            dp[v] = Math.max(dp[v], dp[u] + time[v]);
            if (--indeg[v]==0) q.add(v);
        }
    }
    int ans = 0; for (int x : dp) ans = Math.max(ans, x); return ans;
}
```

## Complexity
Time: `O(V + E)`
Space: `O(V + E)`

## Diagram
```mermaid
flowchart TD
  A[topo] --> B[dp earliest finish]
```
