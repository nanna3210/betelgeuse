---
notion_page_id: 3f5db6aa-17a8-81f2-a13f-ccc4fe0884b3
---
# 017. Find first non-repeating character

## Summary
Return the first character that appears only once.

## Pattern
Two-pass frequency.

## Approach
Count all characters, then scan again to find the first with count 1.

## Step-by-Step
1. Count frequencies of all characters.
2. Scan string from left to right.
3. Return the first character with count 1.
4. If none, return a sentinel (e.g., '_' or -1).

## Example
Input: "leetcode"
Output: 'l'

## Code Skeleton (Java)
```java
char firstUniqueChar(String s) {
    int[] count = new int[26];
    for (int i = 0; i < s.length(); i++) count[s.charAt(i) - 'a']++;
    for (int i = 0; i < s.length(); i++) {
        if (count[s.charAt(i) - 'a'] == 1) return s.charAt(i);
    }
    return '_';
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Count chars] --> B[Scan for count==1]
  B --> C{Found?}
  C -->|Yes| D[Return char]
  C -->|No| E[Return none]
```
