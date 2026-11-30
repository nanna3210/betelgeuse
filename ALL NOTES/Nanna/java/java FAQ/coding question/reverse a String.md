---
notion_page_id: 3f5db6aa-17a8-8141-8965-c530ef70f5bc
---
```java 
  
String str = ".nav.kishore.dash.";  
List < String > nanna = new ArrayList <> ();  
String[] split = str.split ( "\\." );  
System.out.println (Arrays.toString ( split ));  
for ( int i = 0 ; i < split.length  ; i++ ) {  
    if(!split[i].isEmpty ()){  
       nanna.add ( split[ i ] );  
    }  
}  
  
Collections.reverse ( nanna );  
System.out.println (nanna);  
String join = String.join ( "." , nanna );  
System.out.println (join);
```