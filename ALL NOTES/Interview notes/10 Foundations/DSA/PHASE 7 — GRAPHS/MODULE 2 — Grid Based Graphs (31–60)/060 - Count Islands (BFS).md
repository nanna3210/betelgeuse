---
notion_page_id: 3f5db6aa-17a8-8194-a7a8-eceac26283d7
---
# 060 - Count Islands (BFS Only)

## Summary
Count islands using BFS only (no DFS).

## Core Idea
BFS from each unvisited land cell.

## Java Skeleton
```java
int numIslandsBFS(char[][] grid) {
    int m = grid.length, n = grid[0].length;
    int count = 0;
    int[][] dirs = {{1,0},{-1,0},{0,1},{0,-1}};
    for (int r = 0; r < m; r++) {
        for (int c = 0; c < n; c++) {
            if (grid[r][c] == '1') {
                count++;
                Deque<int[]> q = new ArrayDeque<>();
                q.add(new int[]{r,c});
                grid[r][c] = '0';
                while (!q.isEmpty()) {
                    int[] cur = q.poll();
                    for (int[] d : dirs) {
                        int nr=cur[0]+d[0], nc=cur[1]+d[1];
                        if (nr>=0&&nr<m&&nc>=0&&nc<n && grid[nr][nc]=='1') {
                            grid[nr][nc]='0'; q.add(new int[]{nr,nc});
                        }
                    }
                }
            }
        }
    }
    return count;
}
```

## Complexity
Time: `O(m*n)`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[land] --> B[BFS flood]
```
