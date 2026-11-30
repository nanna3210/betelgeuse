---
notion_page_id: 3f5db6aa-17a8-812a-9c43-c326d31bb8b6
---
# 058 - Max Sum Rectangle in 2D Matrix

## Summary
Find the maximum sum rectangle in a 2D matrix.

## Key Idea
Fix left and right columns, compress rows into 1D sums, then apply Kadane's algorithm.

## Steps
1. For each pair of columns (left, right), compute `rowSum`.
2. Apply Kadane on `rowSum` to find best vertical segment.
3. Track global max.

## Java Skeleton
```java
int maxSumRectangle(int[][] a) {
    int m = a.length, n = a[0].length;
    int best = Integer.MIN_VALUE;
    for (int left = 0; left < n; left++) {
        int[] rowSum = new int[m];
        for (int right = left; right < n; right++) {
            for (int r = 0; r < m; r++) rowSum[r] += a[r][right];
            best = Math.max(best, kadane(rowSum));
        }
    }
    return best;
}

int kadane(int[] arr) {
    int best = arr[0], cur = arr[0];
    for (int i = 1; i < arr.length; i++) {
        cur = Math.max(arr[i], cur + arr[i]);
        best = Math.max(best, cur);
    }
    return best;
}
```

## Complexity
Time: `O(n^2 * m)`
Space: `O(m)`

## Diagram
```mermaid
flowchart TD
  A[Fix left/right] --> B[Compress rows]
  B --> C[Kadane]
```
