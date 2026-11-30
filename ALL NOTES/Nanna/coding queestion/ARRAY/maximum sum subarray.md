---
notion_page_id: 3f5db6aa-17a8-8108-8288-d5361c66b2f7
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
