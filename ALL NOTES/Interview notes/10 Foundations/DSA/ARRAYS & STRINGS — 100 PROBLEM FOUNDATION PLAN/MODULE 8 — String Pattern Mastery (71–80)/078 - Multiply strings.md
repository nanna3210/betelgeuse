---
notion_page_id: 3f5db6aa-17a8-81bd-86cd-ff0bad0d9ba8
---
# 078. Multiply strings

## Summary
Multiply two large numbers given as strings.

## Pattern
Grade-school multiplication.

## Approach
Use an array for digit results and simulate multiplication.

## Step-by-Step
1. Initialize result array of size m+n.
2. Multiply each digit pair and add to result.
3. Handle carry.
4. Convert to string (skip leading zeros).

## Example
Input: num1 = "123", num2 = "456"
Output: "56088"

## Code Skeleton (Java)
```java
String multiply(String num1, String num2) {
    if (num1.equals("0") || num2.equals("0")) return "0";
    int m = num1.length(), n = num2.length();
    int[] res = new int[m + n];
    for (int i = m - 1; i >= 0; i--) {
        for (int j = n - 1; j >= 0; j--) {
            int mul = (num1.charAt(i) - '0') * (num2.charAt(j) - '0');
            int sum = mul + res[i + j + 1];
            res[i + j + 1] = sum % 10;
            res[i + j] += sum / 10;
        }
    }
    StringBuilder sb = new StringBuilder();
    int i = 0;
    while (i < res.length && res[i] == 0) i++;
    while (i < res.length) sb.append(res[i++]);
    return sb.toString();
}
```

## Complexity
- Time: O(m*n)
- Space: O(m+n)

## Diagram
```mermaid
flowchart LR
  A[Multiply digits] --> B[Store in array]
  B --> C[Handle carry]
  C --> D[Build string]
```
