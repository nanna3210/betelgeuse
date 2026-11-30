---
notion_page_id: 3f5db6aa-17a8-81ee-abea-c54bad2d9ebe
---
# 047. Continuous subarray sum

## Summary
Check if there is a subarray of length >= 2 whose sum is a multiple of k.

## Pattern
Prefix sum + remainder map.

## Approach
If two prefix sums have same remainder and are at least 2 apart, it's valid.

## Step-by-Step
1. Map remainder 0 to index -1.
2. Track running sum; compute remainder.
3. If remainder seen and distance >= 2, return true.
4. Else store first index of remainder.

## Example
Input: nums = [23,2,4,6,7], k = 6
Output: true

## Code Skeleton (Java)
```java
boolean checkSubarraySum(int[] nums, int k) {
    Map<Integer, Integer> first = new HashMap<>();
    first.put(0, -1);
    int sum = 0;
    for (int i = 0; i < nums.length; i++) {
        sum += nums[i];
        int rem = k == 0 ? sum : sum % k;
        if (first.containsKey(rem)) {
            if (i - first.get(rem) >= 2) return true;
        } else {
            first.put(rem, i);
        }
    }
    return false;
}
```

## Complexity
- Time: O(n)
- Space: O(k)

## Diagram
```mermaid
flowchart LR
  A[sum=0, map{0:-1}] --> B[sum += x]
  B --> C[rem = sum % k]
  C --> D{rem seen?}
  D -->|Yes| E{len >= 2?}
  E -->|Yes| F[Return true]
  D -->|No| G[Store index]
  G --> B
```
