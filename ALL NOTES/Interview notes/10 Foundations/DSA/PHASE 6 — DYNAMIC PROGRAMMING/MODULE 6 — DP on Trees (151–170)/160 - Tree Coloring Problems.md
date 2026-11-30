---
notion_page_id: 3f5db6aa-17a8-8177-9de4-f566c9179aa7
---
# 160 - Tree Coloring Problems

## Summary
Color tree with 2 colors (or k colors) under constraints (no adjacent same color) and count valid colorings.

## DP State
`dp[node][color]` = number of ways to color subtree if node uses `color`.

## Transition
For each child, multiply by sum of ways using other colors.

## Java Skeleton (2 colors)
```java
long countColorings(TreeNode root) {
    long[] res = dfs(root);
    return res[0] + res[1];
}

long[] dfs(TreeNode node) {
    if (node == null) return new long[]{1,1};
    long[] L = dfs(node.left);
    long[] R = dfs(node.right);
    long color0 = L[1] * R[1];
    long color1 = L[0] * R[0];
    return new long[]{color0, color1};
}
```

## Complexity
Time: `O(n)`
Space: `O(h)`

## Diagram
```mermaid
flowchart TD
  A[color at node] --> B[child must be other color]
```
