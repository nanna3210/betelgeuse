---
notion_page_id: 3f5db6aa-17a8-81f6-b613-ea9f3fb73dec
---
# 080. Compare version numbers

## Summary
Compare two version numbers and return which is greater.

## Pattern
Split and compare.

## Approach
Split by '.', compare parts as integers.

## Step-by-Step
1. Split version1 and version2 into arrays.
2. For each index, compare integer parts (missing treated as 0).
3. Return 1, -1, or 0.

## Example
Input: version1 = "1.01", version2 = "1.001"
Output: 0

## Code Skeleton (Java)
```java
int compareVersion(String version1, String version2) {
    String[] v1 = version1.split("\\.");
    String[] v2 = version2.split("\\.");
    int n = Math.max(v1.length, v2.length);
    for (int i = 0; i < n; i++) {
        int a = i < v1.length ? Integer.parseInt(v1[i]) : 0;
        int b = i < v2.length ? Integer.parseInt(v2[i]) : 0;
        if (a < b) return -1;
        if (a > b) return 1;
    }
    return 0;
}
```

## Complexity
- Time: O(n)
- Space: O(n)

## Diagram
```mermaid
flowchart LR
  A[Split versions] --> B[Compare parts]
  B --> C{Different?}
  C -->|Yes| D[Return]
  C -->|No| E[Continue]
  E --> B
```
