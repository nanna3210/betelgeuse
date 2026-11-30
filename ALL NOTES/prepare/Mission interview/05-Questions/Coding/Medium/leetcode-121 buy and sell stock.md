---
notion_page_id: 3f5db6aa-17a8-8147-ad9e-d9db1de4689e
---
```java 
  
public class NannaPractice {  
    public static void main ( String[] args ) {  
       int[] nums = { 12 , 3 , 44 , 6 , 8 , 9 };  
       int minPrice = Integer.MAX_VALUE;  
       int maxProfit = 0;  
       for ( int price : nums ){  
          if(price < minPrice){  
             minPrice = price;  
          }  
          if(price-minPrice > maxProfit){  
             maxProfit = price - minPrice;  
          }  
       }  
       System.out.println (maxProfit);  
  
  
    }  
    }
```

returning INDEX: OR DAYS 

### ❓ Can you use a `for-each` loop in this approach?

➡️ **No**, a `for-each` loop **won't work correctly** **if you need to track the index (`i`)** of each element — which you **do** in this case.


here is the problem is giving you the minimum price and the maximum price and profit 
```java 
public class NannaPractice {  
    public static void main ( String[] args ) {  
       int[] nums = { 12 , 3 , 44 ,2,  6 , 8 , 91 };  
       int minPrice = Integer.MAX_VALUE;  
       int maxProfit = 0;  
       int buyPrice = -1;  
       int sellingPrice = -1;  
       for ( int i = 0 ; i <nums.length  ; i++ ) {  
          if(minPrice > nums[i]){  
             minPrice = nums[ i ];  
  
          }  
          int currentprofit = nums[ i ] - minPrice;  
          if(currentprofit >maxProfit){  
             maxProfit = currentprofit;  
             sellingPrice = nums[i];  
             buyPrice = minPrice;  
          }  
          }  
       System.out.println ("Buying price : " + buyPrice);  
       System.out.println ("selling  price : " + sellingPrice);  
                
         
         
         
         
System.out.println (maxProfit);  
  
  
    }  
    }
```


if you asked for the days where or the indexes that you want return 
```java 
  
public class NannaPractice {  
    public static void main ( String[] args ) {  
       int[] nums = { 12 , 3 , 44 ,2,  6 , 8 , 91 };  
       int minPrice = Integer.MAX_VALUE;  
       int maxProfit = 0;  
       int buyday = -1;  
       int sellingDay = -1;  
       for ( int i = 0 ; i <nums.length  ; i++ ) {  
          if(minPrice > nums[i]){  
             minPrice = nums[ i ];  
             buyday = i;  
          }  
          int currentprofit = nums[ i ] - minPrice;  
          if(currentprofit >maxProfit){  
             maxProfit = currentprofit;  
             sellingDay = i;  
          }  
          }  
       System.out.println ("Buying  day  : " + buyday );  
       System.out.println ("selling  day : " + sellingDay);  
                
         
         
         
         
System.out.println (maxProfit);  
  
  
    }  
    }
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

