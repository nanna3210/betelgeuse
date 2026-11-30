---
notion_page_id: 3f5db6aa-17a8-8138-8aa7-d11c27b03c92
---
using two pointer 
```java 
  
public class NannaPractice {  
          
      
public static void main ( String[] args ) {  
       String input = "madam not";  
       char[] charArray = input.toCharArray ();  
       int start = 0;  
       int  ending = charArray.length  - 1;  
       while(start<ending){  
          Character temp = charArray[ start ];  
          charArray[ start ] = charArray[ ending ];  
          charArray[ ending ] = temp;  
          start++;  
          ending--;  
       }       System.out.println (new String (charArray));  
       }  
}
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

