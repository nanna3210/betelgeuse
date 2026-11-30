---
notion_page_id: 3f5db6aa-17a8-81a8-b2d2-ed24dbcfb329
---
# 159 - Count Complete Tree Nodes

## Summary
Count nodes in a complete binary tree faster than O(n).

## Key Idea
Compare left height and right height. If equal, it's perfect tree.

## DP State
Height function used to compute node count.

## Java Skeleton
```java
int countNodes(TreeNode root) {
    if (root == null) return 0;
    int lh = leftHeight(root);
    int rh = rightHeight(root);
    if (lh == rh) return (1 << lh) - 1;
    return 1 + countNodes(root.left) + countNodes(root.right);
}

int leftHeight(TreeNode node) {
    int h = 0;
    while (node != null) { h++; node = node.left; }
    return h;
}

int rightHeight(TreeNode node) {
    int h = 0;
    while (node != null) { h++; node = node.right; }
    return h;
}
```

## Complexity
Time: `O(log^2 n)`
Space: `O(log n)`

## Diagram
```mermaid
flowchart TD
  A[height compare] --> B[perfect tree?]
  B --> C[formula]
  B --> D[recurse]
```
