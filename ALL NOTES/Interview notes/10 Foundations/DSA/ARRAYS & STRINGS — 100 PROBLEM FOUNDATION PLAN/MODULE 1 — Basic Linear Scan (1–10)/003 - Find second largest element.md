---
notion_page_id: 3f5db6aa-17a8-8166-978e-c2735cfcb93c
---
# 003. Find second largest element

## Summary
Find the second largest distinct value in one pass.

## Pattern
Linear scan with two variables.

## Approach
Maintain `first` and `second` maximums while scanning.

## Step-by-Step
1. Initialize `first = -inf`, `second = -inf`.
2. For each element:
3. If element > first, shift first to second and update first.
4. Else if element is between first and second, update second.
5. Return `second`.

## Example
Input: `[5, 2, 9, 1, 7]`
Output: `7`

## Code Skeleton (Java)
```java
int secondLargest(int[] arr) {
    int first = Integer.MIN_VALUE;
    int second = Integer.MIN_VALUE;
    for (int x : arr) {
        if (x > first) {
            second = first;
            first = x;
        } else if (x > second && x < first) {
            second = x;
        }
    }
    return second;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Start] --> B[Set first, second = -inf]
  B --> C[Scan elements]
  C --> D{x > first?}
  D -->|Yes| E[second = first; first = x]
  D -->|No| F{x between first and second?}
  F -->|Yes| G[second = x]
  F -->|No| H[No change]
  E --> C
  G --> C
  H --> C
  C --> I[Return second]
```
# Using stream 
```java 
  
import java.util.Arrays;  
import java.util.OptionalInt;  
//Find second largest element  
public class NannaTest {  
    public static void main ( String[] args ) {  
       int arr[] = { 13 , 24 , 56 , 67 , 89 , 34 , 77 , 55 };  
       int asInt = Arrays.stream ( arr ).sorted ().skip ( arr.length - 2 ).findFirst ().getAsInt ();  
       System.out.println (asInt);  
    }  
    }
```
# the dry run 


```java
  
import java.util.Arrays;  
import java.util.OptionalInt;  
//Find second largest element  
public class NannaTest {  
    public static void main ( String[] args ) {  
       int arr[] = { 13 , 24 , 56 , 67 , 89 , 34 , 77 , 55 };  
       int asInt = Arrays.stream ( arr ).sorted ().skip ( arr.length - 2 ).findFirst ().getAsInt ();  
       System.out.println (asInt);  
    }  
    }
```