---
notion_page_id: 3f5db6aa-17a8-81fc-a840-cb724002c979
---
# 058 - Minimum Effort Path

## Summary
Find path minimizing maximum absolute height difference along path.

## Core Idea
Dijkstra where cost of path = max edge weight so far.

## Java Skeleton
```java
int minimumEffortPath(int[][] h) {
    int m = h.length, n = h[0].length;
    int[][] dist = new int[m][n];
    for (int[] row : dist) Arrays.fill(row, Integer.MAX_VALUE);
    PriorityQueue<int[]> pq = new PriorityQueue<>(Comparator.comparingInt(a -> a[0]));
    dist[0][0] = 0; pq.add(new int[]{0,0,0});
    int[][] dirs = {{1,0},{-1,0},{0,1},{0,-1}};
    while (!pq.isEmpty()) {
        int[] cur = pq.poll();
        int d=cur[0], r=cur[1], c=cur[2];
        if (r==m-1 && c==n-1) return d;
        if (d != dist[r][c]) continue;
        for (int[] dir : dirs) {
            int nr=r+dir[0], nc=c+dir[1];
            if (nr>=0&&nr<m&&nc>=0&&nc<n) {
                int nd = Math.max(d, Math.abs(h[nr][nc]-h[r][c]));
                if (nd < dist[nr][nc]) {
                    dist[nr][nc] = nd;
                    pq.add(new int[]{nd,nr,nc});
                }
            }
        }
    }
    return 0;
}
```

## Complexity
Time: `O(m*n log(m*n))`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[path] --> B[cost = max edge]
```
