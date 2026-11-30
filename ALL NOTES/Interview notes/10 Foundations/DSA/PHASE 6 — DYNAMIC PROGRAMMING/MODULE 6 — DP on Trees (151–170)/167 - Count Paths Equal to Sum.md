---
notion_page_id: 3f5db6aa-17a8-81fd-beec-c1d571a758d4
---
# 167 - Tree DP: Count Paths Equal to Sum

## Summary
Count all paths (any start/end, downward) with target sum.

## Key Idea
Same as Path Sum Variations: prefix sums on DFS path.

## Java Skeleton
```java
int countPathsSum(TreeNode root, int target) {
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
```
