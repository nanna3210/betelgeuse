---
notion_page_id: 3f5db6aa-17a8-81ec-b5bb-e47e42d29486
---
# 090 - Swim in Rising Water

## Summary
Find minimum time to reach bottom-right when water level rises. You can enter a cell when time >= cell height.

## Core Idea
Dijkstra where path cost = max height along path.

## Java Skeleton
```java
int swimInWater(int[][] grid) {
    int n = grid.length;
    int[][] dist = new int[n][n];
    for (int[] row : dist) Arrays.fill(row, Integer.MAX_VALUE);
    PriorityQueue<int[]> pq = new PriorityQueue<>(Comparator.comparingInt(a -> a[0]));
    dist[0][0] = grid[0][0];
    pq.add(new int[]{dist[0][0],0,0});
    int[][] dirs = {{1,0},{-1,0},{0,1},{0,-1}};
    while (!pq.isEmpty()) {
        int[] cur = pq.poll();
        int t=cur[0], r=cur[1], c=cur[2];
        if (r==n-1 && c==n-1) return t;
        if (t != dist[r][c]) continue;
        for (int[] d : dirs) {
            int nr=r+d[0], nc=c+d[1];
            if (nr>=0&&nr<n&&nc>=0&&nc<n) {
                int nt = Math.max(t, grid[nr][nc]);
                if (nt < dist[nr][nc]) {
                    dist[nr][nc] = nt;
                    pq.add(new int[]{nt,nr,nc});
                }
            }
        }
    }
    return -1;
}
```

## Complexity
Time: `O(n^2 log n)`
Space: `O(n^2)`

## Diagram
```mermaid
flowchart TD
  A[path] --> B[max height cost]
```
