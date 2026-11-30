---
notion_page_id: 3f5db6aa-17a8-8122-a174-e30b788721cb
---
```java 
int[] array = { 1 , 2 , 3 , 4 , 5 , 6 };  
Function<List<Integer>, Integer> productOfEachElementInAWindow = x -> {  
    return x.stream ().reduce ( 1 , ( m , n ) -> m * n ).intValue ();  
    };  
List < Integer > list =  
       Arrays.stream ( array ).boxed ().gather ( Gatherers.windowFixed ( 3 ) ).map ( productOfEachElementInAWindow ).toList ();  
System.out.println (list);
```