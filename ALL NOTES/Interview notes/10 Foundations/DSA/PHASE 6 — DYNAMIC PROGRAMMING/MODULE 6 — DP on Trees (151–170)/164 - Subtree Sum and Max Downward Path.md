---
notion_page_id: 3f5db6aa-17a8-8128-9b99-e63a6419d042
---
# 164 - Tree DP: Subtree Sum and Max Path

## Summary
Compute subtree sum for each node and maximum downward path sum.

## DP State
- `subSum` = sum of values in subtree.
- `downMax` = max sum from node downward.

## Transition
`subSum = val + left.subSum + right.subSum`
`downMax = val + max(0, left.downMax, right.downMax)`

## Java Skeleton
```java
int[] dfs(TreeNode node, java.util.Map<TreeNode,int[]> map) {
    if (node == null) return new int[]{0, Integer.MIN_VALUE};
    int[] L = dfs(node.left, map);
    int[] R = dfs(node.right, map);
    int sub = node.val + L[0] + R[0];
    int down = node.val + Math.max(0, Math.max(L[1], R[1]));
    int[] res = new int[]{sub, down};
    map.put(node, res);
    return res;
}
```

## Complexity
Time: `O(n)`
Space: `O(h)`

## Diagram
```mermaid
flowchart TD
  A[node] --> B[subSum]
  A --> C[downMax]
```
