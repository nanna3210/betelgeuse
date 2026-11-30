---
notion_page_id: 3f5db6aa-17a8-819d-9f0f-d8066c1766a1
---
```java

  
String nanna = "Better Butter";  
String nannaDash = "";  
for ( int i = 0 ; i <nanna.length ()  ; i++ ) {  
    if ( nanna.charAt ( i ) !=' ' ){  
       nannaDash = nannaDash + nanna.charAt ( i );  
    }  
}  
System.out.println (nannaDash);
```
```java
String originalString = "This is a string with whitespace."; String stringWithoutSpaces = originalString.replaceAll("\\s", "");
```
# using Stream API 
```java 
String nanna = "Better Butter";  
IntFunction<String> intFun = x -> {  
    char c = (char) x ;  
    return String.valueOf ( c );  
};  
String collect = nanna.chars ().mapToObj ( intFun ).filter ( x -> !x.equals ( " " ) ).collect ( Collectors.joining () );  
System.out.println (collect);
```

---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

