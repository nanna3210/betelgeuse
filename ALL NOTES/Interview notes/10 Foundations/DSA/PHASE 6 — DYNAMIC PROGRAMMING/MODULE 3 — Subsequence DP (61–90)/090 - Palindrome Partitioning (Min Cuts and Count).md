---
notion_page_id: 3f5db6aa-17a8-81ce-af54-fe642803d579
---
# 090 - Palindrome Partitioning (Min Cuts + Count)

## Summary
Given a string, compute:
1. Minimum cuts to partition into palindromes.
2. Number of palindrome partitions.

## Part A - Min Cuts
Same as Palindrome Partitioning II.

## Part B - Count Partitions
`count[i]` = number of palindrome partitions for prefix `s[0..i]`.
`count[i] = sum(count[j-1])` for all `j` where `s[j..i]` is palindrome.

## Java Skeleton (Count)
```java
long countPartitions(String s) {
    int n = s.length();
    boolean[][] pal = new boolean[n][n];
    for (int len = 1; len <= n; len++) {
        for (int i = 0; i + len - 1 < n; i++) {
            int j = i + len - 1;
            if (s.charAt(i) == s.charAt(j)) {
                pal[i][j] = (len <= 2) || pal[i+1][j-1];
            }
        }
    }
    long[] count = new long[n];
    for (int i = 0; i < n; i++) {
        long ways = 0;
        for (int j = 0; j <= i; j++) {
            if (pal[j][i]) {
                ways += (j == 0) ? 1 : count[j-1];
            }
        }
        count[i] = ways;
    }
    return count[n-1];
}
```

## Complexity
Time: `O(n^2)`
Space: `O(n^2)`

## Diagram
```mermaid
flowchart TD
  A[pal table] --> B[min cuts + count]
```
