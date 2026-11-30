---
notion_page_id: 3f5db6aa-17a8-81f9-9a44-ee18884f2f91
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