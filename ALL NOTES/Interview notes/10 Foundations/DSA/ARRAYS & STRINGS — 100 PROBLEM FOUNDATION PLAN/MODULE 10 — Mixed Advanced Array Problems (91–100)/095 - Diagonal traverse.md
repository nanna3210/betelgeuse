---
notion_page_id: 3f5db6aa-17a8-814a-86a8-e1a6c954c8aa
---
# 095. Diagonal traverse

## Summary
Return elements of a matrix in diagonal order.

## Pattern
Diagonal grouping.

## Approach
Elements with same (i+j) belong to same diagonal. Reverse every other diagonal.

## Step-by-Step
1. For each cell, group by (i+j).
2. Reverse even diagonals.
3. Append all diagonals in order.

## Example
Input:
[ [1,2,3],
  [4,5,6],
  [7,8,9] ]
Output: [1,2,4,7,5,3,6,8,9]

## Code Skeleton (Java)
```java
int[] findDiagonalOrder(int[][] mat) {
    int m = mat.length, n = mat[0].length;
    List<List<Integer>> diags = new ArrayList<>();
    for (int i = 0; i < m; i++) {
        for (int j = 0; j < n; j++) {
            int d = i + j;
            while (diags.size() <= d) diags.add(new ArrayList<>());
            diags.get(d).add(mat[i][j]);
        }
    }
    int[] res = new int[m * n];
    int idx = 0;
    for (int d = 0; d < diags.size(); d++) {
        List<Integer> list = diags.get(d);
        if (d % 2 == 0) Collections.reverse(list);
        for (int val : list) res[idx++] = val;
    }
    return res;
}
```

## Complexity
- Time: O(m*n)
- Space: O(m*n)

## Diagram
```mermaid
flowchart LR
  A[Group by i+j] --> B[Reverse alternate]
  B --> C[Append in order]
```
