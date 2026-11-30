---
notion_page_id: 3f5db6aa-17a8-817f-9a60-d31bc5d4e1c3
---
```java 
  
public static void main ( String[] args ) {  
    char[] charArray = { 'h' , 'e' , 'l' , 'l' , 'o' };  
    String string    =  
          IntStream.range ( 0 , charArray.length ).mapToObj ( x -> String.valueOf ( charArray[ charArray.length - 1 - x ] ) ).collect ( Collectors.joining () );  
    System.out.println (string);  
}
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

