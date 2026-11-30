---
notion_page_id: 3f5db6aa-17a8-817d-9383-c98e5a75a38f
---
# 044 - Largest 1-Bordered Square

## Summary
Find the largest square with all 1s on its border (inside can be anything).

## Key Idea
Precompute horizontal and vertical consecutive 1s to quickly verify borders.

## DP State
`right[r][c]` = number of consecutive 1s to the right from `(r,c)`.
`down[r][c]` = number of consecutive 1s downward from `(r,c)`.

## Check
A square of size `k` with top-left `(r,c)` is valid if:
- `right[r][c] >= k` (top border)
- `down[r][c] >= k` (left border)
- `right[r+k-1][c] >= k` (bottom border)
- `down[r][c+k-1] >= k` (right border)

## Steps
1. Fill `right` and `down` from bottom-right.
2. Try larger sizes first to break early.

## Java Skeleton
```java
int largest1BorderedSquare(int[][] grid) {
    int m = grid.length, n = grid[0].length;
    int[][] right = new int[m][n];
    int[][] down = new int[m][n];
    for (int r = m-1; r >= 0; r--) {
        for (int c = n-1; c >= 0; c--) {
            if (grid[r][c] == 1) {
                right[r][c] = 1 + (c+1 < n ? right[r][c+1] : 0);
                down[r][c] = 1 + (r+1 < m ? down[r+1][c] : 0);
            }
        }
    }
    int max = 0;
    for (int r = 0; r < m; r++) {
        for (int c = 0; c < n; c++) {
            int maxSize = Math.min(m - r, n - c);
            for (int k = maxSize; k > max; k--) {
                if (right[r][c] >= k && down[r][c] >= k &&
                    right[r+k-1][c] >= k && down[r][c+k-1] >= k) {
                    max = k;
                    break;
                }
            }
        }
    }
    return max * max;
}
```

## Complexity
Time: `O(m*n*min(m,n))` worst case.
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[top-left] --> B[check 4 borders]
  B --> C[valid square]
```
