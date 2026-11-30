---
notion_page_id: 3f5db6aa-17a8-81f5-803d-ff1483e0c31a
---
# 019. Intersection of two arrays

## Summary
Return the unique intersection of two arrays.

## Pattern
Hash set.

## Approach
Store first array in a set, then check membership for the second.

## Step-by-Step
1. Add all elements of nums1 to a set.
2. Iterate nums2, if value exists in set, add to result set.
3. Convert result set to array.

## Example
Input: nums1 = [1,2,2,1], nums2 = [2,2]
Output: [2]

## Code Skeleton (Java)
```java
int[] intersection(int[] nums1, int[] nums2) {
    Set<Integer> set1 = new HashSet<>();
    for (int x : nums1) set1.add(x);

    Set<Integer> res = new HashSet<>();
    for (int x : nums2) if (set1.contains(x)) res.add(x);

    int[] out = new int[res.size()];
    int i = 0;
    for (int x : res) out[i++] = x;
    return out;
}
```

## Complexity
- Time: O(n + m)
- Space: O(n + m)

## Diagram
```mermaid
flowchart LR
  A[Build set from nums1] --> B[Scan nums2]
  B --> C{Value in set?}
  C -->|Yes| D[Add to result set]
  C -->|No| E[Skip]
  D --> B
  E --> B
  B --> F[Return result]
```
