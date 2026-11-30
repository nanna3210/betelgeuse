---
notion_page_id: 3f5db6aa-17a8-8160-a384-ff651019a761
---
# 048. Count number of nice subarrays

## Summary
Count subarrays with exactly k odd numbers.

## Pattern
Prefix sum on odd count.

## Approach
Convert to 0/1 (odd), count subarrays with sum k.

## Step-by-Step
1. Track oddCount as prefix sum.
2. Use map to count prefix sums.
3. Add map[oddCount - k] to answer.

## Example
Input: nums = [1,1,2,1,1], k = 3
Output: 2

## Code Skeleton (Java)
```java
int numberOfSubarrays(int[] nums, int k) {
    Map<Integer, Integer> count = new HashMap<>();
    count.put(0, 1);
    int odd = 0, res = 0;
    for (int x : nums) {
        if (x % 2 == 1) odd++;
        res += count.getOrDefault(odd - k, 0);
        count.put(odd, count.getOrDefault(odd, 0) + 1);
    }
    return res;
}
```

## Complexity
- Time: O(n)
- Space: O(n)

## Diagram
```mermaid
flowchart LR
  A[odd=0,map{0:1}] --> B[Scan nums]
  B --> C[odd += (x%2)]
  C --> D[res += map[odd-k]]
  D --> E[map[odd]++]
  E --> B
```
