---
notion_page_id: 3f5db6aa-17a8-81c5-9f03-fbc6ff5df9aa
---
```java 
  
  
String[] s2 = {"THREE", "FOUR", "FIVE", "SIX", "SEVEN", "FOUR"};  
BinaryOperator < String > n = ( x , y ) -> {  
    if ( x.length () > y.length () ) {  
       return x;  
           }  
    else {  
       return y;  
    }    };  
String s = Arrays.stream ( s2 ).reduce ( n ).get ();  
System.out.println (s);
```