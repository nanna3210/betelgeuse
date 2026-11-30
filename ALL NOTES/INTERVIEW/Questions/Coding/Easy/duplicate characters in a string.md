---
notion_page_id: 3f5db6aa-17a8-81b6-acec-fd24527095d4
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

