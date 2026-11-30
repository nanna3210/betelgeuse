---
notion_page_id: 3f5db6aa-17a8-8195-89f1-f411d7a3ed72
---
```java 
String str = "hello";  
Map < Character, Long > collect = str.chars ().mapToObj ( x -> ( char ) x ).collect ( Collectors.groupingBy ( Function.identity () , Collectors.counting () ) );  
System.out.println (collect);  
  
collect.entrySet ().stream ().filter ( x -> x.getValue () > 1 ).map ( x -> x.getKey () ).toList ();
```