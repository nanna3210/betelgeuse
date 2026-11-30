---
notion_page_id: 3f5db6aa-17a8-81f2-a4ec-d1a84d9c524f
---
# 050 - Combination Sum III

## Summary
Choose k numbers from 1–9 that sum to n.

## Pattern
Backtracking with constraints.

## Approach
Pick numbers in increasing order; stop when k==0 or target==0.

## Step-by-Step
1. If k==0 and target==0, record.
2. For i from start..9: choose i and recurse.

## Example
Input: k=3, n=9
Output: [[1,2,6],[1,3,5],[2,3,4]]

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
