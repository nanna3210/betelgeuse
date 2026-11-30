---
notion_page_id: 3f5db6aa-17a8-81ff-a246-ee69df4ba5d7
---
# 031 - Rotten Oranges

## Summary
Given a grid of fresh (1) and rotten (2) oranges, each minute rotten spreads to 4-neighbors. Find minimum minutes to rot all.

## Core Idea
Multi-source BFS from all rotten oranges at once.

## Steps
1. Enqueue all rotten cells, count fresh.
2. BFS level by level; each level = 1 minute.
3. When fresh becomes 0, return minutes.

## Java Skeleton
```java
int orangesRotting(int[][] grid) {
    int m = grid.length, n = grid[0].length;
    Deque<int[]> q = new ArrayDeque<>();
    int fresh = 0;
    for (int r = 0; r < m; r++) for (int c = 0; c < n; c++) {
        if (grid[r][c] == 2) q.add(new int[]{r,c});
        if (grid[r][c] == 1) fresh++;
    }
    int minutes = 0;
    int[][] dirs = {{1,0},{-1,0},{0,1},{0,-1}};
    while (!q.isEmpty() && fresh > 0) {
        int size = q.size();
        for (int i = 0; i < size; i++) {
            int[] cur = q.poll();
            for (int[] d : dirs) {
                int nr = cur[0]+d[0], nc = cur[1]+d[1];
                if (nr>=0 && nr<m && nc>=0 && nc<n && grid[nr][nc]==1) {
                    grid[nr][nc]=2; fresh--; q.add(new int[]{nr,nc});
                }
            }
        }
        minutes++;
    }
    return fresh==0 ? minutes : -1;
}
```

## Complexity
Time: `O(m*n)`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[All rotten sources] --> B[Level BFS]
  B --> C[minutes]
```
