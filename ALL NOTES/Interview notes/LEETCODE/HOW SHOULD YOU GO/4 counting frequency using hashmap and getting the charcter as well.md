---
notion_page_id: 3f5db6aa-17a8-8169-ac31-c50f0377e016
---
```java 
  
    public static void main(String[] args) {  
       String s = "ABABB";  
       myFunction   ( s  );  
    }  
    private static void  myFunction  ( String  s  ) {  
       HashMap < Character, Integer > freq = new HashMap <> ();  
       for ( int i = 0 ; i <s.length ()  ; i++ ) {  
          char c = s.charAt ( i );  
          freq.put ( c , freq.getOrDefault ( c , 0 ) + 1 );  
       }       int maxfreq = 0;  
       char c = ' ';  
       for ( Map.Entry < Character, Integer > entry : freq.entrySet () ) {  
          if ( entry.getValue () > maxfreq ) {  
             c = entry.getKey ();  
             maxfreq = entry.getValue ();  
             }  
       }  
       System.out.println ( "the char c " + c );  
       System.out.println ( "the frequency " + maxfreq );  
    }  
}
```

# if only need frequency
```java
public static void main(String[] args) {  
       String s = "ABABB";  
       myFunction   ( s  );  
    }  
    private static void  myFunction  ( String  s  ) {  
       HashMap < Character, Integer > freq = new HashMap <> ();  
       for ( int i = 0 ; i <s.length ()  ; i++ ) {  
          char c = s.charAt ( i );  
          freq.put ( c , freq.getOrDefault ( c , 0 ) + 1 );  
       }       int maxfreq = 0;  
       for ( int num : freq.values () ) {  
          maxfreq =Math.max ( num , maxfreq );  
       }       System.out.println (maxfreq);  
    }  
```