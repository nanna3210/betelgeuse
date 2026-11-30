---
notion_page_id: 3f5db6aa-17a8-819e-85ae-d2e5787c347a
---
# 077. Integer to Roman

## Summary
Convert an integer to Roman numeral.

## Pattern
Greedy with value-symbol pairs.

## Approach
Subtract largest values while building result.

## Step-by-Step
1. Prepare value-symbol pairs in descending order.
2. While num > 0, take the largest value.
3. Append its symbol and reduce num.

## Example
Input: 58
Output: "LVIII"

## Code Skeleton (Java)
```java
String intToRoman(int num) {
    int[] values = {1000,900,500,400,100,90,50,40,10,9,5,4,1};
    String[] symbols = {"M","CM","D","CD","C","XC","L","XL","X","IX","V","IV","I"};
    StringBuilder sb = new StringBuilder();
    for (int i = 0; i < values.length; i++) {
        while (num >= values[i]) {
            num -= values[i];
            sb.append(symbols[i]);
        }
    }
    return sb.toString();
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Start num] --> B[Pick largest value]
  B --> C[Append symbol]
  C --> D[num -= value]
  D --> B
```
