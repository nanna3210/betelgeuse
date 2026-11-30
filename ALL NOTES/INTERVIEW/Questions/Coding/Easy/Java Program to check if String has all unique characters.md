---
notion_page_id: 3f5db6aa-17a8-81fb-9e38-c128842799c6
---
```java 
String nanna = "javaRun";  
    String apple = "apple";  
    String index = "index";  
    boolean isres = HasuniqueChars ( nanna );  
    boolean isres1 = HasuniqueChars ( apple );  
    boolean isres2 = HasuniqueChars ( index );  
      
    System.out.println (isres);  
    System.out.println (isres1);  
    System.out.println (isres2);  
}  
  
private static boolean HasuniqueChars ( String ipWord ) {  
    List < Character > list = ipWord.chars ().mapToObj ( x -> ( char ) x ).toList ();  
    HashSet nannaSet = new HashSet ();  
    int count =0;  
    for ( int i = 0 ; i <list.size ()  ; i++ ) {  
       if ( !nannaSet.add ( list.get ( i ) ) ){  
          count++;  
       }  
    }  
    if ( count >0 ){  
       return false;  
    }  
    return true;  
}
```

***using Stream API 
```java 
  
    String nanna = "javaRun";  
    String apple = "apple";  
    String index = "index";  
    boolean isres = HasuniqueChars ( nanna );  
    boolean isres1 = HasuniqueChars ( apple );  
    boolean isres2 = HasuniqueChars ( index );  
      
    System.out.println (isres);  
    System.out.println (isres1);  
    System.out.println (isres2);  
}  
  
private static boolean HasuniqueChars ( String ipWord ) {  
      
    HashSet < Character > collect = ipWord.chars ().mapToObj ( x -> ( char ) x ).collect ( Collectors.toCollection ( ( ) -> new HashSet <> () ) );  
    if ( ipWord.length ()!= collect.size () ){  
       return false ;  
    }  
    return true;  
      
}
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

