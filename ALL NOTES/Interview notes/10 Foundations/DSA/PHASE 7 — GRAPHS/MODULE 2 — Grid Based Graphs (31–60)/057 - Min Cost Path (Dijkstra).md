---
notion_page_id: 3f5db6aa-17a8-8129-8bfc-f92347bc5d96
---
# 057 - Minimum Cost Path in Grid (Dijkstra)

## Summary
Grid with weights; find minimum cost path from start to end.

## Core Idea
Dijkstra on grid.

## Java Skeleton
```java
int minCost(int[][] grid) {
    int m = grid.length, n = grid[0].length;
    int[][] dist = new int[m][n];
    for (int[] row : dist) Arrays.fill(row, Integer.MAX_VALUE);
    PriorityQueue<int[]> pq = new PriorityQueue<>(Comparator.comparingInt(a -> a[0]));
    dist[0][0] = grid[0][0];
    pq.add(new int[]{dist[0][0],0,0});
    int[][] dirs = {{1,0},{-1,0},{0,1},{0,-1}};
    while (!pq.isEmpty()) {
        int[] cur = pq.poll();
        int d=cur[0], r=cur[1], c=cur[2];
        if (d != dist[r][c]) continue;
        for (int[] dir : dirs) {
            int nr=r+dir[0], nc=c+dir[1];
            if (nr>=0&&nr<m&&nc>=0&&nc<n) {
                int nd = d + grid[nr][nc];
                if (nd < dist[nr][nc]) {
                    dist[nr][nc] = nd;
                    pq.add(new int[]{nd,nr,nc});
                }
            }
        }
    }
    return dist[m-1][n-1];
}
```

## Complexity
Time: `O(m*n log(m*n))`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[grid nodes] --> B[Dijkstra]
```
