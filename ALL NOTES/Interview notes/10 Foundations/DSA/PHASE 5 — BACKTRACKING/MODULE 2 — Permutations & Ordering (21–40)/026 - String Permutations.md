---
notion_page_id: 3f5db6aa-17a8-81da-9ba9-f8d4d60e39ff
---
# 026 - String Permutations

## Summary
Generate all permutations of a string.

## Pattern
Backtracking + swap.

## Approach
Swap current index with each possible index and recurse.

## Step-by-Step
1. If idx == n, record string.
2. For i from idx..n-1: swap idx and i, recurse, swap back.

## Example
Input: "abc"
Output: ["abc","acb","bac","bca","cab","cba"]

## Code Skeleton (Java)
```java
void permute(char[] arr, int idx, List<String> res) {
    if (idx == arr.length) { res.add(new String(arr)); return; }
    for (int i = idx; i < arr.length; i++) {
        swap(arr, idx, i);
        permute(arr, idx + 1, res);
        swap(arr, idx, i);
    }
}
```

## Complexity
- Time: O(n!)
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[idx] --> B[swap]
  B --> C[recurse]
```
