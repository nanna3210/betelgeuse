---
notion_page_id: 3f5db6aa-17a8-811b-a673-d48eacf8dd26
---
# 072. Implement strStr

## Summary
Find the first index of needle in haystack (substring search).

## Pattern
Sliding check / naive search.

## Approach
Try to match needle at each position of haystack.

## Step-by-Step
1. If needle is empty, return 0.
2. For each i from 0 to n-m, compare characters.
3. If all match, return i.
4. If none match, return -1.

## Example
Input: haystack = "hello", needle = "ll"
Output: 2

## Code Skeleton (Java)
```java
int strStr(String haystack, String needle) {
    if (needle.length() == 0) return 0;
    for (int i = 0; i <= haystack.length() - needle.length(); i++) {
        int j = 0;
        while (j < needle.length() && haystack.charAt(i + j) == needle.charAt(j)) j++;
        if (j == needle.length()) return i;
    }
    return -1;
}
```

## Complexity
- Time: O(n*m)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Try match at i] --> B{All chars match?}
  B -->|Yes| C[Return i]
  B -->|No| D[Move i]
  D --> A
```
