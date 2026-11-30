---
notion_page_id: 3f5db6aa-17a8-81c8-8e33-e3a443d66225
---
# 156 - Distribute Coins in Binary Tree

## Summary
Each node has coins, you can move coins to parent/child. Find minimum moves to make every node have 1 coin.

## DP State
Return `balance = coins - 1 + leftBalance + rightBalance`.
Moves add `abs(leftBalance) + abs(rightBalance)`.

## Java Skeleton
```java
int distributeCoins(TreeNode root) {
    int[] moves = new int[1];
    dfs(root, moves);
    return moves[0];
}

int dfs(TreeNode node, int[] moves) {
    if (node == null) return 0;
    int L = dfs(node.left, moves);
    int R = dfs(node.right, moves);
    moves[0] += Math.abs(L) + Math.abs(R);
    return node.val - 1 + L + R;
}
```

## Complexity
Time: `O(n)`
Space: `O(h)`

## Diagram
```mermaid
flowchart TD
  A[balance] --> B[abs(L)+abs(R)]
  B --> C[moves]
```
