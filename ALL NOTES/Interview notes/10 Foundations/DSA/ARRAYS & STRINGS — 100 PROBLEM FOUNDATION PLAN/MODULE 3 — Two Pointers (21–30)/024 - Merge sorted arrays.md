---
notion_page_id: 3f5db6aa-17a8-812d-9334-dc899fa42391
---
# 024. Merge sorted arrays

## Summary
Merge two sorted arrays into the first array in-place.

## Pattern
Two pointers from the end.

## Approach
Fill nums1 from the back using the larger of the two current elements.

## Step-by-Step
1. Set i = m-1, j = n-1, k = m+n-1.
2. Place larger of nums1[i], nums2[j] into nums1[k].
3. Copy remaining nums2 if any.

## Example
Input: nums1 = [1,2,3,0,0,0], m=3; nums2=[2,5,6], n=3
Output: [1,2,2,3,5,6]

## Code Skeleton (Java)
```java
void merge(int[] nums1, int m, int[] nums2, int n) {
    int i = m - 1, j = n - 1, k = m + n - 1;
    while (i >= 0 && j >= 0) {
        if (nums1[i] > nums2[j]) nums1[k--] = nums1[i--];
        else nums1[k--] = nums2[j--];
    }
    while (j >= 0) nums1[k--] = nums2[j--];
}
```

## Complexity
- Time: O(m+n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[i=m-1,j=n-1,k=m+n-1] --> B[Compare nums1[i], nums2[j]]
  B --> C[Place larger at nums1[k]]
  C --> D[k--]
  D --> E{Both remain?}
  E -->|Yes| B
  E -->|No| F[Copy remaining nums2]
```
