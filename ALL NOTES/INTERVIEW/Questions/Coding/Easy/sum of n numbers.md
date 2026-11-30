---
notion_page_id: 3f5db6aa-17a8-8135-ab79-c79a84848dc6
---
```java 

  
public class RecursionExample {  
      
      
    public int sum(int n ){  
         
       if ( n == 1 ){  
          return 1;  
       }  
       else{  
          return n + sum ( n - 1 );  
       }  
         
    }  
      
  
      
      
      
    public static void main ( String[] args ) {  
         
       RecursionExample nanna = new RecursionExample ();  
       int              sum   = nanna.sum ( 10 );  
       System.out.println (sum);  
    }  
}
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

