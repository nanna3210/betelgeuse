---
notion_page_id: 3f5db6aa-17a8-81ab-a635-ca193d46cea6
---
# 071 - Longest Bitonic Subsequence

## Summary
Find the longest subsequence that first increases and then decreases (bitonic).

## Key Idea
Compute:
- `LIS[i]`: longest increasing subsequence ending at `i`.
- `LDS[i]`: longest decreasing subsequence starting at `i`.
Answer is `max(LIS[i] + LDS[i] - 1)`.

## DP State
`LIS[i]` and `LDS[i]`.

## Transition
For LIS (left to right):
If `a[j] < a[i]`, `LIS[i] = max(LIS[i], LIS[j] + 1)`.
For LDS (right to left):
If `a[j] < a[i]`, `LDS[i] = max(LDS[i], LDS[j] + 1)`.

## Java Skeleton
```java
int longestBitonic(int[] a) {
    int n = a.length;
    int[] lis = new int[n];
    int[] lds = new int[n];
    java.util.Arrays.fill(lis, 1);
    java.util.Arrays.fill(lds, 1);

    for (int i = 0; i < n; i++) {
        for (int j = 0; j < i; j++) {
            if (a[j] < a[i]) lis[i] = Math.max(lis[i], lis[j] + 1);
        }
    }
    for (int i = n-1; i >= 0; i--) {
        for (int j = n-1; j > i; j--) {
            if (a[j] < a[i]) lds[i] = Math.max(lds[i], lds[j] + 1);
        }
    }

    int best = 0;
    for (int i = 0; i < n; i++) best = Math.max(best, lis[i] + lds[i] - 1);
    return best;
}
```

## Complexity
Time: `O(n^2)`
Space: `O(n)`

## Diagram
```mermaid
flowchart TD
  A[LIS[i]] --> C[combine]
  B[LDS[i]] --> C
  C --> D[max]
```
