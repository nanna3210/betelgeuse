---
notion_page_id: 3f5db6aa-17a8-81c0-a54a-e4434736752a
---
```  java
public class NannaPractice {  
    public static void main ( String[] args ) {  
       int a[] = { 1 , 2 , 3 , 4 , 5 , 6 , -7 , 8 , 9 , 20 };  
       int k = 3;  
       int windowSum = 0;  
       int maxSum = Integer.MIN_VALUE;  
       for ( int i = 0 ; i <k  ; i++ ) {  
          windowSum += a[ i ];  
       }       for ( int i = k ; i <a.length  ; i++ ) {  
          windowSum = windowSum - a[ i - k ] + a[ i ];  
       }       maxSum = Math.max ( windowSum , maxSum );  
       System.out.println (maxSum );  
    }  
}
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

