---
notion_page_id: 3f5db6aa-17a8-81d6-8b16-da125390abc2
---
# 044. Count subarrays divisible by k

## Summary
Count subarrays whose sum is divisible by k.

## Pattern
Prefix sum + remainder frequency.

## Approach
If two prefix sums have same remainder mod k, their difference is divisible by k.

## Step-by-Step
1. Map remainder 0 to count 1.
2. Track running sum and remainder.
3. Add count of same remainder to answer.
4. Increment remainder count.

## Example
Input: nums = [4,5,0,-2,-3,1], k = 5
Output: 7

## Code Skeleton (Java)
```java
int subarraysDivByK(int[] nums, int k) {
    Map<Integer, Integer> count = new HashMap<>();
    count.put(0, 1);
    int sum = 0, res = 0;
    for (int x : nums) {
        sum += x;
        int rem = ((sum % k) + k) % k;
        res += count.getOrDefault(rem, 0);
        count.put(rem, count.getOrDefault(rem, 0) + 1);
    }
    return res;
}
```

## Complexity
- Time: O(n)
- Space: O(k)

## Diagram
```mermaid
flowchart LR
  A[sum=0, map{0:1}] --> B[sum += x]
  B --> C[rem = sum % k]
  C --> D[add count[rem]]
  D --> E[count[rem]++]
  E --> B
```
