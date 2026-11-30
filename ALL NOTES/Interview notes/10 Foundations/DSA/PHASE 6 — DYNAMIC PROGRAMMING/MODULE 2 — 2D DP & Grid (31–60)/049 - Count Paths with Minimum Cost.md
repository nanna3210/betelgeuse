---
notion_page_id: 3f5db6aa-17a8-8125-916b-dd466b5598c0
---
# 049 - Count Paths with Minimum Cost

## Summary
Given a grid of non-negative costs, count how many minimum-cost paths exist from top-left to bottom-right.

## DP State
`cost[r][c]` = minimum cost to reach `(r,c)`
`ways[r][c]` = number of ways to reach `(r,c)` with that minimum cost.

## Transition
From top and left:
- If `newCost < cost[r][c]`, update cost and copy ways.
- If `newCost == cost[r][c]`, add ways.

## Steps
1. Initialize (0,0).
2. Fill row by row.
3. Answer is `ways[m-1][n-1]`.

## Java Skeleton
```java
long countMinCostPaths(int[][] grid) {
    int m = grid.length, n = grid[0].length;
    int[][] cost = new int[m][n];
    long[][] ways = new long[m][n];
    cost[0][0] = grid[0][0];
    ways[0][0] = 1;

    for (int r = 0; r < m; r++) {
        for (int c = 0; c < n; c++) {
            if (r == 0 && c == 0) continue;
            cost[r][c] = Integer.MAX_VALUE;
            if (r > 0) {
                int newCost = cost[r-1][c] + grid[r][c];
                if (newCost < cost[r][c]) { cost[r][c] = newCost; ways[r][c] = ways[r-1][c]; }
                else if (newCost == cost[r][c]) { ways[r][c] += ways[r-1][c]; }
            }
            if (c > 0) {
                int newCost = cost[r][c-1] + grid[r][c];
                if (newCost < cost[r][c]) { cost[r][c] = newCost; ways[r][c] = ways[r][c-1]; }
                else if (newCost == cost[r][c]) { ways[r][c] += ways[r][c-1]; }
            }
        }
    }
    return ways[m-1][n-1];
}
```

## Complexity
Time: `O(m*n)`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[top] --> C[min cost]
  B[left] --> C
  C --> D[ways update]
```
