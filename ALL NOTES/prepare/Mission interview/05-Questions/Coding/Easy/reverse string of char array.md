---
notion_page_id: 3f5db6aa-17a8-8133-a284-eb624d95fb12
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

