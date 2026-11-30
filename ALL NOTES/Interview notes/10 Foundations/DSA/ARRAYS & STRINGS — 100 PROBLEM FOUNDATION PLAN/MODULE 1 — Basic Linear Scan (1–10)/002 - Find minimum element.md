---
notion_page_id: 3f5db6aa-17a8-8137-83be-e71ab668f034
---
# 002. Find minimum element

## Summary
Find the smallest value in an array by scanning once.

## Pattern
Basic linear scan.

## Approach
Track a running minimum while iterating through the array.

## Step-by-Step
1. Initialize `min` with the first element.
2. For each element, if it is smaller, update `min`.
3. Return `min`.

## Example
Input: `[3, 7, 2, 9, 4]`
Output: `2`

## Code Skeleton (Java)
```java
int findMin(int[] arr) {
    int min = arr[0];
    for (int x : arr) {
        if (x < min) min = x;
    }
    return min;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Start] --> B[Set min = first element]
  B --> C[Scan elements]
  C --> D{element < min?}
  D -->|Yes| E[Update min]
  D -->|No| F[Keep min]
  E --> C
  F --> C
  C --> G[Return min]
```

```java
package com.design.coding;  
  
import java.util.Arrays;  
import java.util.OptionalInt;  
  
public class NannaTest {  
    public static void main ( String[] args ) {  
       int arr[] = { 13 , 24 , 56 , 67 , 89 , 34 , 77 , 55 };  
       int min = Integer.MAX_VALUE;  
       for ( int a : arr ) {  
          if ( a < min ) {  
             min = a;  
          }  
       }  
       System.out.println (min);  
       }  
    }
```
# using Stream 
```java 
package com.design.coding;  
  
import java.util.Arrays;  
import java.util.OptionalInt;  
  
public class NannaTest {  
    public static void main ( String[] args ) {  
       int arr[] = { 13 , 24 , 56 , 67 , 89 , 34 , 77 , 55 };  
       int asInt = Arrays.stream ( arr ).min ().getAsInt ();  
       System.out.println (asInt);  
    }  
    }

```
