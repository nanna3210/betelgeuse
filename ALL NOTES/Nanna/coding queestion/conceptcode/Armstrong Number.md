---
notion_page_id: 3f5db6aa-17a8-81ec-9af8-e6dedd1635a6
---
```java 
  
public class NannaPractice {  
    public static void main ( String[] args ) {  
       int number = 153;  
       int length = String.valueOf ( number ).length ();  
       int sum = 0;  
       while(number>0){  
          int remainder = number % 10;  
          number = number / 10;  
          double pweredNumber    = Math.pow ( remainder , length );  
          sum += pweredNumber;  
                 }  
       System.out.println (sum);  
    }  
          
}
```