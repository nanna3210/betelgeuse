---
notion_page_id: 3f5db6aa-17a8-81c7-951c-e465bb34922a
---
```java 
int[] array = { 1 , 2 , 3 , 4 , 5 , 6 };  
Function<List<Integer>, Integer> maximumNumberInEachWindow = x -> {  
    return x.stream ().mapToInt ( num -> num.intValue () ).max ().orElse ( 0 );  
          
};  
List < Integer > list =  
       Arrays.stream ( array ).boxed ().gather ( Gatherers.windowFixed ( 3 ) ).map ( maximumNumberInEachWindow ).toList ();  
System.out.println (list);
```