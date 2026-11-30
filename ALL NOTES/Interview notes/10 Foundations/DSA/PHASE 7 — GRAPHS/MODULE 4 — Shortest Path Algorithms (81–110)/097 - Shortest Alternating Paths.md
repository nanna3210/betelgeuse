---
notion_page_id: 3f5db6aa-17a8-81d9-8770-c23ac8892352
---
# 097 - Shortest Path with Alternating Colors

## Summary
Edges are red/blue. Find shortest path from 0 to all nodes with alternating colors.

## Core Idea
BFS with state (node, lastColor).

## Java Skeleton
```java
int[] shortestAlternatingPaths(int n, int[][] red, int[][] blue) {
    List<Integer>[] R = new ArrayList[n];
    List<Integer>[] B = new ArrayList[n];
    for (int i = 0; i < n; i++) { R[i]=new ArrayList<>(); B[i]=new ArrayList<>(); }
    for (int[] e : red) R[e[0]].add(e[1]);
    for (int[] e : blue) B[e[0]].add(e[1]);
    int[] dist = new int[n]; Arrays.fill(dist, -1);
    boolean[][] vis = new boolean[n][2];
    Deque<int[]> q = new ArrayDeque<>();
    q.add(new int[]{0,0}); q.add(new int[]{0,1});
    vis[0][0]=vis[0][1]=true;
    int steps = 0;
    while (!q.isEmpty()) {
        int size = q.size();
        for (int i=0;i<size;i++) {
            int[] cur = q.poll();
            int u=cur[0], color=cur[1];
            if (dist[u] == -1) dist[u] = steps;
            List<Integer>[] g = (color==0) ? B : R;
            for (int v : g[u]) {
                if (!vis[v][1-color]) {
                    vis[v][1-color]=true;
                    q.add(new int[]{v,1-color});
                }
            }
        }
        steps++;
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
  A[state node,color] --> B[BFS]
```
