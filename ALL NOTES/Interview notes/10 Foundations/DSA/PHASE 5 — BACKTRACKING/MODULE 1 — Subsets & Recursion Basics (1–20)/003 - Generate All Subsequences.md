---
notion_page_id: 3f5db6aa-17a8-8149-a116-fa7293fd8429
---
# 003 - Generate All Subsequences

## Summary
Generate all subsequences (order preserved, not necessarily contiguous).

## Pattern
Backtracking (include/exclude each element).

## Approach
For each index, decide to include the element or skip it.

## Step-by-Step
1. If index == n, record the path.
2. Include nums[idx], recurse.
3. Exclude nums[idx], recurse.

## Example
Input: [1,2]
Output: [[], [1], [2], [1,2]]

## Code Skeleton (Java)
```java
void subsequences(int idx, int[] nums, List<Integer> path, List<List<Integer>> res) {
    if (idx == nums.length) {
        res.add(new ArrayList<>(path));
        return;
    }
    path.add(nums[idx]);
    subsequences(idx + 1, nums, path, res);
    path.remove(path.size() - 1);
    subsequences(idx + 1, nums, path, res);
}
```

## Complexity
- Time: O(2^n)
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[idx] --> B[Include]
  A --> C[Exclude]
  B --> D[Next idx]
  C --> D
```
