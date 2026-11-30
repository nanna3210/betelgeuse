---
notion_page_id: 3f5db6aa-17a8-81cf-a4de-daff74b08e7c
---
```java 
  
public static void main ( String[] args ) {  
    char[] charArray = { 'h' , 'e' , 'l' , 'l' , 'o' };  
    String string    =  
          IntStream.range ( 0 , charArray.length ).mapToObj ( x -> String.valueOf ( charArray[ charArray.length - 1 - x ] ) ).collect ( Collectors.joining () );  
    System.out.println (string);  
}
```