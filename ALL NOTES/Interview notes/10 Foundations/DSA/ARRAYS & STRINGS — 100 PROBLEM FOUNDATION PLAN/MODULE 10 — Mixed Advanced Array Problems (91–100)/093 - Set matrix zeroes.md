---
notion_page_id: 3f5db6aa-17a8-8198-ac4c-d8bbe3ba67be
---
# 093. Set matrix zeroes

## Summary
If an element is 0, set its entire row and column to 0.

## Pattern
Use first row/column as markers.

## Approach
Mark rows/cols to zero, then apply.

## Step-by-Step
1. Use first row and column to store markers.
2. Mark rows and cols when a zero is found.
3. Zero out based on markers.
4. Handle first row/col separately.

## Example
Input:
[ [1,1,1],
  [1,0,1],
  [1,1,1] ]
Output:
[ [1,0,1],
  [0,0,0],
  [1,0,1] ]

## Code Skeleton (Java)
```java
void setZeroes(int[][] matrix) {
    int m = matrix.length, n = matrix[0].length;
    boolean firstRow = false, firstCol = false;
    for (int i = 0; i < m; i++) if (matrix[i][0] == 0) firstCol = true;
    for (int j = 0; j < n; j++) if (matrix[0][j] == 0) firstRow = true;
    for (int i = 1; i < m; i++) {
        for (int j = 1; j < n; j++) {
            if (matrix[i][j] == 0) { matrix[i][0] = 0; matrix[0][j] = 0; }
        }
    }
    for (int i = 1; i < m; i++) {
        for (int j = 1; j < n; j++) {
            if (matrix[i][0] == 0 || matrix[0][j] == 0) matrix[i][j] = 0;
        }
    }
    if (firstRow) for (int j = 0; j < n; j++) matrix[0][j] = 0;
    if (firstCol) for (int i = 0; i < m; i++) matrix[i][0] = 0;
}
```

## Complexity
- Time: O(m*n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Mark rows/cols] --> B[Zero based on markers]
  B --> C[Fix first row/col]
```
