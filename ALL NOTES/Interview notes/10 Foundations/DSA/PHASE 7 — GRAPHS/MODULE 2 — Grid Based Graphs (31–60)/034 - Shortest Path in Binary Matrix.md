---
notion_page_id: 3f5db6aa-17a8-8129-9ecf-d06e9109ca44
---
# 034 - Shortest Path in Binary Matrix

## Summary
Find shortest path from top-left to bottom-right in binary matrix (0 = open, 1 = blocked) with 8-direction moves.

## Core Idea
BFS on grid with 8 directions.

## Java Skeleton
```java
int shortestPathBinaryMatrix(int[][] grid) {
    int n = grid.length;
    if (grid[0][0] == 1 || grid[n-1][n-1] == 1) return -1;
    int[][] dirs = {{1,0},{-1,0},{0,1},{0,-1},{1,1},{1,-1},{-1,1},{-1,-1}};
    Deque<int[]> q = new ArrayDeque<>();
    q.add(new int[]{0,0});
    grid[0][0] = 1; // distance
    while (!q.isEmpty()) {
        int[] cur = q.poll();
        int r = cur[0], c = cur[1];
        int dist = grid[r][c];
        if (r == n-1 && c == n-1) return dist;
        for (int[] d : dirs) {
            int nr = r+d[0], nc = c+d[1];
            if (nr>=0 && nr<n && nc>=0 && nc<n && grid[nr][nc]==0) {
                grid[nr][nc] = dist + 1;
                q.add(new int[]{nr,nc});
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
  A[start] --> B[BFS 8-dir]
```
