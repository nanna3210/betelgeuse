---
notion_page_id: 3f5db6aa-17a8-8113-9d29-cacf8214ab79
---
# 158 - Largest BST Subtree

## Summary
Find size of largest subtree that is a BST.

## DP State
For each node, return:
- `isBST`
- `size`
- `minVal`
- `maxVal`

## Transition
If left and right are BST and `left.max < node.val < right.min`, then subtree is BST.
Else take max size from children.

## Java Skeleton
```java
int largestBSTSubtree(TreeNode root) {
    int[] best = new int[1];
    dfs(root, best);
    return best[0];
}

class Info {
    boolean isBST; int size; int min; int max;
    Info(boolean b,int s,int mi,int ma){isBST=b;size=s;min=mi;max=ma;}
}

Info dfs(TreeNode node, int[] best) {
    if (node == null) return new Info(true, 0, Integer.MAX_VALUE, Integer.MIN_VALUE);
    Info L = dfs(node.left, best);
    Info R = dfs(node.right, best);
    if (L.isBST && R.isBST && node.val > L.max && node.val < R.min) {
        int size = L.size + R.size + 1;
        best[0] = Math.max(best[0], size);
        return new Info(true, size, Math.min(L.min, node.val), Math.max(R.max, node.val));
    }
    best[0] = Math.max(best[0], Math.max(L.size, R.size));
    return new Info(false, Math.max(L.size, R.size), 0, 0);
}
```

## Complexity
Time: `O(n)`
Space: `O(h)`

## Diagram
```mermaid
flowchart TD
  A[node] --> B[collect left/right info]
  B --> C[validate BST]
```
