---
notion_page_id: 3f5db6aa-17a8-811c-84d8-f8a5eccf3953
---
# 057 - Partition String Into K Parts

## Summary
Split string into k parts that satisfy a constraint.

## Pattern
Backtracking with part count.

## Approach
Choose cut positions, track parts count.

## Step-by-Step
1. If parts==k and idx==n, record.
2. Try next cut and recurse.

## Example
Input: s="abcd", k=2
Output: ["ab","cd"], ["a","bcd"], etc.

## Code Skeleton (Java)
```java
void splitK(String s, int idx, int k, List<String> path, List<List<String>> res) {
    if (idx == s.length() && k == 0) { res.add(new ArrayList<>(path)); return; }
    if (k == 0) return;
    for (int i = idx; i < s.length(); i++) {
        path.add(s.substring(idx, i + 1));
        splitK(s, i + 1, k - 1, path, res);
        path.remove(path.size() - 1);
    }
}
```

## Complexity
- Time: Exponential
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[cut] --> B[recurse]
```
