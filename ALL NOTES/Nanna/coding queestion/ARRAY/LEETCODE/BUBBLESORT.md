---
notion_page_id: 3f5db6aa-17a8-8180-8c62-f11bfdec0bc5
---

sorting an array 
```java
  
public class NannaPractice {  
    public static void main ( String[] args ) {  
       int[] array = { 1,1,1,2,2,0,0,0,1};  
       for ( int i = 0 ; i <array.length -1  ; i++ ) {  
          for ( int j = i+1 ; j < array.length  ; j++ ) {  
             if(array[i] >array[j]){  
                int temp = array[ i ];  
                array[ i ] = array[ j ];  
                array[ j ] = temp;  
             }  
          }  
          }  
       System.out.println (Arrays.toString ( array ));  
    }  
    }
```