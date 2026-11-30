---
notion_page_id: 3f5db6aa-17a8-81e8-b23f-d492693bdb0b
---

```java
String s1 = "Java Is Awsome Spring Also and JEE";  
  
Map < Character, Long > collect = s1.chars ().mapToObj ( c -> ( char ) c ).collect ( Collectors.groupingBy ( Function.identity () , Collectors.counting () ) );  
List < Character >      list    = collect.entrySet ().stream ().filter ( x -> x.getValue () > 1 ).map ( x -> x.getKey () ).toList ();  
System.out.println (list);  
System.out.println (collect);
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

