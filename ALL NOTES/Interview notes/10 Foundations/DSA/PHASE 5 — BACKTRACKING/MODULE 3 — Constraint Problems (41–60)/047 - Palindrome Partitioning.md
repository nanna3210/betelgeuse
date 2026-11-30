---
notion_page_id: 3f5db6aa-17a8-812b-b930-e77e0cb40942
---
# 047 - Palindrome Partitioning

## Summary
Split string into all palindromic partitions.

## Pattern
Backtracking + palindrome check.

## Approach
Try every cut and validate palindrome.

## Step-by-Step
1. If idx == n, record path.
2. For i from idx..n-1: if s[idx..i] is palindrome, choose and recurse.

## Example
Input: "aab"
Output: [["a","a","b"],["aa","b"]]

## Code Skeleton (Java)
```java
List<List<String>> partition(String s) {
    List<List<String>> res = new ArrayList<>();
    backtrack(0, s, new ArrayList<>(), res);
    return res;
}
```

## Complexity
- Time: O(2^n)
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[idx] --> B[cut]
  B --> C[recurse]
```
