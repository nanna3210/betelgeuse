---
notion_page_id: 3f5db6aa-17a8-814d-96d4-ea1915e5fb7f
---
# 089 - Minimum Cost to Connect Points

## Summary
Given points on a plane, connect all with minimum total Manhattan distance.

## Core Idea
Minimum Spanning Tree (Prim/Kruskal). This is shortest-path style but MST.

## Java Skeleton (Prim)
```java
int minCostConnectPoints(int[][] points) {
    int n = points.length;
    int[] minDist = new int[n]; Arrays.fill(minDist, Integer.MAX_VALUE);
    boolean[] used = new boolean[n];
    minDist[0] = 0; int res = 0;
    for (int i = 0; i < n; i++) {
        int u = -1;
        for (int j = 0; j < n; j++) if (!used[j] && (u==-1 || minDist[j] < minDist[u])) u=j;
        used[u] = true; res += minDist[u];
        for (int v = 0; v < n; v++) if (!used[v]) {
            int d = Math.abs(points[u][0]-points[v][0]) + Math.abs(points[u][1]-points[v][1]);
            minDist[v] = Math.min(minDist[v], d);
        }
    }
    return res;
}
```

## Complexity
Time: `O(n^2)`
Space: `O(n)`

## Diagram
```mermaid
flowchart TD
  A[Prim MST] --> B[total cost]
```
