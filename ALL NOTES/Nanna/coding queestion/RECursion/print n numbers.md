---
notion_page_id: 3f5db6aa-17a8-8174-ad41-fa0815d4889c
---
```java 

	public class RecursionExample {  
      
      
    public void print(int n) {  
      
       if ( n>=1 ){  
            
          System.out.println (n);  
          print ( n - 1 );  
       }  
         
         
    }  
      
      
      
    public static void main ( String[] args ) {  
         
       RecursionExample nanna = new RecursionExample ();  
       nanna.print ( 10 );  
         
         
    }  
}


```