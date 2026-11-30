---
notion_page_id: 3f5db6aa-17a8-81c8-8399-d61f77192591
---
# 154 - Longest Zigzag Path

## Summary
Longest path where direction alternates left-right-left...

## DP State
For each node, return:
- `leftLen`: longest zigzag starting by going left.
- `rightLen`: longest zigzag starting by going right.

## Transition
`leftLen = 1 + rightLen(left child)`
`rightLen = 1 + leftLen(right child)`

## Java Skeleton
```java
int longestZigZag(TreeNode root) {
    int[] best = new int[1];
    dfs(root, best);
    return best[0];
}

int[] dfs(TreeNode node, int[] best) {
    if (node == null) return new int[]{-1, -1};
    int[] L = dfs(node.left, best);
    int[] R = dfs(node.right, best);
    int leftLen = L[1] + 1;
    int rightLen = R[0] + 1;
    best[0] = Math.max(best[0], Math.max(leftLen, rightLen));
    return new int[]{leftLen, rightLen};
}
```

## Complexity
Time: `O(n)`
Space: `O(h)`

## Diagram
```mermaid
flowchart TD
  A[node] --> B[leftLen=1+right(left)]
  A --> C[rightLen=1+left(right)]
```
