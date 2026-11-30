---
notion_page_id: 3f5db6aa-17a8-8130-bafd-f85a71a55eaf
---
# 033 - Pacific Atlantic Water Flow

## Summary
Cells from which water can flow to both Pacific and Atlantic oceans.

## Core Idea
Reverse flow: do BFS/DFS from ocean borders to find cells that can reach each ocean.
Intersection gives answer.

## Java Skeleton
```java
List<List<Integer>> pacificAtlantic(int[][] heights) {
    int m = heights.length, n = heights[0].length;
    boolean[][] pac = new boolean[m][n];
    boolean[][] atl = new boolean[m][n];
    for (int r = 0; r < m; r++) { dfs(r, 0, pac, heights); dfs(r, n-1, atl, heights); }
    for (int c = 0; c < n; c++) { dfs(0, c, pac, heights); dfs(m-1, c, atl, heights); }
    List<List<Integer>> res = new ArrayList<>();
    for (int r = 0; r < m; r++) for (int c = 0; c < n; c++)
        if (pac[r][c] && atl[r][c]) res.add(Arrays.asList(r,c));
    return res;
}

void dfs(int r, int c, boolean[][] ocean, int[][] h) {
    int m = h.length, n = h[0].length;
    if (ocean[r][c]) return;
    ocean[r][c] = true;
    int[][] dirs = {{1,0},{-1,0},{0,1},{0,-1}};
    for (int[] d : dirs) {
        int nr = r+d[0], nc = c+d[1];
        if (nr>=0 && nr<m && nc>=0 && nc<n && h[nr][nc] >= h[r][c]) dfs(nr, nc, ocean, h);
    }
}
```

## Complexity
Time: `O(m*n)`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[ocean borders] --> B[reverse DFS]
  B --> C[intersection]
```
