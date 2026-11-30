---
notion_page_id: 3f5db6aa-17a8-8121-97da-eaa0042b1988
---
# 027 - Unique Permutations

## Summary
Generate all unique permutations of string with duplicates.

## Pattern
Backtracking + frequency map.

## Approach
Count each character and build permutations using remaining counts.

## Step-by-Step
1. Build freq map.
2. Choose a char with count>0, append, decrement count.
3. Backtrack and restore count.

## Example
Input: "aab"
Output: ["aab","aba","baa"]

## Code Skeleton (Java)
```java
void permuteUnique(Map<Character,Integer> freq, StringBuilder sb, int n, List<String> res) {
    if (sb.length() == n) { res.add(sb.toString()); return; }
    for (char c : freq.keySet()) {
        int count = freq.get(c);
        if (count == 0) continue;
        freq.put(c, count - 1);
        sb.append(c);
        permuteUnique(freq, sb, n, res);
        sb.deleteCharAt(sb.length() - 1);
        freq.put(c, count);
    }
}
```

## Complexity
- Time: O(n!)
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[choose char] --> B[decrement count]
  B --> C[recurse]
```
