---
notion_page_id: 3f5db6aa-17a8-81c6-8164-d06f00758a37
---
```java 
  
    public static void main(String[] args) {  
       String s = "ABABB";  
       int k = 1;  
       myFunction   ( s  );  
    }  
    private static void  myFunction  ( String  s   ) {  
       HashMap < Character, Integer > freq = new HashMap <> ();  
  
       for ( int i = 0 ; i <s.length ()  ; i++ ) {  
          for ( int j = i ; j <s.length ()  ; j++ ) {  
             char c = s.charAt ( j );  
             freq.put ( c , freq.getOrDefault ( c , 0 ) + 1 );  
             System.out.println(  
                   s.substring(i, j + 1) + " -> " + freq  
             );  
          }  
       }  
    }  
}
```