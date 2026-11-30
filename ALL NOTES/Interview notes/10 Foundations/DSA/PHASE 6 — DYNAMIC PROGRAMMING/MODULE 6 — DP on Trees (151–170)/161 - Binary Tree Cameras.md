---
notion_page_id: 3f5db6aa-17a8-8182-a812-f3550532a314
---
# 161 - Binary Tree Cameras

## Summary
Place minimum cameras so every node is monitored. A camera covers parent, itself, and children.

## DP State
For each node, return 3 states:
- 0 = has camera
- 1 = covered (no camera)
- 2 = needs coverage

## Transition
If any child is 2 → place camera here (state 0).
If any child is 0 → this node covered (state 1).
Else → needs coverage (state 2).

## Java Skeleton
```java
int minCameraCover(TreeNode root) {
    int[] res = new int[1];
    int state = dfs(root, res);
    if (state == 2) res[0]++;
    return res[0];
}

int dfs(TreeNode node, int[] res) {
    if (node == null) return 1; // null considered covered
    int L = dfs(node.left, res);
    int R = dfs(node.right, res);
    if (L == 2 || R == 2) { res[0]++; return 0; }
    if (L == 0 || R == 0) return 1;
    return 2;
}
```

## Complexity
Time: `O(n)`
Space: `O(h)`

## Diagram
```mermaid
flowchart TD
  A[child needs?] --> B[place camera]
  C[child has camera] --> D[covered]
  E[else] --> F[needs coverage]
```
