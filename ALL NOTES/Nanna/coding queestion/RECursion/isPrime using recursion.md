---
notion_page_id: 3f5db6aa-17a8-8187-bb2a-c468f8cd3db8
---
```java 
package org.example;  
  
public class RecursionExample {  
      
  
    public  boolean isPrime(int n, int i   ){  
         
       if( i == 1){  
          return true;  
       }  
       else if ( n % i == 0 ) {  
          return false;  
       }  
       else {  
          return isPrime ( n , --i );  
       }  
         
    }  
      
      
      
      
    public static void main ( String[] args ) {  
         
       RecursionExample nanna = new RecursionExample ();  
       int n = 131;  
       boolean          prime = nanna.isPrime ( n , n / 2 );  
       System.out.println (prime);  
    }  
}
```