---
notion_page_id: 3f5db6aa-17a8-81a7-82ba-e9f84a72e53f
---
# 166 - Tree DP: Maximum Product Split

## Summary
Split a tree into two subtrees by removing one edge. Maximize product of sums.

## DP State
Compute subtree sums. For each edge, product = sum * (total - sum).

## Java Skeleton
```java
long maxProduct(TreeNode root) {
    long total = sum(root);
    long[] best = new long[1];
    dfs(root, total, best);
    return best[0];
}

long sum(TreeNode node) {
    if (node == null) return 0;
    return node.val + sum(node.left) + sum(node.right);
}

long dfs(TreeNode node, long total, long[] best) {
    if (node == null) return 0;
    long s = node.val + dfs(node.left, total, best) + dfs(node.right, total, best);
    best[0] = Math.max(best[0], s * (total - s));
    return s;
}
```

## Complexity
Time: `O(n)`
Space: `O(h)`

## Diagram
```mermaid
flowchart TD
  A[subtree sum] --> B[product sum*(total-sum)]
```
