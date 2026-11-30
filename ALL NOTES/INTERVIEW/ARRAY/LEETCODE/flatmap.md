---
notion_page_id: 3f5db6aa-17a8-8148-b1d5-e88b6a259a30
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