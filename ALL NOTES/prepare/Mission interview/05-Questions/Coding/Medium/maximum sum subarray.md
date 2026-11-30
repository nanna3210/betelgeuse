---
notion_page_id: 3f5db6aa-17a8-81f6-bce4-f27b2333c0f6
---
```java
int[] nanna = new int[]{42, 15, -12, 8, -6, -32};  
int[] nannaCo = new int[ nanna.length ];  
int number = 26;  
int maxSum = nanna[ 0 ];  
int sum = nanna[ 0 ];  
for ( int i = 0 ; i < nanna.length  ; i++ ) {  
    if ( sum > 0 ) {  
       sum = sum + nanna[ i ];  
    }  
    else {  
       sum = nanna[ i ];  
    }  
    if ( sum > maxSum ) {  
       maxSum = sum;  
    }  
}  
System.out.println (maxSum);
``` 

---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

