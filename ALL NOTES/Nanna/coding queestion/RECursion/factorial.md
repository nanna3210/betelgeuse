---
notion_page_id: 3f5db6aa-17a8-8100-bf5f-c74f6b3f5110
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