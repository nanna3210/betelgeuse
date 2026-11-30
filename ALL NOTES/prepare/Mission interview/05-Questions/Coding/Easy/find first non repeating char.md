---
notion_page_id: 3f5db6aa-17a8-81be-8e0c-ca2602a82d51
---
```java 
String str = "hello";  
Map < Character, Long > collect = str.chars ().mapToObj ( x -> ( char ) x ).collect ( Collectors.groupingBy ( Function.identity () , Collectors.counting () ) );  
System.out.println (collect);  
  
collect.entrySet ().stream ().filter ( x -> x.getValue () > 1 ).map ( x -> x.getKey () ).toList ();
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

