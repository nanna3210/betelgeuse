---
notion_page_id: 3f5db6aa-17a8-8191-b439-e594bfd4b28c
---
# 157 - Path Sum Variations

## Summary
Count number of paths that sum to target (can start/end anywhere, downwards).

## Key Idea
Use prefix sums with hashmap on DFS path.

## DP State
`prefixSum -> count` for current root-to-node path.

## Transition
At node with sum `cur`, number of paths ending here = `map[cur - target]`.

## Java Skeleton
```java
int pathSum(TreeNode root, int target) {
    java.util.Map<Long, Integer> map = new java.util.HashMap<>();
    map.put(0L, 1);
    return dfs(root, 0L, target, map);
}

int dfs(TreeNode node, long sum, int target, java.util.Map<Long,Integer> map) {
    if (node == null) return 0;
    sum += node.val;
    int count = map.getOrDefault(sum - target, 0);
    map.put(sum, map.getOrDefault(sum, 0) + 1);
    count += dfs(node.left, sum, target, map);
    count += dfs(node.right, sum, target, map);
    map.put(sum, map.get(sum) - 1);
    return count;
}
```

## Complexity
Time: `O(n)`
Space: `O(h)`

## Diagram
```mermaid
flowchart TD
  A[cur sum] --> B[lookup sum-target]
  B --> C[count paths]
```
