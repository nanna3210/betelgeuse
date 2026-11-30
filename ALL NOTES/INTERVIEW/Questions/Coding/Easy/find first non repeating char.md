---
notion_page_id: 3f5db6aa-17a8-81f2-9334-f0b18cff23f5
---
```java 
String str = "hello";  
Map < Character, Long > collect = str.chars ().mapToObj ( x -> ( char ) x ).collect ( Collectors.groupingBy ( Function.identity () , Collectors.counting () ) );  
System.out.println (collect);  
  
collect.entrySet ().stream ().filter ( x -> x.getValue () > 1 ).map ( x -> x.getKey () ).toList ();
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

