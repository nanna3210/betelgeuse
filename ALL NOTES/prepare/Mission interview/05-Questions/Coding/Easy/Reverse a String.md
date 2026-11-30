---
notion_page_id: 3f5db6aa-17a8-8159-8708-eb24c05dd5a4
---
# using Stringbuidler 
```java 
String nanna = " nanna  how are you ";  
StringBuilder nannBhai = new StringBuilder ( nanna );  
StringBuilder reverse = nannBhai.reverse ();  
System.out.println (reverse);
```
# using for loop 
```java 
  
String nanna = " nanna  how are you ";  
for ( int i = nanna.length () -1; i >=0  ; i-- ) {  
    System.out.print (nanna.charAt ( i ));  
}
```
# using Stream Api 
```java 
  
String nanna = " nanna  how are you ";  
Function < Integer , String  > xon = i -> {  
    char c = nanna.charAt ( i.intValue () );  
    return String.valueOf ( c );  
};  
IntStream nannaInt = IntStream.iterate ( nanna.length ()-1 , i -> i - 1 ).limit ( nanna.length () );  
String collect =  
       nannaInt.boxed ().map ( xon ).collect ( Collectors.joining () );  
System.out.println (collect);
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

