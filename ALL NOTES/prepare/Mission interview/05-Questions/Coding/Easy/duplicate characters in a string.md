---
notion_page_id: 3f5db6aa-17a8-811c-8157-fa7337a8a391
---
# using Stream api 
```java 
String nanna = "Better Butter";  
HashSet <Character> set = new HashSet ();  
List < Character > list = nanna.chars ().mapToObj ( x -> ( char ) x ).filter ( x -> !set.add ( x ) ).toList ();  
System.out.println (list);


```
```java 
  
    String nanna = "Better Butter";  
    HashSet <Character> set = new HashSet ();  
      
    Function < Integer, Character > xonm = x -> {  
       char c = (char)x.intValue ();  
       return Character.valueOf ( c );  
         
    };  
    List < Character > list =  
          nanna.chars ().boxed ().map ( xonm ).filter ( x -> !set.add ( x ) ).toList ();  
    System.out.println (list);  
  
}
```

---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

