---
notion_page_id: 3f5db6aa-17a8-81c9-94d7-c6141a897bcc
---
```java 
  
public static void main ( String[] args ) {  
    char[] charArray = { 'h' , 'e' , 'l' , 'l' , 'o' };  
    String string    =  
          IntStream.range ( 0 , charArray.length ).mapToObj ( x -> String.valueOf ( charArray[ charArray.length - 1 - x ] ) ).collect ( Collectors.joining () );  
    System.out.println (string);  
}
```