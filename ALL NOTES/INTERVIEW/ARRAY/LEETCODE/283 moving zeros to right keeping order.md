---
notion_page_id: 3f5db6aa-17a8-815b-bc40-f811983a3e94
---
```java 
public class NannaPractice {  
    public static void main ( String[] args ) {  
       int[] nums = { 0,1,0,3,12};  
       int nonZeroIndex = 0;  
       for ( int i = 0 ; i <nums.length  ; i++ ) {  
             if(nums[i] !=0){  
                nums[ nonZeroIndex ] = nums[ i ];  
                nonZeroIndex++;  
             }  
       }  
       for ( int i = nonZeroIndex ; i < nums.length  ; i++ ) {  
          nums[ i ] = 0;  
       }       System.out.println (Arrays.toString ( nums ));  
                
         
         
         
}  
           }
```


using stream

```java 
  
public class NannaPractice {  
    public static void main ( String[] args ) {  
       int[] nums = { 0,1,0,3,12, 0,123,1,34};  
       int[] array =  
             Arrays.stream ( nums ).filter ( x -> x != 0 ).boxed ().collect ( Collectors.toCollection ( LinkedList::new ) ).stream ().mapToInt ( Integer::intValue ).toArray ();  
       for ( int i = array.length ; i < nums.length  ; i++ ) {  
          nums[ i ] = 0;  
       }       for ( int i = 0 ; i <array.length  ; i++ ) {  
          nums[ i ] = array[ i ];  
       }       System.out.println (Arrays.toString ( nums ));  
    }  
           }
```