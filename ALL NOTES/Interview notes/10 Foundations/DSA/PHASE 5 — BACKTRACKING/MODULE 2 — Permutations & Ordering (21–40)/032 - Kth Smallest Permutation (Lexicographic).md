---
notion_page_id: 3f5db6aa-17a8-81fd-bc2f-c502b1228570
---
# 032 - Kth Smallest Permutation (Lexicographic)

## Summary
Return the k-th permutation in lexicographic order.

## Pattern
Factorial numbering.

## Approach
Use factorial groups to choose each digit.

## Step-by-Step
1. Build list 1..n.
2. Convert k to zero-based.
3. For each position, pick index = k / fact.
4. Remove chosen, update k.

## Example
Input: n=3, k=4
Output: "231"

## Code Skeleton (Java)
```java
String kthPermutation(int n, int k) {
    List<Integer> nums = new ArrayList<>();
    int fact = 1;
    for (int i = 1; i <= n; i++) { nums.add(i); fact *= i; }
    k--;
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
  A[Factorial blocks] --> B[Pick index]
```
