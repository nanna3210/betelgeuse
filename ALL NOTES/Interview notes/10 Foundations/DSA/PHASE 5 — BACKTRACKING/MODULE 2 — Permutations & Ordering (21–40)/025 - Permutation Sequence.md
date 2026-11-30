---
notion_page_id: 3f5db6aa-17a8-819f-9082-f4a61393b9da
---
# 025 - Permutation Sequence

## Summary
Generate the k-th permutation sequence of 1..n.

## Pattern
Factorial numbering.

## Approach
Same as Kth Permutation.

## Step-by-Step
1. Build list 1..n.
2. Determine index using factorial.
3. Append and remove.

## Example
Input: n=4, k=9
Output: "2314"

## Code Skeleton (Java)
```java
String getPermutation(int n, int k) {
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
