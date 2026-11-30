---
notion_page_id: 3f5db6aa-17a8-812d-9ad7-f1f9d0f929cc
---
# 040. Longest substring with at most k distinct characters

## Summary
Find the longest substring containing at most k distinct characters.

## Pattern
Sliding window with frequency map.

## Approach
Expand right; if distinct > k, shrink from left.

## Step-by-Step
1. Add right char to freq.
2. While distinct count > k, remove left char.
3. Track max length.

## Example
Input: s = "eceba", k = 2
Output: 3

## Code Skeleton (Java)
```java
int lengthOfLongestSubstringKDistinct(String s, int k) {
    Map<Character, Integer> freq = new HashMap<>();
    int left = 0, best = 0;
    for (int right = 0; right < s.length(); right++) {
        char c = s.charAt(right);
        freq.put(c, freq.getOrDefault(c, 0) + 1);
        while (freq.size() > k) {
            char lc = s.charAt(left++);
            freq.put(lc, freq.get(lc) - 1);
            if (freq.get(lc) == 0) freq.remove(lc);
        }
        best = Math.max(best, right - left + 1);
    }
    return best;
}
```

## Complexity
- Time: O(n)
- Space: O(k)

## Diagram
```mermaid
flowchart LR
  A[Expand right] --> B[Add char]
  B --> C{distinct > k?}
  C -->|Yes| D[Shrink left]
  C -->|No| E[Update best]
  D --> C
  E --> A
```
