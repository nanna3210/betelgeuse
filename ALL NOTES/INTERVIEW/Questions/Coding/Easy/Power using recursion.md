---
notion_page_id: 3f5db6aa-17a8-8195-b815-f94e74764f4a
---
```java

	  
public class RecursionExample {  
      
       public int power(int e, int x ){  
            
             if(x >=1 ){  
                return e * power ( e , x - 1 );  
             }  
          else {  
                return 1;  
             }  
            
       }  
    public static void main ( String[] args ) {  
         
       RecursionExample nanna = new RecursionExample ();  
       int              sum   = nanna.power ( 2, 3 );  
       System.out.println (sum);  
    }  
}


```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

