---
notion_page_id: 3f5db6aa-17a8-8109-94cc-fe05a754f938
---
```java
String sampleString  = " hello World ";  
StringBuffer result = new StringBuffer ();  
for ( Character ch : sampleString.toCharArray () ) {  
    if ( !Character.isWhitespace ( ch ) ) {  
       result.append ( ch );  
    }  
}
```

another way 
```java 
String sampleString  = " hello World ";  
String result             = sampleString.replaceAll ( " " , "" );  
System.out.println (result);
```


method - 3 
```java 
String sampleString  = " hello World ";  
String result             = sampleString.replaceAll ( "\\s" , "" );  
System.out.println (result);
```

