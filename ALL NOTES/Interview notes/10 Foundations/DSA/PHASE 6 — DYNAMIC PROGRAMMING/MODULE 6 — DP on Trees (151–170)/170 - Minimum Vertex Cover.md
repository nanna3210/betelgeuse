---
notion_page_id: 3f5db6aa-17a8-81fd-a814-ec0be075e566
---
# 170 - Tree DP: Minimum Vertex Cover

## Summary
Find minimum vertex cover in a tree (smallest set of nodes such that every edge touches at least one selected node).

## DP State
For each node:
- `take` = size if node is included.
- `skip` = size if node is excluded.

## Transition
`take = 1 + sum(min(child.take, child.skip))`
`skip = sum(child.take)`

## Java Skeleton
```java
int minVertexCover(TreeNode root) {
    int[] res = dfs(root);
    return Math.min(res[0], res[1]);
}

int[] dfs(TreeNode node) {
    if (node == null) return new int[]{0, 0};
    int[] L = dfs(node.left);
    int[] R = dfs(node.right);
    int take = 1 + Math.min(L[0], L[1]) + Math.min(R[0], R[1]);
    int skip = L[0] + R[0];
    return new int[]{take, skip};
}
```

## Complexity
Time: `O(n)`
Space: `O(h)`

## Diagram
```mermaid
flowchart TD
  A[take] --> B[1 + min(child)]
  C[skip] --> D[sum child.take]
```
