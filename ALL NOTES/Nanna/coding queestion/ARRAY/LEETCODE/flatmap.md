---
notion_page_id: 3f5db6aa-17a8-810e-bcf9-f9d95ad907b3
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