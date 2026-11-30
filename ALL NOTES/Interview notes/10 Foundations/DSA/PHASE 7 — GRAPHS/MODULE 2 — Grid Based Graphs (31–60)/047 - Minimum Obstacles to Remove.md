---
notion_page_id: 3f5db6aa-17a8-815f-bab2-fd0db0555d17
---
# 047 - Minimum Obstacles to Remove

## Summary
Grid with 0/1 obstacles. Find minimum obstacles to remove from start to end.

## Core Idea
0-1 BFS (edges with weight 0 or 1).

## Java Skeleton
```java
int minimumObstacles(int[][] grid) {
    int m = grid.length, n = grid[0].length;
    int[][] dist = new int[m][n];
    for (int[] row : dist) Arrays.fill(row, Integer.MAX_VALUE);
    Deque<int[]> dq = new ArrayDeque<>();
    dq.addFirst(new int[]{0,0});
    dist[0][0] = 0;
    int[][] dirs = {{1,0},{-1,0},{0,1},{0,-1}};
    while (!dq.isEmpty()) {
        int[] cur = dq.pollFirst();
        int r=cur[0], c=cur[1];
        for (int[] d : dirs) {
            int nr=r+d[0], nc=c+d[1];
            if (nr<0||nr>=m||nc<0||nc>=n) continue;
            int w = grid[nr][nc];
            if (dist[nr][nc] > dist[r][c] + w) {
                dist[nr][nc] = dist[r][c] + w;
                if (w == 0) dq.addFirst(new int[]{nr,nc}); else dq.addLast(new int[]{nr,nc});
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
  A[0-1 BFS] --> B[min obstacles]
```
