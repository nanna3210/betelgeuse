---
notion_page_id: 3f5db6aa-17a8-81f9-8055-fbb5174eec97
---
# 039 - Island Perimeter

## Summary
Compute perimeter of island in grid.

## Core Idea
For each land cell, add 4 edges and subtract neighbors.

## Java Skeleton
```java
int islandPerimeter(int[][] grid) {
    int m = grid.length, n = grid[0].length;
    int per = 0;
    for (int r = 0; r < m; r++) {
        for (int c = 0; c < n; c++) {
            if (grid[r][c] == 1) {
                per += 4;
                if (r > 0 && grid[r-1][c] == 1) per -= 2;
                if (c > 0 && grid[r][c-1] == 1) per -= 2;
            }
        }
    }
    return per;
}
```

## Complexity
Time: `O(m*n)`
Space: `O(1)`

## Diagram
```mermaid
flowchart TD
  A[cell] --> B[+4 edges]
  B --> C[-2 per neighbor]
```
