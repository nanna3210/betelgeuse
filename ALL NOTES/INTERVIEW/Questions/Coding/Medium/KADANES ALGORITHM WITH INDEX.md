---
notion_page_id: 3f5db6aa-17a8-8141-a24e-cb0b5e6f014a
---
```JAVA
int[] arr =  { -2, 1, -3, 4, -1, 2, 1, -5, 4};  
int start = 0;  
int ansStart = -1, ansEnd = -1;  
int length = arr.length;  
int maxSum = 0;  
int sum = 0;  
for ( int i = 0 ; i < arr.length  ; i++ ) {  
    if (sum == 0){  
       start = i;  
           }  
    sum = sum + arr[ i ];  
    if(sum >maxSum){  
       maxSum = sum;  
       ansStart = start;  
       ansEnd = i;  
    }    if(sum <0){  
       sum = 0;  
    }}  
System.out.println (maxSum );  
System.out.println (ansStart );  
System.out.println (ansEnd );
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

