---
notion_page_id: 3f5db6aa-17a8-81f7-809d-fec208861ba9
---
# 033. Longest substring without repeating characters

## Summary
Find the longest substring with all unique characters.

## Pattern
Sliding window with last-seen map.

## Approach
Expand right; if repeated char seen inside window, move left.

## Step-by-Step
1. Use map to store last index of each char.
2. Expand right; if seen, left = max(left, last+1).
3. Update best length.

## Example
Input: "abcabcbb"
Output: 3

## Code Skeleton (Java)
```java
int lengthOfLongestSubstring(String s) {
    Map<Character, Integer> last = new HashMap<>();
    int left = 0, best = 0;
    for (int right = 0; right < s.length(); right++) {
        char c = s.charAt(right);
        if (last.containsKey(c)) left = Math.max(left, last.get(c) + 1);
        last.put(c, right);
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
  A[Expand right] --> B{Repeat in window?}
  B -->|Yes| C[Move left]
  B -->|No| D[Keep left]
  C --> E[Update best]
  D --> E
  E --> A
```
