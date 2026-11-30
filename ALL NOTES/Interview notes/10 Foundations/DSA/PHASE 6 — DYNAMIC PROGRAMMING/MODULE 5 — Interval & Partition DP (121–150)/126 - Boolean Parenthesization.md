---
notion_page_id: 3f5db6aa-17a8-81dc-b798-cf00e1830efc
---
# 126 - Boolean Parenthesization

## Summary
Count number of ways to parenthesize boolean expression so it evaluates to true.

## DP State
`dpT[i][j]` = ways substring `i..j` is true.
`dpF[i][j]` = ways substring `i..j` is false.

## Transition
For each operator at `k`:
Combine left and right counts based on operator truth table.

## Java Skeleton
```java
int countWaysTrue(String exp) {
    int n = exp.length();
    int[][] T = new int[n][n];
    int[][] F = new int[n][n];
    for (int i = 0; i < n; i += 2) {
        T[i][i] = (exp.charAt(i) == 'T') ? 1 : 0;
        F[i][i] = (exp.charAt(i) == 'F') ? 1 : 0;
    }
    for (int len = 3; len <= n; len += 2) {
        for (int i = 0; i + len - 1 < n; i += 2) {
            int j = i + len - 1;
            for (int k = i+1; k < j; k += 2) {
                char op = exp.charAt(k);
                int lt = T[i][k-1], lf = F[i][k-1];
                int rt = T[k+1][j], rf = F[k+1][j];
                if (op == '&') {
                    T[i][j] += lt * rt;
                    F[i][j] += lt * rf + lf * rt + lf * rf;
                } else if (op == '|') {
                    T[i][j] += lt * rt + lt * rf + lf * rt;
                    F[i][j] += lf * rf;
                } else if (op == '^') {
                    T[i][j] += lt * rf + lf * rt;
                    F[i][j] += lt * rt + lf * rf;
                }
            }
        }
    }
    return T[0][n-1];
}
```

## Complexity
Time: `O(n^3)`
Space: `O(n^2)`

## Diagram
```mermaid
flowchart TD
  A[split by operator] --> B[combine truth tables]
```
