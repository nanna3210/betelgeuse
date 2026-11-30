---
notion_page_id: 3f5db6aa-17a8-81f8-8c35-c927cd77fa38
---
```java 
       int[] array = { 1 , 2 , 3 , 4 , 5 , 6 };  
       Function<List<Integer>, Integer> avgWindow = x -> {  
//        int count = 0;  
          return x.stream ().filter ( num -> num % 2 == 0 ).toList ().size ();  
                 };  
       List < Integer > list =  
             Arrays.stream ( array ).boxed ().gather ( Gatherers.windowFixed ( 3 ) ).map ( avgWindow ).toList ();  
       System.out.println (list);
```