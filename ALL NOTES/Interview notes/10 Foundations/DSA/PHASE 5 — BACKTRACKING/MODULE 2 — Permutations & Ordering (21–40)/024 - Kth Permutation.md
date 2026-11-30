---
notion_page_id: 3f5db6aa-17a8-81b8-846c-ca9ecadda182
---
# 024 - Kth Permutation

## Summary
Return the k-th permutation of numbers 1..n.

## Pattern
Factorial numbering (combinatorial).

## Approach
Use factorial to pick each position greedily.

## Step-by-Step
1. Build list of numbers.
2. Use factorial to determine index for each position.
3. Remove chosen number and continue.

## Example
Input: n=3, k=3
Output: "213"

## Code Skeleton (Java)
```java
String getPermutation(int n, int k) {
    List<Integer> nums = new ArrayList<>();
    int fact = 1;
    for (int i = 1; i <= n; i++) { nums.add(i); fact *= i; }
    k--; // zero-based
    StringBuilder sb = new StringBuilder();
    for (int i = n; i >= 1; i--) {
        fact /= i;
        int idx = k / fact;
        sb.append(nums.remove(idx));
        k %= fact;
    }
    return sb.toString();
}
```

## Complexity
- Time: O(n^2)
- Space: O(n)

## Diagram
```mermaid
flowchart LR
  A[Use factorial blocks] --> B[Pick index]
  B --> C[Remove]
```
