---
notion_page_id: 3f5db6aa-17a8-8187-b8a1-d54341a554c8
---
# 010 - Restore IP Addresses

## Summary
Return all possible valid IP addresses from a string of digits.

## Pattern
Backtracking with constraints.

## Approach
Split string into 4 segments, each 0–255 and no leading zeros.

## Step-by-Step
1. Choose a segment length 1–3.
2. Validate segment.
3. Recurse for next segment.
4. If 4 segments and end reached, record.

## Example
Input: "25525511135"
Output: ["255.255.11.135","255.255.111.35"]

## Code Skeleton (Java)
```java
List<String> restoreIpAddresses(String s) {
    List<String> res = new ArrayList<>();
    backtrack(0, 0, s, new ArrayList<>(), res);
    return res;
}

void backtrack(int idx, int parts, String s, List<String> path, List<String> res) {
    if (parts == 4 && idx == s.length()) {
        res.add(String.join(".", path));
        return;
    }
    if (parts == 4 || idx == s.length()) return;
    for (int len = 1; len <= 3 && idx + len <= s.length(); len++) {
        String seg = s.substring(idx, idx + len);
        if ((seg.startsWith("0") && seg.length() > 1) || Integer.parseInt(seg) > 255) continue;
        path.add(seg);
        backtrack(idx + len, parts + 1, s, path, res);
        path.remove(path.size() - 1);
    }
}
```

## Complexity
- Time: O(3^4)
- Space: O(4)

## Diagram
```mermaid
flowchart TD
  A[Split into 4 parts] --> B[Try length 1..3]
  B --> C[Validate]
  C --> D[Recurse]
```
