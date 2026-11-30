---
notion_page_id: 3f5db6aa-17a8-814b-97a5-e052742cd895
---
# 016 - Palindrome Partitioning

## Summary
Split a string into all palindrome partitions.

## Pattern
Backtracking + palindrome check.

## Approach
Try every cut; if prefix is palindrome, recurse on suffix.

## Step-by-Step
1. If index == n, record path.
2. For i from idx..n-1: if s[idx..i] is palindrome, choose it and recurse.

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

void backtrack(int idx, String s, List<String> path, List<List<String>> res) {
    if (idx == s.length()) { res.add(new ArrayList<>(path)); return; }
    for (int i = idx; i < s.length(); i++) {
        if (isPal(s, idx, i)) {
            path.add(s.substring(idx, i + 1));
            backtrack(i + 1, s, path, res);
            path.remove(path.size() - 1);
        }
    }
}
```

## Complexity
- Time: O(2^n)
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[idx] --> B[cut at i]
  B --> C[recurse]
```
