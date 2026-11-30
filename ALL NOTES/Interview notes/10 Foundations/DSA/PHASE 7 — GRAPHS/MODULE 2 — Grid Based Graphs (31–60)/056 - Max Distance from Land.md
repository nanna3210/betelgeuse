---
notion_page_id: 3f5db6aa-17a8-810d-a797-eed09b048285
---
# 056 - Max Distance from Land

## Summary
Find the farthest water cell from any land (multi-source BFS from land).

## Core Idea
Start BFS from all land cells. Last level gives max distance.

## Java Skeleton
```java
int maxDistance(int[][] grid) {
    int n = grid.length;
    Deque<int[]> q = new ArrayDeque<>();
    for (int r=0;r<n;r++) for (int c=0;c<n;c++) if (grid[r][c]==1) q.add(new int[]{r,c});
    if (q.isEmpty() || q.size() == n*n) return -1;
    int dist = -1;
    int[][] dirs = {{1,0},{-1,0},{0,1},{0,-1}};
    while (!q.isEmpty()) {
        int size = q.size();
        for (int i = 0; i < size; i++) {
            int[] cur = q.poll();
            for (int[] d : dirs) {
                int nr=cur[0]+d[0], nc=cur[1]+d[1];
                if (nr>=0&&nr<n&&nc>=0&&nc<n && grid[nr][nc]==0) {
                    grid[nr][nc]=1; q.add(new int[]{nr,nc});
                }
            }
        }
        dist++;
    }
    return dist;
}
```

## Complexity
Time: `O(n^2)`
Space: `O(n^2)`

## Diagram
```mermaid
flowchart TD
  A[lands] --> B[expand BFS]
```
