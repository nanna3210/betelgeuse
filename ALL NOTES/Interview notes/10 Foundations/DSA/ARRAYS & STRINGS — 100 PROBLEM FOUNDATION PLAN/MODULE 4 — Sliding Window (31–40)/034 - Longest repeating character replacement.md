---
notion_page_id: 3f5db6aa-17a8-81d3-8095-f564b5651fab
---
# 034. Longest repeating character replacement

## Summary
Find the longest substring that can be made of the same char with at most k replacements.

## Pattern
Sliding window with max frequency.

## Approach
Keep counts and max frequency; shrink if window is invalid.

## Step-by-Step
1. Expand right, update counts and maxFreq.
2. If windowLen - maxFreq > k, shrink left.
3. Track best length.

## Example
Input: s = "AABABBA", k = 1
Output: 4

## Code Skeleton (Java)
```java
int characterReplacement(String s, int k) {
    int[] count = new int[26];
    int left = 0, maxFreq = 0, best = 0;
    for (int right = 0; right < s.length(); right++) {
        int idx = s.charAt(right) - 'A';
        count[idx]++;
        maxFreq = Math.max(maxFreq, count[idx]);
        while ((right - left + 1) - maxFreq > k) {
            count[s.charAt(left) - 'A']--;
            left++;
        }
        best = Math.max(best, right - left + 1);
    }
    return best;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Expand right] --> B[Update counts & maxFreq]
  B --> C{windowLen - maxFreq > k?}
  C -->|Yes| D[Shrink left]
  C -->|No| E[Update best]
  D --> C
  E --> A
```
