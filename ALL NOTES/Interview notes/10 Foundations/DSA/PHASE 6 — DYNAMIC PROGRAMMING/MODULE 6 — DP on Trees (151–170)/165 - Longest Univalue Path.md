---
notion_page_id: 3f5db6aa-17a8-8102-a799-e4c1119ecbb7
---
# 165 - Tree DP: Longest Path with Same Value

## Summary
Find length of longest path where every node has the same value.

## DP State
`len(node)` = longest same-value path downward starting at node.

## Transition
If child value equals node value, extend.
Update global answer using left+right.

## Java Skeleton
```java
int longestUnivaluePath(TreeNode root) {
    int[] best = new int[1];
    dfs(root, best);
    return best[0];
}

int dfs(TreeNode node, int[] best) {
    if (node == null) return 0;
    int L = dfs(node.left, best);
    int R = dfs(node.right, best);
    int left = 0, right = 0;
    if (node.left != null && node.left.val == node.val) left = L + 1;
    if (node.right != null && node.right.val == node.val) right = R + 1;
    best[0] = Math.max(best[0], left + right);
    return Math.max(left, right);
}
```

## Complexity
Time: `O(n)`
Space: `O(h)`

## Diagram
```mermaid
flowchart TD
  A[node] --> B[extend if same value]
  B --> C[update global]
```
