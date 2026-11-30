---
notion_page_id: 3f5db6aa-17a8-81ac-b6a3-e76b881087df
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
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

