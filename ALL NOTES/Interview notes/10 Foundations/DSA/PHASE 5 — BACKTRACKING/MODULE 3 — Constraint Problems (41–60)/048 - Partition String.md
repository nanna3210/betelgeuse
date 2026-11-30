---
notion_page_id: 3f5db6aa-17a8-81c8-abac-fc0457ec0b06
---
# 048 - Partition String

## Summary
Partition string into pieces that satisfy a constraint (template).

## Pattern
Backtracking.

## Approach
Choose a cut, validate piece, recurse on suffix.

## Step-by-Step
1. If idx == n, record.
2. For each cut i, if valid, choose and recurse.

## Example
Input: "abac"
Output: depends on constraint

## Code Skeleton (Java)
```java
void partitionString(String s, int idx, List<String> path, List<List<String>> res) {
    if (idx == s.length()) { res.add(new ArrayList<>(path)); return; }
    for (int i = idx; i < s.length(); i++) {
        String part = s.substring(idx, i + 1);
        if (!isValid(part)) continue;
        path.add(part);
        partitionString(s, i + 1, path, res);
        path.remove(path.size() - 1);
    }
}
```

## Complexity
- Time: O(2^n)
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[cut] --> B[validate]
```
