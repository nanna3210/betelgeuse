---
notion_page_id: 3f5db6aa-17a8-8147-8118-dd43ac1d1005
---
# 153 - Diameter Optimized

## Summary
Find diameter (longest path) of a binary tree in O(n).

## DP State
`height(node)` = height from node down.

## Transition
Update diameter using `leftHeight + rightHeight` at each node.

## Java Skeleton
```java
int diameterOfBinaryTree(TreeNode root) {
    int[] best = new int[1];
    height(root, best);
    return best[0];
}

int height(TreeNode node, int[] best) {
    if (node == null) return 0;
    int L = height(node.left, best);
    int R = height(node.right, best);
    best[0] = Math.max(best[0], L + R);
    return 1 + Math.max(L, R);
}
```

## Complexity
Time: `O(n)`
Space: `O(h)`

## Diagram
```mermaid
flowchart TD
  A[node] --> B[height]
  B --> C[update diameter]
```
