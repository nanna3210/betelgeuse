---
notion_page_id: 3f5db6aa-17a8-81dc-ad73-f06bb4901c15
---

```java
int[] arr =  { -2, 1, -3, 4, -1, 2, 1, -5, 4};  
int length = arr.length;  
int max = Integer.MIN_VALUE;  
for ( int i = 0 ; i <length  ; i++ ) {  
       int sum = 0;  
    for ( int j = i ; j <length  ; j++ ) {  
       sum = sum + arr[ j ];  
    }    max = Math.max ( max , sum );  
}  
System.out.println (max);
```

```java
  
public class jPract {  
    public static void main ( String[] args ) {  
       int[] arr =  { -2, 1, -3, 4, -1, 2, 1, -5, 4};  
       int n = arr.length;  
       int sum = 0;  
       long maxi = Long.MIN_VALUE; // maximum sum  
//     long sum = 0;  
       for (int i = 0; i < n; i++) {  
          sum += arr[i];  
          if ( sum>maxi ){  
             maxi = sum;  
          }          if ( sum < 0 ) {  
             sum = 0;  
          }       }       System.out.println (maxi);  
    }}
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

