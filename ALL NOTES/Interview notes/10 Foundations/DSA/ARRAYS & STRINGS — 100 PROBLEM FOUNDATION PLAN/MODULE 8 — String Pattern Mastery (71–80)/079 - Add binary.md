---
notion_page_id: 3f5db6aa-17a8-8111-b3dc-d5c479534edf
---
# 079. Add binary

## Summary
Add two binary strings and return the sum as binary string.

## Pattern
Two pointers + carry.

## Approach
Add from the end with carry.

## Step-by-Step
1. Set i, j to last indices and carry = 0.
2. Add digits and carry.
3. Append sum%2, update carry.
4. Reverse result.

## Example
Input: a = "1010", b = "1011"
Output: "10101"

## Code Skeleton (Java)
```java
String addBinary(String a, String b) {
    StringBuilder sb = new StringBuilder();
    int i = a.length() - 1, j = b.length() - 1, carry = 0;
    while (i >= 0 || j >= 0 || carry == 1) {
        int sum = carry;
        if (i >= 0) sum += a.charAt(i--) - '0';
        if (j >= 0) sum += b.charAt(j--) - '0';
        sb.append(sum % 2);
        carry = sum / 2;
    }
    return sb.reverse().toString();
}
```

## Complexity
- Time: O(n)
- Space: O(n)

## Diagram
```mermaid
flowchart LR
  A[Start from end] --> B[sum digits + carry]
  B --> C[Append sum%2]
  C --> D[Update carry]
  D --> A
```
