---
notion_page_id: 3f5db6aa-17a8-8153-81c4-e48ed8a688ef
---
# 050. Product of array except self

## Summary
Return an array where each element is product of all other elements.

## Pattern
Prefix and suffix products.

## Approach
Compute prefix products, then multiply by suffix products in reverse.

## Step-by-Step
1. Build res with prefix products from left.
2. Traverse from right, multiply by suffix product.
3. Return res.

## Example
Input: [1,2,3,4]
Output: [24,12,8,6]

## Code Skeleton (Java)
```java
int[] productExceptSelf(int[] nums) {
    int n = nums.length;
    int[] res = new int[n];
    res[0] = 1;
    for (int i = 1; i < n; i++) res[i] = res[i - 1] * nums[i - 1];
    int suffix = 1;
    for (int i = n - 1; i >= 0; i--) {
        res[i] *= suffix;
        suffix *= nums[i];
    }
    return res;
}
```

## Complexity
- Time: O(n)
- Space: O(1) extra

## Diagram
```mermaid
flowchart LR
  A[Left pass prefix] --> B[Store in res]
  B --> C[Right pass suffix]
  C --> D[res[i] *= suffix]
  D --> E[Return res]
```
