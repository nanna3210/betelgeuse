---
notion_page_id: 3f5db6aa-17a8-8108-a7f3-fc8bfcaa084e
---
# 043 - Shortest Bridge

## Summary
Given two islands, find minimum number of 0s to flip to connect them.

## Core Idea
DFS to mark first island, then BFS expansion until reaching second.

## Java Skeleton
```java
int shortestBridge(int[][] grid) {
    int m = grid.length, n = grid[0].length;
    Deque<int[]> q = new ArrayDeque<>();
    boolean found = false;
    for (int r = 0; r < m && !found; r++) {
        for (int c = 0; c < n && !found; c++) {
            if (grid[r][c] == 1) { dfsMark(grid, r, c, q); found = true; }
        }
    }
    int[][] dirs = {{1,0},{-1,0},{0,1},{0,-1}};
    int steps = 0;
    while (!q.isEmpty()) {
        int size = q.size();
        for (int i = 0; i < size; i++) {
            int[] cur = q.poll();
            for (int[] d : dirs) {
                int nr = cur[0]+d[0], nc = cur[1]+d[1];
                if (nr<0||nr>=m||nc<0||nc>=n||grid[nr][nc]==2) continue;
                if (grid[nr][nc] == 1) return steps;
                grid[nr][nc] = 2;
                q.add(new int[]{nr,nc});
            }
        }
        steps++;
    }
    return -1;
}

void dfsMark(int[][] g, int r, int c, Deque<int[]> q) {
    int m=g.length, n=g[0].length;
    if (r<0||r>=m||c<0||c>=n||g[r][c]!=1) return;
    g[r][c]=2; q.add(new int[]{r,c});
    dfsMark(g, r+1,c,q); dfsMark(g, r-1,c,q); dfsMark(g, r,c+1,q); dfsMark(g, r,c-1,q);
}
```

## Complexity
Time: `O(m*n)`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[mark island 1] --> B[BFS expand]
  B --> C[reach island 2]
```
