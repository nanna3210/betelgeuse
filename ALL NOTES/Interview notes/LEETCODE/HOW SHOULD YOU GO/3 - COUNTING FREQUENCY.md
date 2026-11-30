---
notion_page_id: 3f5db6aa-17a8-8163-806d-d3db3b86059e
---
```java
    public static void main(String[] args) {  
       String s = "ABAB";  
       myFunction   ( s  );  
    }  
    private static void  myFunction  ( String  s  ) {  
       int[] freq = new int[26];  
       for ( int i = 0 ; i < s.length () ; i++ ) {  
          char c = s.charAt ( i );  
          freq[ c - 'A' ]++;  
                 }  
       System.out.println ( Arrays.toString ( freq ) );  
       }  
}
```


## using hashMap 
```java
    public static void main(String[] args) {  
       String s = "ABAB";  
       myFunction   ( s  );  
    }  
    private static void  myFunction  ( String  s  ) {  
       int[] freq = new int[26];  
       for ( int i = 0 ; i < s.length () ; i++ ) {  
          char c = s.charAt ( i );  
          freq[ c - 'A' ]++;  
                 }  
       System.out.println ( Arrays.toString ( freq ) );  
       }  
}
```