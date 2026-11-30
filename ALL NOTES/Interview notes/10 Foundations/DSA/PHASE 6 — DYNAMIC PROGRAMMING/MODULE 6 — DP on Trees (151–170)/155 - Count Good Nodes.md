---
notion_page_id: 3f5db6aa-17a8-81cf-91bc-e6805ff7cf7b
---
# 155 - Count Good Nodes

## Summary
Count nodes that are not smaller than any node on path from root.

## DP State
Carry current max on path.

## Transition
If `node.val >= maxSoFar`, count it and update max.

## Java Skeleton
```java
int goodNodes(TreeNode root) {
    return dfs(root, Integer.MIN_VALUE);
}

int dfs(TreeNode node, int max) {
    if (node == null) return 0;
    int good = node.val >= max ? 1 : 0;
    int newMax = Math.max(max, node.val);
    return good + dfs(node.left, newMax) + dfs(node.right, newMax);
}
```

## Complexity
Time: `O(n)`
Space: `O(h)`

## Diagram
```mermaid
flowchart TD
  A[maxSoFar] --> B[compare node]
  B --> C[count if good]
```
