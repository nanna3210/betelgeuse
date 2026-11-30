---
notion_page_id: 3f5db6aa-17a8-81a7-bc8f-ef39cad34602
---
```java
public static void main(String[] args) {  
    String s = "ABAB";  
    printAllSubString  ( s  );  
}  
private static void  printAllSubString  ( String  s  ) {  
    for ( int left =0  ; left <s.length ()  ; left ++ ) {  
       int right = left + 1;  
       while ( right < s.length () ) {  
          System.out.println (s.substring ( left, right ));  
          right++;  
       }  
       }  
      }
```