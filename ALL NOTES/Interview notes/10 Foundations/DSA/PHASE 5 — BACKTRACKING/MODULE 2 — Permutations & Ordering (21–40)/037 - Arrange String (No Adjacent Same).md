---
notion_page_id: 3f5db6aa-17a8-817d-a367-d38ba2129863
---
# 037 - Arrange String (No Adjacent Same)

## Summary
Generate rearrangements where no adjacent characters are the same (backtracking version).

## Pattern
Backtracking + pruning.

## Approach
At each step, choose a char different from previous.

## Step-by-Step
1. Track previous character.
2. Pick any other available character.
3. Recurse and backtrack.

## Example
Input: "aab"
Output: ["aba"]

## Code Skeleton (Java)
```java
void arrangeNoAdj(Map<Character,Integer> freq, char prev, StringBuilder sb, int n, List<String> res) {
    if (sb.length() == n) { res.add(sb.toString()); return; }
    for (char c : freq.keySet()) {
        if (c == prev || freq.get(c) == 0) continue;
        freq.put(c, freq.get(c)-1);
        sb.append(c);
        arrangeNoAdj(freq, c, sb, n, res);
        sb.deleteCharAt(sb.length()-1);
        freq.put(c, freq.get(c)+1);
    }
}
```

## Complexity
- Time: O(n!)
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[prev] --> B[choose != prev]
```
