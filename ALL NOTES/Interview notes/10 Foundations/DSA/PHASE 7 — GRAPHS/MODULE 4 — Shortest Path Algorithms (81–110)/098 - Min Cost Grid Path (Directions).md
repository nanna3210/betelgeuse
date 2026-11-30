---
notion_page_id: 3f5db6aa-17a8-817e-ad05-ebf81e69b12a
---
# 098 - Minimum Cost Grid Path with Directions

## Summary
Grid has preferred direction arrows. Moving in preferred direction costs 0, else 1. Find min cost to reach end.

## Core Idea
0-1 BFS.

## Java Skeleton
```java
int minCost(int[][] grid) {
    int m=grid.length, n=grid[0].length;
    int[][] dist = new int[m][n];
    for (int[] row : dist) Arrays.fill(row, Integer.MAX_VALUE);
    int[][] dirs = {{0,1},{0,-1},{1,0},{-1,0}};
    Deque<int[]> dq = new ArrayDeque<>();
    dq.addFirst(new int[]{0,0}); dist[0][0]=0;
    while (!dq.isEmpty()) {
        int[] cur = dq.pollFirst();
        int r=cur[0], c=cur[1];
        for (int i=0;i<4;i++) {
            int nr=r+dirs[i][0], nc=c+dirs[i][1];
            if (nr<0||nr>=m||nc<0||nc>=n) continue;
            int w = (grid[r][c] == i+1) ? 0 : 1;
            if (dist[nr][nc] > dist[r][c] + w) {
                dist[nr][nc] = dist[r][c] + w;
                if (w==0) dq.addFirst(new int[]{nr,nc}); else dq.addLast(new int[]{nr,nc});
            }
        }
    }
    return dist[m-1][n-1];
}
```

## Complexity
Time: `O(m*n)`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[0-1 BFS] --> B[min cost]
```
