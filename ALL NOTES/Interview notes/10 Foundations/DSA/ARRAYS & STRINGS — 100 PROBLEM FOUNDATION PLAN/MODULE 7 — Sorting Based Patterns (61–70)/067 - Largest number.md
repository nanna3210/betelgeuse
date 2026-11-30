---
notion_page_id: 3f5db6aa-17a8-8115-9feb-dcda786b39d8
---
# 067. Largest number

## Summary
Arrange numbers to form the largest possible concatenated number.

## Pattern
Custom sort comparator.

## Approach
Sort strings by comparing ab vs ba.

## Step-by-Step
1. Convert numbers to strings.
2. Sort by (b+a) vs (a+b).
3. Concatenate; handle leading zeros.

## Example
Input: [3,30,34,5,9]
Output: "9534330"

## Code Skeleton (Java)
```java
String largestNumber(int[] nums) {
    String[] arr = new String[nums.length];
    for (int i = 0; i < nums.length; i++) arr[i] = String.valueOf(nums[i]);
    Arrays.sort(arr, (a,b) -> (b+a).compareTo(a+b));
    if (arr[0].equals("0")) return "0";
    StringBuilder sb = new StringBuilder();
    for (String s : arr) sb.append(s);
    return sb.toString();
}
```

## Complexity
- Time: O(n log n * k)
- Space: O(n)

## Diagram
```mermaid
flowchart LR
  A[Convert to strings] --> B[Custom sort by ab vs ba]
  B --> C[Concatenate]
  C --> D[Return result]
```
