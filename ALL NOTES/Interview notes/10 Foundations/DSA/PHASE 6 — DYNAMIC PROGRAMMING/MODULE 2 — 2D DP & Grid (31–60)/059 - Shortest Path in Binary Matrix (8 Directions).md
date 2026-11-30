---
notion_page_id: 3f5db6aa-17a8-8183-bea9-f8f09fc4e55f
---
# 059 - Shortest Path in Binary Matrix (8 directions)

## Summary
Find shortest path from top-left to bottom-right moving in 8 directions with blocked cells. This is BFS, not DP.

## Key Idea
Each move has equal weight. BFS gives shortest path length.

## Steps
1. If start or end blocked, return -1.
2. BFS with queue; track distance.

## Java Skeleton
```java
int shortestPathBinaryMatrix(int[][] grid) {
    int n = grid.length;
    if (grid[0][0] == 1 || grid[n-1][n-1] == 1) return -1;
    int[][] dirs = {
        {1,0},{-1,0},{0,1},{0,-1},
        {1,1},{1,-1},{-1,1},{-1,-1}
    };
    java.util.Queue<int[]> q = new java.util.ArrayDeque<>();
    q.add(new int[]{0,0});
    grid[0][0] = 1; // distance
    while (!q.isEmpty()) {
        int[] cur = q.poll();
        int r = cur[0], c = cur[1];
        int dist = grid[r][c];
        if (r == n-1 && c == n-1) return dist;
        for (int[] d : dirs) {
            int nr = r + d[0], nc = c + d[1];
            if (nr >= 0 && nr < n && nc >= 0 && nc < n && grid[nr][nc] == 0) {
                grid[nr][nc] = dist + 1;
                q.add(new int[]{nr, nc});
            }
        }
    }
    return -1;
}
```

## Complexity
Time: `O(n^2)`
Space: `O(n^2)`

## Diagram
```mermaid
flowchart TD
  A[start] --> B[BFS expand]
  B --> C[reach end?]
```
