---
notion_page_id: 3f5db6aa-17a8-813e-b110-faac52015cfc
---
# 071. Longest common prefix

## Summary
Find the longest prefix shared by all strings in the array.

## Pattern
Horizontal scanning.

## Approach
Start with the first string as prefix, then shrink until it matches all strings.

## Step-by-Step
1. Set prefix = first string.
2. For each string, while it doesn't start with prefix, drop last char.
3. If prefix becomes empty, return "".

## Example
Input: ["flower","flow","flight"]
Output: "fl"

## Code Skeleton (Java)
```java
String longestCommonPrefix(String[] strs) {
    if (strs == null || strs.length == 0) return "";
    String prefix = strs[0];
    for (int i = 1; i < strs.length; i++) {
        while (!strs[i].startsWith(prefix)) {
            prefix = prefix.substring(0, prefix.length() - 1);
            if (prefix.isEmpty()) return "";
        }
    }
    return prefix;
}
```

## Complexity
- Time: O(n * m)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Set prefix = first] --> B[Check next string]
  B --> C{Starts with prefix?}
  C -->|No| D[Shorten prefix]
  C -->|Yes| E[Next string]
  D --> B
  E --> F[Return prefix]
```
