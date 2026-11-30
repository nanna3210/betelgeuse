---
notion_page_id: 3f5db6aa-17a8-81f5-bb75-e900be55b5cf
---
```java 
int[] array = { 1 , 2 , 3 , 4 , 5 , 6 };  
Function<List<Integer>, Integer> avgWindow = x -> {  
    double asDouble = x.stream ().mapToInt ( Integer::intValue ).average ().getAsDouble ();  
    return (int  ) Math.ceil ( asDouble );  
};  
List < Integer > list =  
       Arrays.stream ( array ).boxed ().gather ( Gatherers.windowFixed ( 3 ) ).map ( avgWindow ).toList ();  
System.out.println (list);
```