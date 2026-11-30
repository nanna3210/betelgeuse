---
notion_page_id: 3f5db6aa-17a8-8103-831d-ffb19b908931
---
# 152 - Binary Tree Maximum Path Sum

## Summary
Find maximum sum of any path in the tree (path can start and end anywhere).

## DP State
`gain(node)` = max gain starting at node and going down one side.

## Transition
`gain = node.val + max(0, leftGain, rightGain)`
Update global answer with `node.val + max(0,leftGain) + max(0,rightGain)`.

## Java Skeleton
```java
int maxPathSum(TreeNode root) {
    int[] best = new int[]{Integer.MIN_VALUE};
    dfs(root, best);
    return best[0];
}

int dfs(TreeNode node, int[] best) {
    if (node == null) return 0;
    int L = Math.max(0, dfs(node.left, best));
    int R = Math.max(0, dfs(node.right, best));
    best[0] = Math.max(best[0], node.val + L + R);
    return node.val + Math.max(L, R);
}
```

## Complexity
Time: `O(n)`
Space: `O(h)`

## Diagram
```mermaid
flowchart TD
  A[node] --> B[gain down]
  A --> C[update global]
```
