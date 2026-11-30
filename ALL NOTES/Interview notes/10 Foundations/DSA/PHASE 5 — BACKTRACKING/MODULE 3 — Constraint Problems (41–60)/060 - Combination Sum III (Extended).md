---
notion_page_id: 3f5db6aa-17a8-81bb-b4c2-d1455c49ff05
---
# 060 - Combination Sum III (Extended)

## Summary
Extended variant of Combination Sum III with additional constraints.

## Pattern
Backtracking with constraints.

## Approach
Pick numbers in order, track sum and count.

## Step-by-Step
1. If target==0 and k==0, record.
2. Choose next number and recurse.

## Example
Input: k=2, n=5
Output: [[1,4],[2,3]]

## Code Skeleton (Java)
```java
List<List<Integer>> combinationSum3(int k, int n) {
    List<List<Integer>> res = new ArrayList<>();
    backtrack(1, k, n, new ArrayList<>(), res);
    return res;
}
```

## Complexity
- Time: O(C(9,k))
- Space: O(k)

## Diagram
```mermaid
flowchart TD
  A[start] --> B[pick]
```
