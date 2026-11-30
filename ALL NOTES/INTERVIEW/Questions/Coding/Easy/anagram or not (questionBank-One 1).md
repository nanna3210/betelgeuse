---
notion_page_id: 3f5db6aa-17a8-81ab-8808-ff43cc136d34
---
**if Strings are anagram or not 
```java
  
String str1 = "listeN";  
String str2 = "silent";  
  
String collect = str1.chars ().mapToObj ( x -> ( char ) x ).sorted ().map ( x -> Character.toLowerCase ( x ) ).map ( x -> x.toString () ).collect ( Collectors.joining () );  
String collect2 =  
       str2.chars ().mapToObj ( x -> ( char ) x ).sorted ().map ( x -> Character.toLowerCase ( x ) ).map ( x -> x.toString () ).collect ( Collectors.joining () );  
  
System.out.println (collect2);  
System.out.println (collect);  
if ( collect2.equals ( collect ) ) {  
    System.out.println ("yes anagram ");  
}  
}
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

