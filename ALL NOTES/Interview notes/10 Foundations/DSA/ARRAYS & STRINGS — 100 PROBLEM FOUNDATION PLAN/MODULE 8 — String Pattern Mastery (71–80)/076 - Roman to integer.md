---
notion_page_id: 3f5db6aa-17a8-8172-9b31-eda036863376
---
# 076. Roman to integer

## Summary
Convert a Roman numeral string to an integer.

## Pattern
Scan with subtraction rule.

## Approach
Add value; if a smaller value appears before larger, subtract it.

## Step-by-Step
1. Map Roman symbols to values.
2. Scan left to right.
3. If current < next, subtract it, else add it.

## Example
Input: "MCMXCIV"
Output: 1994

## Code Skeleton (Java)
```java
int romanToInt(String s) {
    Map<Character, Integer> map = Map.of(
        'I',1,'V',5,'X',10,'L',50,'C',100,'D',500,'M',1000
    );
    int sum = 0;
    for (int i = 0; i < s.length(); i++) {
        int val = map.get(s.charAt(i));
        if (i + 1 < s.length() && val < map.get(s.charAt(i + 1))) sum -= val;
        else sum += val;
    }
    return sum;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Scan chars] --> B{current < next?}
  B -->|Yes| C[Subtract]
  B -->|No| D[Add]
  C --> A
  D --> A
```
