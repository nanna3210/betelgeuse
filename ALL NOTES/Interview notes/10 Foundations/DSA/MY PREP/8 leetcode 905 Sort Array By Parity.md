---
notion_page_id: 3f5db6aa-17a8-8162-a4ac-e132ed3af5b9
---
```java
int[] numbers = { 3,1,2,4};  
int left = 0;  
  
for ( int right = 0  ; right < numbers.length  ; right++ ) {  
    if ( numbers[right]%2== 0 ) {  
       int temp = numbers[ left ];  
       numbers[ left ] = numbers[ right ];  
       numbers[ right ] = temp;  
       left++;    }  
  
    }  
System.out.println ( Arrays.toString ( numbers ) );
```