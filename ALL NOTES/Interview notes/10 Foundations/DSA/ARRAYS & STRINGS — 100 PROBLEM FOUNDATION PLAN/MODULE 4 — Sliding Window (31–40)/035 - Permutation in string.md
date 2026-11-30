---
notion_page_id: 3f5db6aa-17a8-8155-87d3-e29f3eb591ca
---
# 035. Permutation in string

## Summary
Check if s2 contains a permutation of s1.

## Pattern
Sliding window with frequency match.

## Approach
Keep a window of size |s1| and compare character counts.

## Step-by-Step
1. Count chars of s1.
2. Slide a window over s2, updating counts.
3. If counts match, return true.

## Example
Input: s1 = "ab", s2 = "eidbaooo"
Output: true

## Code Skeleton (Java)
```java
boolean checkInclusion(String s1, String s2) {
    if (s1.length() > s2.length()) return false;
    int[] need = new int[26];
    int[] win = new int[26];
    for (char c : s1.toCharArray()) need[c - 'a']++;
    for (int i = 0; i < s2.length(); i++) {
        win[s2.charAt(i) - 'a']++;
        if (i >= s1.length()) win[s2.charAt(i - s1.length()) - 'a']--;
        if (Arrays.equals(need, win)) return true;
    }
    return false;
}
```

## Complexity
- Time: O(n * 26)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Build freq of s1] --> B[Slide window in s2]
  B --> C[Update counts]
  C --> D{Counts equal?}
  D -->|Yes| E[Return true]
  D -->|No| F[Continue]
  F --> B
```
