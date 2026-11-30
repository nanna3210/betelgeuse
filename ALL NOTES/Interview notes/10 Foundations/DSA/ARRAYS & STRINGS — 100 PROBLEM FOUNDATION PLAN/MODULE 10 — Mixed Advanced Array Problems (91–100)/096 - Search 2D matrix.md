---
notion_page_id: 3f5db6aa-17a8-8188-964c-d958b8277e5f
---
# 096. Search 2D matrix

## Summary
Search for a target in a sorted 2D matrix.

## Pattern
Binary search treating matrix as flattened.

## Approach
Map mid index to row/col.

## Step-by-Step
1. Treat matrix as 1D of size m*n.
2. Binary search between 0 and m*n-1.
3. Convert mid to [mid/n][mid%n].

## Example
Input: matrix = [[1,3,5],[7,9,11]], target = 9
Output: true

## Code Skeleton (Java)
```java
boolean searchMatrix(int[][] matrix, int target) {
    int m = matrix.length, n = matrix[0].length;
    int l = 0, r = m * n - 1;
    while (l <= r) {
        int mid = l + (r - l) / 2;
        int val = matrix[mid / n][mid % n];
        if (val == target) return true;
        else if (val < target) l = mid + 1;
        else r = mid - 1;
    }
    return false;
}
```

## Complexity
- Time: O(log(m*n))
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Flatten index] --> B[Binary search]
  B --> C[Map to row/col]
  C --> D[Compare]
```
