---
notion_page_id: 3f5db6aa-17a8-81f6-b200-c6892ddb4ac5
---
```java 
  
public class SumOfnNumber {  
    public static void main ( String[] args ) {  
       int[] nanna = { 12 , 334 , 56 , 57 , 78 , 0 , 898 };  
       int min = Integer.MAX_VALUE;  
       int secondmin = Integer.MAX_VALUE;  
       for ( int i = 0 ; i < nanna.length  ; i++ ) {  
             if(nanna[i] < min  ){  
                secondmin = min ;  
                min = nanna[ i ];  
                             }  
             else if ( nanna[i] > min && nanna[i] <secondmin  ) {  
                secondmin = nanna[ i ];  
             }                 }  
       System.out.println (min);  
       System.out.println (secondmin);  
          
      
    }}
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

