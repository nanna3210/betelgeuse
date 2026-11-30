---
notion_page_id: 3f5db6aa-17a8-81b0-8895-d8085e11bcd2
---
# 004. Check if array is sorted

## Summary
Verify array is non-decreasing by checking adjacent pairs.

## Pattern
Linear scan with neighbor comparison.

## Approach
If any element is smaller than its previous element, the array is not sorted.

## Step-by-Step
1. Loop from index 1 to n-1.
2. If `arr[i] < arr[i-1]`, return false.
3. If no violations, return true.

## Example
Input: `[1, 2, 2, 5]`
Output: `true`

## Code Skeleton (Java)
```java
boolean isSorted(int[] arr) {
    for (int i = 1; i < arr.length; i++) {
        if (arr[i] < arr[i - 1]) return false;
    }
    return true;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Start] --> B[Check each adjacent pair]
  B --> C{arr[i] < arr[i-1]?}
  C -->|Yes| D[Return false]
  C -->|No| B
  B --> E[Return true]
```


```java 
      
    int[] arr = { 0,  2,  45 , 3};  
    boolean isSortedArray = isSorted ( arr );  
    System.out.println (isSortedArray);  
          
}  
  
private static boolean isSorted ( int[] arr ) {  
    int length = arr.length;  
    for ( int i = 0 ; i <length -1  ; i++ ) {  
       if ( arr[ i + 1 ] < arr[ i ] ) {  
          return false;  
       }  
    }  
          
return true;  
}
```