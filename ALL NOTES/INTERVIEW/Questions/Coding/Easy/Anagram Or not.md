---
notion_page_id: 3f5db6aa-17a8-81ce-a1df-cb1fd0ea657b
---
```java
  
String s1 = "Mother In Law" ;  
String s2= "Hitler Woman";  
String s4  = s1.replaceAll ( "\\s" , "" );  
String s3          = s2.replaceAll ( "\\s" , "" );  
char[] charArray1 = s3.toLowerCase ().toCharArray ();  
char[] charArray = s4.toLowerCase ().toCharArray ();  
Arrays.sort ( charArray );  
Arrays.sort ( charArray1 );  
boolean equals = Arrays.equals ( charArray , charArray1 );  
System.out.println (equals);
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

