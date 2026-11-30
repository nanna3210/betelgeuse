---
notion_page_id: 3f5db6aa-17a8-81ca-b41a-d53e7a9e7c19
---
# 051 - Minimum Time to Reach All Cells (Multi-Source BFS)

## Summary
Given a grid with multiple sources, find minimum time to reach all cells (like multi-source flood).

## Core Idea
Multi-source BFS from all sources at once. The last level is the answer.

## Java Skeleton
```java
int timeToFill(int[][] grid) {
    int m = grid.length, n = grid[0].length;
    Deque<int[]> q = new ArrayDeque<>();
    int empty = 0;
    for (int r = 0; r < m; r++) for (int c = 0; c < n; c++) {
        if (grid[r][c] == 2) q.add(new int[]{r,c});
        if (grid[r][c] == 0) empty++;
    }
    int time = 0;
    int[][] dirs = {{1,0},{-1,0},{0,1},{0,-1}};
    while (!q.isEmpty() && empty > 0) {
        int size = q.size();
        for (int i = 0; i < size; i++) {
            int[] cur = q.poll();
            for (int[] d : dirs) {
                int nr = cur[0]+d[0], nc = cur[1]+d[1];
                if (nr>=0&&nr<m&&nc>=0&&nc<n && grid[nr][nc]==0) {
                    grid[nr][nc] = 2; empty--; q.add(new int[]{nr,nc});
                }
            }
        }
        time++;
    }
    return empty==0 ? time : -1;
}
```

## Complexity
Time: `O(m*n)`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[all sources] --> B[level BFS]
```
