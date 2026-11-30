---
notion_page_id: 3f5db6aa-17a8-8156-bf16-d13fec3ff9df
---
```java 
package org.example;  
public class RecursionExample {  
    public  int fact(int n ){  
          if(n == 0 ){  
             return 1;  
          }  
          else {  
             return n * fact ( n - 1 );  
          }  
    }  
    public static void main ( String[] args ) {  
         
       RecursionExample nanna = new RecursionExample ();  
       int              fact    = nanna.fact ( 5);  
       System.out.println (fact);  
    }  
}
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

