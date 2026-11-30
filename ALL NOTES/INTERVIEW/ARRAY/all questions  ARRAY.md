---
notion_page_id: 3f5db6aa-17a8-81fe-a8e1-c91f4879f697
---
Here's a comprehensive list of array questions commonly asked in interviews, organized by category and difficulty:

## Basic / Easy

1. Find the largest/smallest element in an array
2. Find the second largest/smallest element
3. Reverse an array (in-place)
4. Check if an array is sorted
5. Remove duplicates from a sorted array
6. Move all zeros to the end
7. Left rotate/right rotate array by K positions
8. Find the missing number in an array of 1 to N
9. Find the maximum consecutive 1s in a binary array
10. Find the union and intersection of two sorted arrays
11. Find the frequency of each element in an array
12. Find the single non-repeating element (others appear twice)
13. Longest subarray with a given sum (positive numbers)

## Sorting-Based

14. Sort an array of 0s, 1s, and 2s (Dutch National Flag)
15. Find the majority element (appears > n/2 times) — Moore's Voting Algorithm
16. Find all elements appearing more than n/3 times
17. Sort an array according to another array's order
18. Merge two sorted arrays without extra space
19. Find the Kth largest/smallest element
20. Find the number of inversions in an array

## Two Pointers / Sliding Window

21. Two Sum problem
22. Three Sum problem
23. Four Sum problem
24. Container with most water
25. Trapping rainwater
26. Sort colors (Dutch flag using two pointers)
27. Maximum sum subarray of size K
28. Longest substring/subarray without repeating elements
29. Minimum size subarray sum
30. Remove duplicates from sorted array (two pointer)

## Subarray / Prefix Sum

31. Maximum subarray sum (Kadane's Algorithm)
32. Maximum product subarray
33. Subarray with a given sum (handle negatives too)
34. Count subarrays with sum equal to K
35. Longest subarray with sum zero
36. Equilibrium index of an array
37. Maximum circular subarray sum
38. Number of subarrays with a given XOR

## Matrix (2D Array) Based

39. Search an element in a row-wise and column-wise sorted matrix
40. Rotate a matrix by 90 degrees (in-place)
41. Print matrix in spiral order
42. Set matrix zeros (if an element is 0, set its row and column to 0)
43. Search in a sorted 2D matrix (treated as flattened sorted array)
44. Find the row with maximum number of 1s
45. Boolean matrix problem

## Advanced / Frequently Asked in Big Tech

46. Best time to buy and sell stock (I, II, III, IV variations)
47. Merge intervals
48. Insert interval
49. Next permutation
50. Find the duplicate number (Floyd's cycle detection)
51. First missing positive integer
52. Product of array except self (without division)
53. Find pivot index / equilibrium point
54. Find peak element
55. Search in rotated sorted array (I and II with duplicates)
56. Find minimum in rotated sorted array
57. Median of two sorted arrays
58. Merge overlapping intervals
59. Maximum profit with at most two transactions
60. Sliding window maximum
61. Longest consecutive sequence
62. Subarray sums divisible by K
63. Rearrange array in alternating positive/negative order
64. Rearrange array elements by sign (maintaining order)

## Bit Manipulation on Arrays

65. Find the element appearing once (XOR technique)
66. Find two numbers appearing once (others twice)
67. Count number of pairs with given XOR
68. Find the number that appears odd number of times

## Miscellaneous (Often Overlooked)

69. Rotate array using reversal algorithm
70. Find all duplicates in an array
71. Array chunking / partitioning
72. Wave array (arrange in zigzag manner)
73. Stock span problem
74. Trapping rainwater (2D version)
75. Sparse array search
76. Find common elements in three sorted arrays
77. Find the smallest positive missing number
78. Segregate even and odd numbers
79. Minimum number of jumps to reach the end (Jump Game)
80. Gas station problem (circular array)

---

**Tip for interview prep:** Don't just memorize solutions — for each question, be ready to explain:

- Brute force approach and its time/space complexity
- Optimized approach (often two-pointer, sliding window, prefix sum, or hashing)
- Edge cases (empty array, single element, all same elements, negative numbers)

If you want, tell me which company/role you're interviewing for (or your experience level), and I can narrow this down to the most likely 15–20 questions instead of all 80 — that's often more effective than trying to cover everything.


Fair — let me rebuild this properly instead of patching gaps one at a time. I'll organize by **technique/pattern** (how solutions are actually derived), since that's more reliable than trying to recall problem names individually. I also added categories I skipped earlier: geometry, greedy, binary search on arrays, heaps, and design-with-arrays.

## 1. Basics & In-Place Manipulation

- Reverse array in-place
- Rotate array by K (reversal algorithm)
- Move zeroes to end
- Remove duplicates from sorted array (in-place)
- Remove element in-place
- Merge sorted array (in-place, no extra space)
- Segregate even/odd or 0s/1s/2s (Dutch National Flag)

## 2. Two Pointers

- Two Sum (sorted array version)
- Three Sum / Three Sum Closest
- Four Sum / K-Sum generalized
- Container With Most Water
- Trapping Rain Water
- Sort Colors
- Valid Palindrome (array/string boundary case)

## 3. Sliding Window

- Maximum Sum Subarray of Size K
- Minimum Size Subarray Sum
- Longest Subarray/Substring Without Repeating Elements
- Sliding Window Maximum (deque)
- Max Consecutive Ones (I, II, III)
- Fruit Into Baskets (at most 2 distinct elements)

## 4. Prefix Sum / Hashing

- Subarray Sum Equals K
- Longest Subarray with Sum 0
- Continuous Subarray Sum (divisible by K)
- Product of Array Except Self
- Equilibrium/Pivot Index
- Range Sum Query (immutable)
- Count of subarrays with given XOR

## 5. Kadane's / DP on Arrays

- Maximum Subarray Sum (Kadane's)
- Maximum Product Subarray
- Maximum Circular Subarray Sum
- Best Time to Buy/Sell Stock (I, II, III, IV, with cooldown/fee)
- House Robber (array DP)
- Jump Game (I and II)

## 6. Sorting-Based

- Merge Intervals
- Insert Interval
- Non-overlapping Intervals (greedy)
- Majority Element (Boyer-Moore) / Elements appearing > n/3 times
- Kth Largest/Smallest Element (quickselect or heap)
- Sort array by frequency
- Count Inversions (merge sort based)
- Meeting Rooms I & II

## 7. Binary Search on Arrays

- Search in Rotated Sorted Array (I & II)
- Find Minimum in Rotated Sorted Array
- Search a 2D Matrix (I & II)
- Median of Two Sorted Arrays
- Find Peak Element
- Koko Eating Bananas / Capacity To Ship Packages (binary search on answer)

## 8. Matrix (2D Array)

- Rotate Image (in-place 90°)
- Spiral Matrix (traverse & generate)
- Set Matrix Zeroes
- Search a 2D Matrix
- Number of Islands (if graphs-on-array counts for you)
- Word Search (backtracking on grid)

## 9. Greedy on Arrays

- Gas Station
- Jump Game I & II
- Candy distribution problem
- Non-overlapping Intervals

## 10. Bit Manipulation

- Single Number (I, II, III)
- Missing Number
- Find the Duplicate Number (Floyd's cycle detection)
- Counting Bits

## 11. Geometry / Coordinate Arrays _(the category I missed earlier)_

- Check If It Is a Straight Line (LC 1232)
- Max Points on a Line
- Valid Square
- K Closest Points to Origin
- Minimum Area Rectangle
- Largest Triangle Area

## 12. Heap-Based Array Problems

- Kth Largest Element in an Array
- Top K Frequent Elements
- Find Median from Data Stream (array-backed)
- K Closest Points to Origin (also fits here)

## 13. Design Problems Using Arrays

- LRU Cache
- Design Circular Queue/Buffer
- Insert Delete GetRandom O(1)
- Min Stack (array-backed)

## 14. Miscellaneous / Often Forgotten

- First Missing Positive
- Next Permutation
- Longest Consecutive Sequence
- Find All Duplicates in an Array
- Array Union/Intersection of two arrays
- Wiggle Sort
- Summary Ranges

---

**To actually close the gap for real** (rather than trust my memory again): go to **LeetCode → Top Interview 150** and **LeetCode → filter by "Array" tag, sort by acceptance + frequency**. Cross-reference against this list. If a company tag (Goldman Sachs) is available to you on LeetCode Premium, that list is the ground truth — it will include company-specific outliers no generic list (including mine) can fully guarantee.

Want me to walk through the optimal approach + code for the ones most likely to trip you up (Kadane's, Trapping Rain Water, Median of Two Sorted Arrays, Straight Line, Next Permutation)?