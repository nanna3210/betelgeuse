---
notion_page_id: 3f5db6aa-17a8-81b7-a582-eda617fef19a
---
# 108 - Shortest Path Visiting All Nodes

## Summary
Given an unweighted graph, find shortest path length that visits all nodes.

## Core Idea
BFS on state (node, mask). Multi-source BFS from all nodes.

## Java Skeleton
```java
int shortestPathLength(int[][] graph) {
    int n = graph.length;
    int full = (1<<n)-1;
    Deque<int[]> q = new ArrayDeque<>();
    boolean[][] vis = new boolean[n][1<<n];
    for (int i=0;i<n;i++) { q.add(new int[]{i,1<<i}); vis[i][1<<i]=true; }
    int steps = 0;
    while (!q.isEmpty()) {
        int size = q.size();
        for (int i=0;i<size;i++) {
            int[] cur = q.poll();
            int u=cur[0], mask=cur[1];
            if (mask == full) return steps;
            for (int v : graph[u]) {
                int nmask = mask | (1<<v);
                if (!vis[v][nmask]) { vis[v][nmask]=true; q.add(new int[]{v,nmask}); }
            }
        }
        steps++;
    }
    return -1;
}
```

## Complexity
Time: `O(V * 2^V)`
Space: `O(V * 2^V)`

## Diagram
```mermaid
flowchart TD
  A[state node,mask] --> B[BFS]
```
