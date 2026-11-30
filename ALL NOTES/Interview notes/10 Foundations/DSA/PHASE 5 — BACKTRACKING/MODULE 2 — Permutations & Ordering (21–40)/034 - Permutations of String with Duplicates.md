---
notion_page_id: 3f5db6aa-17a8-8195-9929-e739664e3b69
---
# 034 - Permutations of String with Duplicates

## Summary
Generate unique permutations of a string with duplicate characters.

## Pattern
Backtracking + frequency map.

## Approach
Use a frequency map; build permutations by choosing any char with count > 0.

## Step-by-Step
1. Build freq map.
2. If path length == n, record.
3. For each char with count>0: choose, recurse, backtrack.

## Example
Input: "aab"
Output: ["aab","aba","baa"]

## Code Skeleton (Java)
```java
void permuteUnique(Map<Character,Integer> freq, StringBuilder sb, int n, List<String> res) {
    if (sb.length() == n) { res.add(sb.toString()); return; }
    for (char c : freq.keySet()) {
        int cnt = freq.get(c);
        if (cnt == 0) continue;
        freq.put(c, cnt - 1);
        sb.append(c);
        permuteUnique(freq, sb, n, res);
        sb.deleteCharAt(sb.length() - 1);
        freq.put(c, cnt);
    }
}
```

## Complexity
- Time: O(n!)
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[Choose char] --> B[Recurse]
```
