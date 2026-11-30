---
notion_page_id: 3f5db6aa-17a8-8191-a4dc-e2529b0967fc
---
# 091. Rotate image (matrix)

## Summary
Rotate an n x n matrix 90 degrees clockwise in-place.

## Pattern
Transpose + reverse rows.

## Approach
Transpose the matrix, then reverse each row.

## Step-by-Step
1. Transpose matrix (swap [i][j] with [j][i]).
2. Reverse each row.

## Example
Input:
[ [1,2,3],
  [4,5,6],
  [7,8,9] ]
Output:
[ [7,4,1],
  [8,5,2],
  [9,6,3] ]

## Code Skeleton (Java)
```java
void rotate(int[][] matrix) {
    int n = matrix.length;
    for (int i = 0; i < n; i++) {
        for (int j = i; j < n; j++) {
            int tmp = matrix[i][j];
            matrix[i][j] = matrix[j][i];
            matrix[j][i] = tmp;
        }
    }
    for (int i = 0; i < n; i++) {
        int l = 0, r = n - 1;
        while (l < r) {
            int tmp = matrix[i][l];
            matrix[i][l] = matrix[i][r];
            matrix[i][r] = tmp;
            l++; r--;
        }
    }
}
```

## Complexity
- Time: O(n^2)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Transpose] --> B[Reverse rows]
  B --> C[Rotated matrix]
```
