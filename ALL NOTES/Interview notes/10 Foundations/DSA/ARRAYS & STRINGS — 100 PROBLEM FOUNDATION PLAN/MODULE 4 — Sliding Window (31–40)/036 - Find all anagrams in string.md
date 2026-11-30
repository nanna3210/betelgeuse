---
notion_page_id: 3f5db6aa-17a8-81e7-90e5-d861db6326bc
---
# 036. Find all anagrams in string

## Summary
Find all starting indices of anagrams of p in s.

## Pattern
Sliding window with frequency match.

## Approach
Maintain a window of length |p| and compare counts.

## Step-by-Step
1. Count chars of p.
2. Slide window over s, updating counts.
3. If window matches, record index.

## Example
Input: s = "cbaebabacd", p = "abc"
Output: [0,6]

## Code Skeleton (Java)
```java
List<Integer> findAnagrams(String s, String p) {
    List<Integer> res = new ArrayList<>();
    if (p.length() > s.length()) return res;
    int[] need = new int[26];
    int[] win = new int[26];
    for (char c : p.toCharArray()) need[c - 'a']++;
    for (int i = 0; i < s.length(); i++) {
        win[s.charAt(i) - 'a']++;
        if (i >= p.length()) win[s.charAt(i - p.length()) - 'a']--;
        if (i >= p.length() - 1 && Arrays.equals(need, win)) res.add(i - p.length() + 1);
    }
    return res;
}
```

## Complexity
- Time: O(n * 26)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Build freq of p] --> B[Slide window in s]
  B --> C[Update counts]
  C --> D{Counts equal?}
  D -->|Yes| E[Add index]
  D -->|No| F[Continue]
  F --> B
```
