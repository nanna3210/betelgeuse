---
notion_page_id: 3f5db6aa-17a8-813a-9bb7-cf685072388b
---
# 027 - Decode Ways II (Advanced)

## Summary
Decode ways with '*' wildcard digits.

## Pattern
1D DP with multiple transitions.

## Approach
Track dp[i] with cases for single and double char decoding.

## Step-by-Step
1. Handle '*' cases carefully.
2. Use modulo.

## Example
Input: "*"
Output: 9

## Code Skeleton (Java)
```java
int numDecodings(String s) {
    // dp with wildcard
    return 0;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[char] --> B[cases]
```
