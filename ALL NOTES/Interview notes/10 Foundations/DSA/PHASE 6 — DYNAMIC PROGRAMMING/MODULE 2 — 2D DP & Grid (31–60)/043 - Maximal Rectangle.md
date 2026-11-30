# 043 - Maximal Rectangle

## Summary
Find the area of the largest rectangle containing only `1`s in a binary matrix.

## Key Idea
Treat each row as the base of a histogram. For each row, compute heights of consecutive 1s, then solve Largest Rectangle in Histogram.

## Steps
1. Maintain `heights[c]` for each column.
2. For each row:
   - Update heights: if cell is `1`, `heights[c]++` else reset to 0.
   - Compute max rectangle area in histogram using monotonic stack.
3. Track global max.

## Java Skeleton
```java
int maximalRectangle(char[][] matrix) {
    int m = matrix.length, n = matrix[0].length;
    int[] h = new int[n];
    int best = 0;
    for (int r = 0; r < m; r++) {
        for (int c = 0; c < n; c++) {
            h[c] = (matrix[r][c] == '1') ? h[c] + 1 : 0;
        }
        best = Math.max(best, largestRectangle(h));
    }
    return best;
}

int largestRectangle(int[] h) {
    int n = h.length;
    int best = 0;
    java.util.Stack<Integer> st = new java.util.Stack<>();
    for (int i = 0; i <= n; i++) {
        int cur = (i == n) ? 0 : h[i];
        while (!st.isEmpty() && cur < h[st.peek()]) {
            int height = h[st.pop()];
            int right = i;
            int left = st.isEmpty() ? -1 : st.peek();
            best = Math.max(best, height * (right - left - 1));
        }
        st.push(i);
    }
    return best;
}
```

## Complexity
Time: `O(m*n)`
Space: `O(n)`

## Diagram
```mermaid
flowchart TD
  A[Row as histogram] --> B[Monotonic stack]
  B --> C[max rectangle]
```
