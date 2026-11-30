---
notion_page_id: 3f5db6aa-17a8-8103-b804-d26eda310464
---
```java 
String nanna = " nanna  how are you ";  
  
String s = nanna.replaceAll ( "\\s" , "" );  
System.out.println (s);
```
***Using StringBuilder***
```java 
  
String nanna = " nanna  how are you ";  
StringBuilder nannaDash = new StringBuilder ();  
  
for ( int i = 0 ; i <nanna.length ()  ; i++ ) {  
    if ( nanna.charAt ( i )!=' ' ){  
       nannaDash.append ( nanna.charAt ( i ) );  
    }  
}  
System.out.println (nannaDash);
```

# Using Stream Api 
```java 
  
String nanna = " nanna  how are you ";  
  
String collect = nanna.chars ().filter ( x -> !Character.isWhitespace ( x ) ).mapToObj ( x -> ( char ) x ).map ( x -> String.valueOf ( x ) ).collect ( Collectors.joining () );  
System.out.println (collect);
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

