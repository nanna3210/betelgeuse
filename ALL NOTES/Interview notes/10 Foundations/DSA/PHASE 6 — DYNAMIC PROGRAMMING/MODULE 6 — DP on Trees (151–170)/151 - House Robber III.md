---
notion_page_id: 3f5db6aa-17a8-8145-b619-d8d0b0ea922a
---
# 151 - House Robber III

## Summary
Maximize money from a binary tree where you cannot rob directly-connected nodes.

## DP State
For each node, return two values:
- `rob` = max if we rob this node.
- `skip` = max if we skip this node.

## Transition
`rob = node.val + left.skip + right.skip`
`skip = max(left.rob, left.skip) + max(right.rob, right.skip)`

## Java Skeleton
```java
int rob(TreeNode root) {
    int[] res = dfs(root);
    return Math.max(res[0], res[1]);
}

int[] dfs(TreeNode node) {
    if (node == null) return new int[]{0, 0};
    int[] L = dfs(node.left);
    int[] R = dfs(node.right);
    int rob = node.val + L[1] + R[1];
    int skip = Math.max(L[0], L[1]) + Math.max(R[0], R[1]);
    return new int[]{rob, skip};
}
```

## Complexity
Time: `O(n)`
Space: `O(h)`

## Diagram
```mermaid
flowchart TD
  A[node] --> B[rob = val + L.skip + R.skip]
  A --> C[skip = max(L) + max(R)]
```
