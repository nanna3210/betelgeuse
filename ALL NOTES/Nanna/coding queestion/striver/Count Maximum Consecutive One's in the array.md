---
notion_page_id: 3f5db6aa-17a8-8186-9366-e40b3ebc7b94
---
```java
int[] prices = { 1 , 1 , 0 , 1 , 1 , 1 };  
       int count = 0;  
int maxCount = 0;  
for ( int i = 0 ; i < prices.length  ; i++ ) {  
  
    if(prices[i] == 1 ){  
       count++;  
    }else {  
       count = 0;  
    }    maxCount = Math.max(maxCount, count);  
    }  
System.out.println (maxCount);
```