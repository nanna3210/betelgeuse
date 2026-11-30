---
notion_page_id: 3f5db6aa-17a8-8125-a1ec-e692068b51b5
---
# 020. Subarray sum equals k

## Summary
Count subarrays with sum equal to k.

## Pattern
Prefix sum + hashmap of prefix counts.

## Approach
If currentSum - k was seen before, those prefix positions form valid subarrays.

## Step-by-Step
1. Initialize map with {0:1} for empty prefix.
2. Maintain running sum as you scan the array.
3. Add map[sum - k] to answer if it exists.
4. Increment map[sum].

## Example
Input: nums = [1,1,1], k = 2
Output: 2

## Code Skeleton (Java)
```java
int subarraySum(int[] nums, int k) {
    Map<Integer, Integer> map = new HashMap<>();
    map.put(0, 1);
    int sum = 0, count = 0;
    for (int x : nums) {
        sum += x;
        count += map.getOrDefault(sum - k, 0);
        map.put(sum, map.getOrDefault(sum, 0) + 1);
    }
    return count;
}
```

## Complexity
- Time: O(n)
- Space: O(n)

## Diagram
```mermaid
flowchart LR
  A[sum = 0, map{0:1}] --> B[Scan nums]
  B --> C[sum += x]
  C --> D[Add map[sum-k] to count]
  D --> E[map[sum]++]
  E --> B
  B --> F[Return count]
```
