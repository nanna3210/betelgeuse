---
notion_page_id: 3f5db6aa-17a8-81ae-9dc1-f66e03250c0c
---
extracting all characters  of the sentence 


```java
List<String> sentences = List.of("hello world", "java streams");  
List < Character > list = sentences.stream ().flatMap ( x -> {  
    String[] split = x.split ( "\\s+" );  
    return Arrays.stream ( split );  
} ).flatMap ( x -> {  
    return x.chars ().mapToObj ( s -> ( char ) s );  
} ).toList ();  
System.out.println (list);
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

