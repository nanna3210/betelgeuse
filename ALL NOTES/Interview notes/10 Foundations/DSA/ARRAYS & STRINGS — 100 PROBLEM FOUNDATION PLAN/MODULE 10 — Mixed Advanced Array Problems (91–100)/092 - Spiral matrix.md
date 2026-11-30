---
notion_page_id: 3f5db6aa-17a8-818c-b1f7-e3262077ae6a
---
# 092. Spiral matrix

## Summary
Return all elements of a matrix in spiral order.

## Pattern
Layer-by-layer traversal.

## Approach
Keep top, bottom, left, right boundaries and shrink them.

## Step-by-Step
1. Move left to right on top row.
2. Move top to bottom on right column.
3. Move right to left on bottom row.
4. Move bottom to top on left column.
5. Shrink boundaries and repeat.

## Example
Input:
[ [1,2,3],
  [4,5,6],
  [7,8,9] ]
Output: [1,2,3,6,9,8,7,4,5]

## Code Skeleton (Java)
```java
List<Integer> spiralOrder(int[][] matrix) {
    List<Integer> res = new ArrayList<>();
    int top = 0, bottom = matrix.length - 1;
    int left = 0, right = matrix[0].length - 1;
    while (top <= bottom && left <= right) {
        for (int j = left; j <= right; j++) res.add(matrix[top][j]);
        top++;
        for (int i = top; i <= bottom; i++) res.add(matrix[i][right]);
        right--;
        if (top <= bottom) {
            for (int j = right; j >= left; j--) res.add(matrix[bottom][j]);
            bottom--;
        }
        if (left <= right) {
            for (int i = bottom; i >= top; i--) res.add(matrix[i][left]);
            left++;
        }
    }
    return res;
}
```

## Complexity
- Time: O(m*n)
- Space: O(1) extra

## Diagram
```mermaid
flowchart LR
  A[Top row] --> B[Right column]
  B --> C[Bottom row]
  C --> D[Left column]
  D --> A
```
