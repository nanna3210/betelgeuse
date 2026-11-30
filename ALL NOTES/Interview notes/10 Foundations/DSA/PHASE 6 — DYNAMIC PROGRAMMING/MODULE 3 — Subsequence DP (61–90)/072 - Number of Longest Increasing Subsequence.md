---
notion_page_id: 3f5db6aa-17a8-8197-8f3b-fb3d8bcdf34d
---
# 072 - Number of Longest Increasing Subsequence

## Summary
Find how many LIS exist in the array.

## DP State
- `len[i]`: length of LIS ending at `i`.
- `cnt[i]`: number of LIS of that length ending at `i`.

## Transition
For each `j < i` with `a[j] < a[i]`:
- If `len[j] + 1 > len[i]`, update `len[i]` and set `cnt[i] = cnt[j]`.
- If `len[j] + 1 == len[i]`, add `cnt[j]` to `cnt[i]`.

## Answer
Sum of `cnt[i]` where `len[i]` is maximum.

## Java Skeleton
```java
int findNumberOfLIS(int[] a) {
    int n = a.length;
    int[] len = new int[n];
    int[] cnt = new int[n];
    java.util.Arrays.fill(len, 1);
    java.util.Arrays.fill(cnt, 1);

    int best = 1;
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < i; j++) {
            if (a[j] < a[i]) {
                if (len[j] + 1 > len[i]) {
                    len[i] = len[j] + 1;
                    cnt[i] = cnt[j];
                } else if (len[j] + 1 == len[i]) {
                    cnt[i] += cnt[j];
                }
            }
        }
        best = Math.max(best, len[i]);
    }

    int total = 0;
    for (int i = 0; i < n; i++) if (len[i] == best) total += cnt[i];
    return total;
}
```

## Complexity
Time: `O(n^2)`
Space: `O(n)`

## Diagram
```mermaid
flowchart TD
  A[len, cnt] --> B[update by comparisons]
  B --> C[sum counts of max len]
```
