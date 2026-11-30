---
notion_page_id: 3f5db6aa-17a8-81a4-b2b1-cfec2a7997c3
---
# 031 - Permutation with Repetition Allowed

## Summary
Generate all length-k sequences where each element can be reused.

## Pattern
Backtracking with fixed length.

## Approach
At each position, try all numbers; allow reuse by not advancing a used set.

## Step-by-Step
1. If path length == k, record.
2. For each element in nums:
3. Add it, recurse, then backtrack.

## Example
Input: nums=[1,2], k=2
Output: [ [1,1],[1,2],[2,1],[2,2] ]

## Code Skeleton (Java)
```java
void permuteRepeat(int[] nums, int k, List<Integer> path, List<List<Integer>> res) {
    if (path.size() == k) { res.add(new ArrayList<>(path)); return; }
    for (int x : nums) {
        path.add(x);
        permuteRepeat(nums, k, path, res);
        path.remove(path.size() - 1);
    }
}
```

## Complexity
- Time: O(n^k)
- Space: O(k)

## Diagram
```mermaid
flowchart TD
  A[pos] --> B[choose any]
  B --> C[next]
```
