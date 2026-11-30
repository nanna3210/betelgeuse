---
notion_page_id: 3f5db6aa-17a8-816b-8513-dce7a2dde4cd
---
```java
int[] arr = {2, 7, 11, 15 };  
    int target = 9;  
    int[] resultantaArray = findIndexesOfArray ( arr, target  );  
    System.out.println (Arrays.toString ( resultantaArray ));  
    }  
  
private static int[] findIndexesOfArray ( int[] arr , int target ) {  
    HashMap < Integer , Integer> freqMap = new HashMap ();  
    for ( int i = 0 ; i <arr.length  ; i++ ) {  
       int complement = target - arr[ i ];  
       if ( freqMap.containsKey ( complement ) ) {  
          return new int[]{    freqMap.get ( complement )  , i};  
       }  
       freqMap.put ( arr[ i ] , i );  
    }    return new int[0];
```