---
notion_page_id: 3f5db6aa-17a8-81b3-84cb-f9e84bc26252
---
# Two pointers

## Summary
Use two indices to scan arrays or strings efficiently.

## Patterns
- Opposite ends (left/right)
- Slow/fast pointers

## Example
Find pair with sum:
```java
int l = 0, r = arr.length - 1;
while (l < r) {
    int sum = arr[l] + arr[r];
    if (sum == target) return true;
    if (sum < target) l++; else r--;
}
```

## Practice
- Two Sum (sorted)
- Remove duplicates
- Container with most water
