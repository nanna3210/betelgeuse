---
notion_page_id: 3f5db6aa-17a8-8184-ab95-c5fb4e8ee3c1
---
# 162 - Maximum Independent Set in Tree

## Summary
Find maximum sum of node values such that no two selected nodes are adjacent.

## DP State
Return two values per node:
- `include` = max sum if node is selected.
- `exclude` = max sum if node is not selected.

## Transition
`include = node.val + left.exclude + right.exclude`
`exclude = max(left.include, left.exclude) + max(right.include, right.exclude)`

## Java Skeleton
```java
int maxIndependentSet(TreeNode root) {
    int[] res = dfs(root);
    return Math.max(res[0], res[1]);
}

int[] dfs(TreeNode node) {
    if (node == null) return new int[]{0,0};
    int[] L = dfs(node.left);
    int[] R = dfs(node.right);
    int include = node.val + L[1] + R[1];
    int exclude = Math.max(L[0], L[1]) + Math.max(R[0], R[1]);
    return new int[]{include, exclude};
}
```

## Complexity
Time: `O(n)`
Space: `O(h)`

## Diagram
```mermaid
flowchart TD
  A[include] --> B[val + left.exclude + right.exclude]
  C[exclude] --> D[max(left) + max(right)]
```
