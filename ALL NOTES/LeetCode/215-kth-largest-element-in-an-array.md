---
lc-id: 215
lc-slug: kth-largest-element-in-an-array
lc-title: Kth Largest Element in an Array
lc-difficulty: Medium
lc-url: https://leetcode.com/problems/kth-largest-element-in-an-array/
lc-status: accepted
lc-language: java
aliases:
  - Kth Largest Element in an Array
  - "215"
tags:
  - lc/medium
  - lc/array
  - lc/divide-and-conquer
  - lc/sorting
  - lc/heap-priority-queue
  - lc/quickselect
---
# Kth Largest Element in an Array
## Problem
Given an integer array `nums` and an integer `k`, return _the_ `kᵗʰ` _largest element in the array_.

Note that it is the `kᵗʰ` largest element in the sorted order, not the `kᵗʰ` distinct element.

Can you solve it without sorting?

**Example 1:**

```text
Input: nums = [3,2,1,5,6,4], k = 2
Output: 5
```

**Example 2:**

```text
Input: nums = [3,2,3,1,2,4,5,5,6], k = 4
Output: 4
```

**Constraints:**

-   `1 <= k <= nums.length <= 10⁵`
-   `-10⁴ <= nums[i] <= 10⁴`

## Code

```leetcode-solve
class Solution {
    public int findKthLargest(int[] nums, int k) {
        PriorityQueue<Integer> minHeap = new PriorityQueue<>(); 
        for(int num : nums){
            minHeap.offer(num); 
            if(minHeap.size()>k){
                minHeap.poll(); 
            }
        }
        return minHeap.peek(); 


        
    }
}
```

## Notes

