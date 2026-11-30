---
notion_page_id: 3f5db6aa-17a8-81d0-bcf2-efe9e3a5cbcf
---
# 009 - Binary Watch

## Summary
Generate all possible times a binary watch can represent with exactly n LEDs on.

## Pattern
Backtracking / combinational enumeration.

## Approach
Choose LEDs among 10 positions (4 hours + 6 minutes) and compute time.

## Step-by-Step
1. Predefine LED values for hours and minutes.
2. Backtrack selecting LEDs, track hour/min.
3. If hour<12 and min<60 and count==n, record.

## Example
Input: n=1
Output: ["0:01","0:02",...,"1:00",...]

## Code Skeleton (Java)
```java
List<String> readBinaryWatch(int n) {
    List<String> res = new ArrayList<>();
    int[] hours = {8,4,2,1};
    int[] mins = {32,16,8,4,2,1};
    backtrack(0, 0, 0, 0, n, hours, mins, res);
    return res;
}

void backtrack(int idx, int h, int m, int count, int n, int[] hours, int[] mins, List<String> res) {
    if (h > 11 || m > 59) return;
    if (count == n) {
        res.add(h + ":" + (m < 10 ? "0" : "") + m);
        return;
    }
    if (idx == hours.length + mins.length) return;
    if (idx < hours.length) {
        backtrack(idx + 1, h + hours[idx], m, count + 1, n, hours, mins, res);
        backtrack(idx + 1, h, m, count, n, hours, mins, res);
    } else {
        int j = idx - hours.length;
        backtrack(idx + 1, h, m + mins[j], count + 1, n, hours, mins, res);
        backtrack(idx + 1, h, m, count, n, hours, mins, res);
    }
}
```

## Complexity
- Time: O(2^10)
- Space: O(10)

## Diagram
```mermaid
flowchart TD
  A[LED choices] --> B[Hour LED]
  A --> C[Minute LED]
```
